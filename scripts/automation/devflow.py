#!/usr/bin/env python3
"""Run repeatable local checks, keeping results and unverified stages distinct."""
import argparse
import datetime
import fcntl
import json
import os
import plistlib
from pathlib import Path
import re
import shlex
import shutil
import subprocess
import sys
import tempfile

import direct_distribution
import runtime_metrics

ROOT = Path(__file__).resolve().parents[2]
GODOT = os.environ.get('GODOT_BIN') or shutil.which('godot') or '/Applications/Godot.app/Contents/MacOS/Godot'
RECORDS = []


def note(label, status, detail):
    RECORDS.append({'label': label, 'status': status, 'detail': detail})
    print(f'{status}: {label}: {detail}', flush=True)


def execute(label, command, timeout=120, interactive=False):
    print('$', shlex.join(map(str, command)), flush=True)
    try:
        result = subprocess.run(command, cwd=ROOT, capture_output=not interactive, text=True, timeout=timeout)
        output = '' if interactive else (result.stdout or '') + (result.stderr or '')
        diagnostics = output
        if os.environ.get('IDLEROOM_OFFLINE_VALIDATION') == '1':
            # The managed shell limits the system certificate store and editor profiler cache.
            diagnostics = re.sub(r'ERROR: Condition "ret != noErr" is true. Returning: ""\n'
                                 r' +at: get_system_ca_certificates \(platform/macos/os_macos\.mm:\d+\)\n',
                                 '', diagnostics)
            if '--editor' in command or '--export-debug' in command or '--export-release' in command:
                diagnostics = re.sub(r'ERROR: Could not create ObjectDB Snapshots directory: user://\n'
                                     r' +at: _get_and_create_snapshot_storage_dir [^\n]+\n', '', diagnostics)
        code = result.returncode or (1 if 'ERROR:' in diagnostics else 0)
        if output: print(output, end='' if output.endswith('\n') else '\n')
        detail = f'exit {code}'
    except (OSError, subprocess.TimeoutExpired) as exc:
        code, output, detail = 1, '', str(exc)
        print(detail)
    RECORDS.append({'label': label, 'command': list(map(str, command)), 'status': 'PASS' if code == 0 else 'FAIL', 'exit_code': code, 'detail': detail, 'output': output})
    return code


def save(command, code):
    directory = ROOT / 'reports'
    directory.mkdir(exist_ok=True)
    now = datetime.datetime.now().astimezone()
    status = 'PASS' if code == 0 else 'NOT_VERIFIED' if code == 2 else 'FAIL'
    unverified = ['macOS interactive desktop behavior']
    if command == 'sign-direct' and code == 0:
        unverified.append('Apple notarization')
    elif command != 'notarize-direct' or code != 0:
        unverified.append('Developer ID and notarization')
    result = {'time': now.isoformat(), 'workflow': command, 'status': status, 'exit_code': code,
              'checks': RECORDS, 'not_verified': unverified}
    filename = directory / (now.strftime('%Y%m%d-%H%M%S-%f') + '-' + command + '.json')
    filename.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n')
    print(f'{status} | Report: {filename}')


def doctor():
    for label, command in [('Godot', [GODOT, '--version']), ('Python', [sys.executable, '--version']),
                           ('Git', ['git', '--version']), ('macOS SDK', ['xcrun', '--sdk', 'macosx', '--show-sdk-version'])]:
        execute(label, command, 30)
    version_check = RECORDS[0]
    match = re.match(r'(\d+\.\d+\.\d+\.stable)', version_check['output'])
    if not match or any(item['status'] == 'FAIL' for item in RECORDS):
        return 1
    template = Path.home() / 'Library/Application Support/Godot/export_templates' / match.group(1) / 'macos.zip'
    note('macOS export template', 'PASS' if template.is_file() else 'NOT_VERIFIED', str(template))
    return 0 if template.is_file() else 2


def import_project():
    for name in ('reports', 'exports'):
        folder = ROOT / name
        folder.mkdir(exist_ok=True)
        (folder / '.gdignore').touch(exist_ok=True)
    return execute('Godot import', [GODOT, '--headless', '--path', str(ROOT), '--editor', '--import'])


def build_native():
    return execute('macOS activity extension', [sys.executable, str(ROOT / 'native/macos/build.py'), GODOT])


def build_macos(release=False, sparkle_framework=None, update_public_key=None):
    code = doctor() or build_native() or import_project()
    if code:
        return code
    exports = ROOT / 'exports' / 'macos'
    exports.mkdir(parents=True, exist_ok=True)
    dest = exports / datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')
    mode = '--export-release' if release else '--export-debug'
    name = direct_distribution.APP_BUNDLE_NAME
    with tempfile.TemporaryDirectory(prefix='.build-', dir=exports) as temporary:
        stage = Path(temporary)
        bundle = stage / name
        code = execute('macOS export', [GODOT, '--headless', '--path', str(ROOT), mode, 'macOS', str(bundle)], 600)
        if code:
            return code
        notices = bundle / 'Contents' / 'Resources' / 'Licenses'
        shutil.copytree(ROOT / 'docs' / 'third-party', notices / 'docs' / 'third-party')
        shutil.copy2(ROOT / 'LICENSE', notices / 'LICENSE')
        shutil.copy2(ROOT / 'docs' / 'privacy-and-credits.md', notices / 'docs' / 'privacy-and-credits.md')
        if sparkle_framework:
            code = direct_distribution.configure_updates(bundle, sparkle_framework, update_public_key, execute)
        else:
            code = execute('re-sign with license notices', [
                '/usr/bin/codesign', '--force', '--sign', '-', str(bundle)])
        if code:
            return code

        # Give the signed binaries fresh filesystem identities before macOS loads
        # them, so no cached code-signing pages from the export can carry over.
        ready = stage / 'ready'
        ready.mkdir()
        candidate = ready / name
        code = execute('copy signed macOS app', ['/usr/bin/ditto', str(bundle), str(candidate)], 180)
        if code:
            return code
        launcher = bundle.with_suffix('.command')
        if launcher.is_file():
            shutil.copy2(launcher, ready / launcher.name)
        with (candidate / 'Contents' / 'Info.plist').open('rb') as plist:
            config = plistlib.load(plist)
        if config.get('LSUIElement') is not True:
            note('macOS agent', 'FAIL', 'LSUIElement is missing')
            return 1
        main = Path('Contents/MacOS') / config['CFBundleExecutable']
        native = Path('Contents/Frameworks/libidle_room_activity.dylib')
        if not (candidate / native).is_file():
            note('exported activity extension', 'FAIL', 'native dylib is missing from the app')
            return 1
        if any((candidate / path).samefile(bundle / path) for path in (main, native)):
            note('macOS export copy', 'FAIL', 'the signed copy shares a binary with the export staging area')
            return 1
        code = execute('macOS signature check', [
            '/usr/bin/codesign', '--verify', '--deep', '--strict', '--all-architectures', str(candidate)])
        if code:
            return code
        code = execute('exported activity smoke', [str(candidate / main), '--headless', '--log-file',
                       str(ready / 'activity-smoke.log'), '--', '--verify-activity'], 35)
        if code:
            return code
        if release:
            (ready / 'release-build').touch()
        ready.rename(dest)

    note('exported activity extension', 'PASS', str(dest / name / native))
    note('local app', 'PASS', str(dest / name / main))
    return 0



def package_macos(bundle_path):
    if not bundle_path:
        note('macOS ZIP', 'NOT_VERIFIED', 'pass the path to an exported app bundle')
        return 2
    bundle = Path(bundle_path).resolve()
    try:
        info = direct_distribution._bundle_info(bundle)
        target = bundle.with_name(direct_distribution.macos_archive_name(info))
    except (ValueError, OSError, plistlib.InvalidFileException) as error:
        note('macOS ZIP', 'FAIL', str(error))
        return 1
    with tempfile.TemporaryDirectory(prefix='idle-room-package-', dir=bundle.parent) as temporary:
        stage = Path(temporary)
        archive = stage / target.name
        extracted = stage / 'extracted'
        extracted.mkdir()
        code = execute('macOS ZIP create', ['ditto', '-c', '-k', '--sequesterRsrc', '--keepParent',
                                           str(bundle), str(archive)], 120)
        if code == 0:
            code = execute('macOS ZIP extract verification', ['ditto', '-x', '-k', str(archive), str(extracted)])
        if code == 0:
            code = execute('macOS ZIP signature verification', ['codesign', '--verify', '--deep', '--strict', '--all-architectures',
                                                                str(extracted / bundle.name)])
        if code == 0:
            archive.replace(target)
            note('macOS ZIP', 'PASS', str(target))
        return code

def measure_macos(target, duration, interval):
    label = 'macOS runtime metrics'
    if not target:
        note(label, 'NOT_VERIFIED', 'pass the path of an already-running app bundle')
        return 2
    try:
        executable = runtime_metrics.bundle_executable(Path(target).resolve())
        processes = runtime_metrics.idle_room_processes()
        if len(processes) != 1 or executable not in processes.values():
            note(label, 'NOT_VERIFIED', 'expected exactly one running BreakBuddy process matching that app')
            return 2
        reports = ROOT / 'reports'
        reports.mkdir(exist_ok=True)
        output = reports / (datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f') + '-runtime.csv')
        print(f'Sampling BreakBuddy for {duration:g}s → {output}', flush=True)
        metrics = runtime_metrics.measure(next(iter(processes)), duration, interval, output,
                                          read=runtime_metrics.process_sampler())
    except (OSError, subprocess.TimeoutExpired) as error:
        note(label, 'NOT_VERIFIED', str(error))
        return 2
    complete = metrics['complete'] and metrics['samples'] > 0 and (
        metrics['main_display_awake_samples'] == metrics['samples'])
    detail = str(output)
    if metrics['main_display_awake_samples'] != metrics['samples']:
        detail += ' (some samples lack a confirmed awake display)'
    note(label, 'PASS' if complete else 'NOT_VERIFIED', detail)
    RECORDS[-1]['metrics'] = metrics
    print(json.dumps(metrics, ensure_ascii=False))
    return 0 if complete else 2


def run_desktop_check(label, command, timeout, interactive=False):
    lock_dir = ROOT / 'reports'
    lock_dir.mkdir(exist_ok=True)
    with (lock_dir / '.desktop-validation.lock').open('a') as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            note(label, 'NOT_VERIFIED', 'Another devflow desktop session is already running')
            return 2
        try:
            if runtime_metrics.idle_room_processes():
                note(label, 'NOT_VERIFIED', 'BreakBuddy is already running; close it before launching a validation build')
                return 2
            display_issue = runtime_metrics.desktop_display_issue()
            if display_issue:
                note(label, 'NOT_VERIFIED', display_issue)
                return 2
            if not runtime_metrics.console_unlocked():
                note(label, 'NOT_VERIFIED', 'Desktop is locked or console lock status is unavailable')
                return 2
        except (OSError, subprocess.SubprocessError) as error:
            note(label, 'NOT_VERIFIED', str(error))
            return 2
        return execute(label, command, timeout, interactive)


def main():
    parser = argparse.ArgumentParser(description='Godot desktop development checks')
    parser.add_argument('command', choices=['doctor', 'resume', 'import', 'test', 'run', 'build-native', 'check-ui',
                                            'build-macos', 'package-macos', 'measure-macos', 'release-check',
                                            'sign-direct', 'notarize-direct', 'report'])
    parser.add_argument('target', nargs='?')
    parser.add_argument('--release', action='store_true', help='Use the Godot release template')
    parser.add_argument('--identity', help='Developer ID Application SHA-1, for sign-direct')
    parser.add_argument('--notary-profile', help='Xcode keychain profile name, for notarize-direct')
    parser.add_argument('--sparkle-framework', help='Path to Sparkle.framework for an update-enabled build')
    parser.add_argument('--update-public-key', help='Sparkle Ed25519 public key for an update-enabled build')
    parser.add_argument('--duration', type=int, default=28800, help='Runtime sampling seconds')
    parser.add_argument('--interval', type=int, default=5, help='Runtime sampling interval in seconds')
    args = parser.parse_args()
    if args.duration <= 0 or args.interval <= 0:
        parser.error('duration and interval must be positive')
    if bool(args.sparkle_framework) != bool(args.update_public_key):
        parser.error('pass --sparkle-framework and --update-public-key together')
    cmd = args.command
    code = 1
    try:
        if cmd == 'doctor':
            code = doctor()
        elif cmd == 'build-native':
            code = build_native()
        elif cmd == 'import':
            code = import_project()
        elif cmd == 'test':
            (ROOT / 'reports').mkdir(exist_ok=True)
            code = import_project()
            if code == 0:
                tests = sorted((ROOT / 'tests').glob('test_*.gd'))
                if not tests:
                    note('tests', 'NOT_VERIFIED', 'no GDScript tests found')
                    code = 2
                else:
                    codes = [execute(test.name, [GODOT, '--headless', '--path', str(ROOT), '--log-file', str(ROOT / 'reports' / (test.stem + '.log')),
                                                 '--script', str(test), '--', '--preview'])
                             for test in tests]
                    code = int(any(codes))
        elif cmd == 'run':
            code = run_desktop_check('desktop run', [GODOT, '--path', str(ROOT)], 86400, interactive=True)
        elif cmd == 'check-ui':
            if not args.target:
                note('exported app', 'NOT_VERIFIED', 'pass the path to an exported app bundle')
                code = 2
            else:
                executable = runtime_metrics.bundle_executable(Path(args.target).resolve())
                code = run_desktop_check('native desktop smoke', [str(executable), '--', '--preview', '--verify-desktop'], 35)
                note('real desktop interaction', 'NOT_VERIFIED',
                     'click-through between apps, drag gesture, focus, and visible desktop overlay require UI observation')
                code = code or 2
        elif cmd == 'build-macos':
            code = build_macos(args.release, args.sparkle_framework, args.update_public_key)
        elif cmd == 'package-macos':
            code = package_macos(args.target)
        elif cmd == 'measure-macos':
            code = measure_macos(args.target, args.duration, args.interval)
        elif cmd == 'release-check':
            code = doctor()
            if code == 0:
                code = execute('Apple notarization tool', ['xcrun', 'notarytool', '--version'], 15)
            if code == 0:
                identities = direct_distribution.developer_identities()
                note('Developer ID Application', 'PASS' if identities else 'NOT_VERIFIED',
                     f'{len(identities)} usable identities found')
                note('distribution', 'NOT_VERIFIED', 'notarization and clean-machine launch require a signed candidate')
                code = 2
        elif cmd == 'sign-direct':
            code = direct_distribution.sign(args.target, args.identity, ROOT, execute, note)
        elif cmd == 'notarize-direct':
            code = direct_distribution.notarize(args.target, args.notary_profile, execute, note)
        elif cmd == 'resume':
            code = execute('git status', ['git', 'status', '--short', '--branch'], 30) if (ROOT / '.git').exists() else 0
            for folder in ('in_progress', 'blocked', 'backlog'):
                print(folder, ':', ', '.join(path.name for path in (ROOT / 'tasks' / folder).glob('*.md')) or 'empty')
        elif cmd == 'report':
            reports = sorted((ROOT / 'reports').glob('*.json'), reverse=True)
            for path in reports[:5]:
                print(path.name, json.loads(path.read_text()).get('status', 'legacy'))
            code = 0 if reports else 2
        return code
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        code = 1
        note(cmd, 'FAIL', str(error))
        return code
    finally:
        save(cmd, code)


if __name__ == '__main__':
    sys.exit(main())
