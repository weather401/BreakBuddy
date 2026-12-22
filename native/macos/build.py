#!/usr/bin/env python3
"""Build the BreakBuddy activity extension against the installed Godot 4.7 API."""

import argparse
import json
from pathlib import Path
import shutil
import subprocess
import tempfile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("godot")
    args = parser.parse_args()
    godot = Path(args.godot).resolve()
    native_dir = Path(__file__).resolve().parent
    library_name = "libidle_room_activity.dylib"
    with tempfile.TemporaryDirectory(prefix="idleroom-activity-", dir=native_dir) as temporary:
        build_dir = Path(temporary)
        subprocess.run([godot, "--headless", "--log-file", str(build_dir / "godot.log"),
                        "--dump-gdextension-interface", "--dump-extension-api"],
                       cwd=build_dir, check=True)
        api = json.loads((build_dir / "extension_api.json").read_text(encoding="utf-8"))
        header = api["header"]
        if (header["version_major"], header["version_minor"]) != (4, 7):
            raise SystemExit("BreakBuddy requires the Godot 4.7 GDExtension API.")
        sizes = next(entry["sizes"] for entry in api["builtin_class_sizes"]
                     if entry["build_configuration"] == "float_64")
        if {entry["name"]: entry["size"] for entry in sizes
            if entry["name"] in {"String", "StringName"}} != {"String": 8, "StringName": 8}:
            raise SystemExit("Unsupported Godot String / StringName ABI sizes.")
        library = build_dir / library_name
        subprocess.run(["xcrun", "clang++", "-std=c++17", "-fobjc-arc", "-O2", "-Wall", "-Wextra",
                        "-arch", "arm64", "-arch", "x86_64", "-mmacosx-version-min=13.0",
                        "-dynamiclib", "-framework", "AppKit", "-framework", "CoreGraphics", "-framework", "ServiceManagement",
                        "-framework", "CoreLocation", "-framework", "UniformTypeIdentifiers",
                        "-install_name", f"@rpath/{library_name}", "-I", build_dir,
                        native_dir / "activity.mm", native_dir / "workspace_state.mm", native_dir / "login_item.mm",
                        native_dir / "weather_location.mm", native_dir / "desktop_instance.mm",
                        "-o", library], check=True)
        library.replace(native_dir / library_name)
        shutil.copyfile(native_dir / "activity.gdextension.in", build_dir / "activity.gdextension")
        (build_dir / "activity.gdextension").replace(native_dir / "activity.gdextension")
    # Load the library at Godot startup on fresh projects. This avoids the editor
    # trying to hot-load a newly generated, non-reloadable library mid-import.
    extension_list = native_dir.parents[1] / ".godot" / "extension_list.cfg"
    extension_list.parent.mkdir(exist_ok=True)
    entry = "res://native/macos/activity.gdextension"
    entries = extension_list.read_text(encoding="utf-8").splitlines() if extension_list.exists() else []
    if entry not in entries:
        extension_list.write_text("\n".join([*entries, entry]) + "\n", encoding="utf-8")
    print(f"Built native activity extension: {native_dir / library_name}")


if __name__ == "__main__":
    main()
