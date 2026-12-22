"""Developer ID signing and notarized ZIP delivery for the standalone macOS app."""

import base64
import binascii
import datetime
import fcntl
import hashlib
import json
from pathlib import Path
import plistlib
import re
import shutil
import subprocess
import tempfile

UPDATE_FEED = "https://github.com/weather401/BreakBuddy/releases/latest/download/appcast.xml"
APP_BUNDLE_NAME = "BreakBuddy.app"
# Recognize previous installations when checking distribution candidates.
APP_BUNDLE_NAMES = {APP_BUNDLE_NAME, "摸鱼搭子.app", "Another Day of the Grind.app", "Desk Days.app", "牛马的一天.app", "DeskDays.app", "IdleRoom.app"}
SPARKLE = Path("Contents/Frameworks/Sparkle.framework")
SPARKLE_COMPONENTS = (
    "Versions/Current/Autoupdate",
    "Versions/Current/Updater.app",
    "Versions/Current/XPCServices/Downloader.xpc",
    "Versions/Current/XPCServices/Installer.xpc",
)


def configure_updates(bundle, framework_path, public_key, run):
    framework = Path(framework_path).resolve()
    if not framework.is_dir() or not all((framework / part).exists() for part in SPARKLE_COMPONENTS):
        raise ValueError("Pass Sparkle.framework from an official Sparkle 2 release")
    try:
        key = base64.b64decode(public_key, validate=True)
    except binascii.Error as exc:
        raise ValueError("Invalid Sparkle public key") from exc
    if len(key) != 32:
        raise ValueError("The Sparkle public key must encode a 32-byte Ed25519 key")
    code = run("verify Sparkle framework", ["codesign", "--verify", "--deep", "--strict", str(framework)])
    if code:
        return code
    code = run("embed Sparkle", ["ditto", str(framework), str(bundle / SPARKLE)])
    if code:
        return code
    info = _bundle_info(bundle)
    info.update(SUFeedURL=UPDATE_FEED, SUPublicEDKey=public_key, SUEnableAutomaticChecks=False,
                SUAllowsAutomaticUpdates=False, SUVerifyUpdateBeforeExtraction=True)
    with (bundle / "Contents/Info.plist").open("wb") as stream:
        plistlib.dump(info, stream)
    return run("re-sign local update build", ["codesign", "--force", "--sign", "-", str(bundle)])


def developer_identities():
    result = subprocess.run(["security", "find-identity", "-v", "-p", "codesigning"],
                            text=True, capture_output=True, timeout=15, check=True)
    return re.findall(r'^\s*\d+\)\s+([0-9A-Fa-f]{40}) "Developer ID Application: ', result.stdout, re.MULTILINE)


def _bundle_info(path):
    if path.name not in APP_BUNDLE_NAMES:
        raise ValueError("Expected a path to an exported app bundle")
    with (path / "Contents" / "Info.plist").open("rb") as stream:
        return plistlib.load(stream)


def _check_developer_signature(bundle, run):
    code = run("verify bundle signature", ["codesign", "--verify", "--deep", "--strict", str(bundle)])
    if code:
        return code
    # Require a Developer ID Application-signing leaf for the application.
    requirement = "anchor apple generic and certificate leaf[field.1.2.840.113635.100.6.1.13] exists"
    return run("verify Developer ID Application", ["codesign", "--verify", f"-R={requirement}", str(bundle)])


def _archive(bundle, output, run):
    return run("encode macOS ZIP", ["ditto", "-c", "-k", "--sequesterRsrc", "--keepParent", str(bundle), str(output)], 180)


def _hash_file(path):
    sha = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            sha.update(chunk)
    return sha.hexdigest()


def sign(bundle_path, requested_identity, root, run, note):
    label = "Developer ID signing"
    if not bundle_path:
        note(label, "NOT_VERIFIED", "pass a release build from devflow build-macos --release")
        return 2
    bundle = Path(bundle_path).resolve()
    info = _bundle_info(bundle)
    if not (bundle.parent / "release-build").is_file():
        note(label, "NOT_VERIFIED", "this is not a devflow release build")
        return 2
    identities = developer_identities()
    if not identities:
        note(label, "NOT_VERIFIED", "no usable Developer ID Application signing identity in the keychain")
        return 2
    if requested_identity:
        identity = requested_identity.upper()
        if identity not in [item.upper() for item in identities]:
            note(label, "NOT_VERIFIED", "requested SHA-1 does not match an available Developer ID Application identity")
            return 2
    elif len(identities) == 1:
        identity = identities[0]
    else:
        note(label, "NOT_VERIFIED", "multiple Developer ID identities are available; pass --identity <SHA-1>")
        return 2
    if not info.get("CFBundleIdentifier") or info.get("LSUIElement") is not True:
        note(label, "FAIL", "bundle identifier or menu-bar agent marker is missing")
        return 1
    library = Path("Contents/Frameworks/libidle_room_activity.dylib")
    frameworks = bundle / library.parent
    signed_components = [library]
    expected = {library.name}
    if (bundle / SPARKLE).is_dir():
        expected.add(SPARKLE.name)
        signed_components.extend(SPARKLE / component for component in SPARKLE_COMPONENTS)
        signed_components.append(SPARKLE)
    if (not frameworks.is_dir() or not all((bundle / component).exists() for component in signed_components)
            or {p.name for p in frameworks.iterdir()} != expected
            or any((bundle / "Contents" / name).exists() for name in ("PlugIns", "Helpers", "XPCServices", "Library"))):
        note(label, "FAIL", "nested code layout changed; update the signing order")
        return 1
    release_root = root / "exports" / "direct"
    release_root.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="signing-", dir=release_root) as temp:
        stage = Path(temp) / "release"
        stage.mkdir()
        signed = stage / bundle.name
        code = run("copy release app", ["ditto", str(bundle), str(signed)])
        command = ["codesign", "--force", "--options", "runtime", "--timestamp", "--sign", identity]
        for component in signed_components:
            if code:
                break
            code = run(f"sign {component.name}", command + ["--preserve-metadata=entitlements", str(signed / component)])
        if code == 0:
            code = run("sign app", command + [str(signed)])
        if code == 0:
            code = _check_developer_signature(signed, run)
        if code == 0:
            dest = release_root / datetime.datetime.now().strftime("%Y%m%d-%H%M%S-%f")
            stage.rename(dest)
            note(label, "PASS", str(dest / signed.name))
        return code


def _run_notary(command, label, timeout, note):
    result = subprocess.run(command, text=True, capture_output=True, timeout=timeout)
    try:
        candidate = json.loads(result.stdout)
        payload = candidate if isinstance(candidate, dict) else {}
    except json.JSONDecodeError:
        payload = {}
    if result.returncode != 0:
        note(label, "NOT_VERIFIED", payload.get("message", result.stderr.strip() or "notarytool did not complete"))
    return result.returncode, payload


def notarize(bundle_path, profile, run, note):
    label = "Apple notarization"
    if not bundle_path or not profile:
        note(label, "NOT_VERIFIED", "pass the signed app and --notary-profile for an Xcode keychain profile")
        return 2
    bundle = Path(bundle_path).resolve()
    info = _bundle_info(bundle)
    if _check_developer_signature(bundle, run):
        return 1
    stage = bundle.parent
    with (stage / ".notarization.lock").open("a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            note(label, "NOT_VERIFIED", "another notarization process is using this candidate")
            return 2
        return _notarize_candidate(bundle, info, profile, run, note)


def macos_archive_name(info):
    version = info.get("CFBundleShortVersionString")
    if not isinstance(version, str) or not re.fullmatch(r"[0-9]+(?:\.[0-9]+){1,2}", version):
        raise ValueError("invalid bundle version")
    return f"BreakBuddy-{version}-macOS.zip"


def _notarize_candidate(bundle, info, profile, run, note):
    label = "Apple notarization"
    try:
        name = macos_archive_name(info)
    except ValueError as error:
        note("distribution ZIP", "FAIL", str(error))
        return 1
    stage = bundle.parent
    submitted = stage / "notary-input.zip"
    executable_name = info.get("CFBundleExecutable")
    if (not isinstance(executable_name, str) or not executable_name
            or executable_name in {".", ".."} or Path(executable_name).name != executable_name):
        note(label, "FAIL", "invalid CFBundleExecutable in Info.plist")
        return 1
    executable = bundle / "Contents" / "MacOS" / executable_name
    if not executable.is_file():
        note(label, "FAIL", f"bundle executable not found: {executable_name}")
        return 1
    executable_hash = _hash_file(executable)
    receipt = stage / "notary-submission.json"
    if not receipt.exists():
        if submitted.exists():
            note(label, "NOT_VERIFIED", "the previous submission has no saved receipt; check Apple notarytool history before resubmitting")
            return 2
        code, _ = _run_notary(["xcrun", "notarytool", "history", "--keychain-profile", profile,
                               "--output-format", "json"], "validate notarization credentials", 30, note)
        if code:
            return 2
        with tempfile.TemporaryDirectory(prefix="notary-input-", dir=stage) as temporary:
            pending = Path(temporary) / submitted.name
            code = _archive(bundle, pending, run)
            if code:
                return code
            pending.rename(submitted)
        code, response = _run_notary(["xcrun", "notarytool", "submit", str(submitted), "--keychain-profile",
                                    profile, "--output-format", "json"], label, 300, note)
        if code or not response.get("id"):
            note(label, "NOT_VERIFIED", "submission ID unavailable")
            return 2
        temporary_receipt = receipt.with_suffix(".tmp")
        temporary_receipt.write_text(json.dumps({"id": response["id"], "sha256": _hash_file(submitted),
                                                  "executable_sha256": executable_hash}, indent=2) + "\n",
                                     encoding="utf-8")
        temporary_receipt.replace(receipt)
    submission = json.loads(receipt.read_text(encoding="utf-8"))
    if (not isinstance(submission, dict) or not isinstance(submission.get("id"), str)
            or executable_hash != submission.get("executable_sha256")
            or not submitted.is_file() or _hash_file(submitted) != submission.get("sha256")):
        note(label, "FAIL", "notarization input changed")
        return 1
    code, response = _run_notary(["xcrun", "notarytool", "wait", submission["id"], "--keychain-profile",
                                profile, "--output-format", "json", "--timeout", "30m"], label, 1850, note)
    if code or response.get("status") != "Accepted":
        note(label, "NOT_VERIFIED", f"status {response.get('status', 'unavailable')}, submission {submission['id']}")
        return 2
    note(label, "PASS", f"Accepted, submission {submission['id']}")
    code = run("staple ticket to app", ["xcrun", "stapler", "staple", str(bundle)])
    if code:
        return code
    with tempfile.TemporaryDirectory(prefix="distribution-", dir=stage) as temporary:
        working = Path(temporary)
        archive = working / name
        extracted = working / "extracted"
        extracted.mkdir()
        code = _archive(bundle, archive, run)
        if code == 0:
            code = run("extract distribution ZIP", ["ditto", "-x", "-k", str(archive), str(extracted)])
        candidate = extracted / bundle.name
        if code == 0:
            code = _check_developer_signature(candidate, run)
        if code == 0:
            code = run("validate stapled ticket", ["xcrun", "stapler", "validate", str(candidate)])
        if code == 0:
            assessor = shutil.which("syspolicy_check")
            command = [assessor, "distribution", str(candidate)] if assessor else [
                "spctl", "--assess", "--type", "execute", "-v", str(candidate)]
            code = run("Gatekeeper distribution assessment", command)
        if code == 0:
            checksum = working / (name + ".sha256")
            checksum.write_text(f"{_hash_file(archive)}  {name}\n", encoding="utf-8")
            archive.replace(stage / name)
            checksum.replace(stage / checksum.name)
            note("distribution ZIP", "PASS", str(stage / name))
        return code
