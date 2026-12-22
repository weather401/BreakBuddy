"""Read per-process macOS metrics without launching the app or recording its activity."""

import csv
import ctypes
from pathlib import Path
import plistlib
import re
import subprocess
import time

MEBIBYTE = 1024 * 1024
NANOSECONDS = 1_000_000_000


class ResourceUsage(ctypes.Structure):
    # Darwin sys/resource.h, RUSAGE_INFO_V0.
    _fields_ = [
        ("uuid", ctypes.c_uint8 * 16),
        ("user_time", ctypes.c_uint64),
        ("system_time", ctypes.c_uint64),
        ("idle_wakeups", ctypes.c_uint64),
        ("interrupt_wakeups", ctypes.c_uint64),
        ("pageins", ctypes.c_uint64),
        ("wired_size", ctypes.c_uint64),
        ("resident_size", ctypes.c_uint64),
        ("physical_footprint", ctypes.c_uint64),
        ("start_abstime", ctypes.c_uint64),
        ("exit_abstime", ctypes.c_uint64),
    ]


def process_sampler():
    # Darwin reports rusage CPU counters in Mach ticks. Their duration differs
    # between Intel and Apple Silicon. Normalize once at the sampling boundary.
    timebase = (ctypes.c_uint32 * 2)()
    if ctypes.CDLL(None).mach_timebase_info(ctypes.byref(timebase)) != 0 or not timebase[1]:
        raise OSError("Could not determine the Mach clock timebase")
    numer, denom = timebase
    library = ctypes.CDLL("/usr/lib/libproc.dylib", use_errno=True)
    sample = library.proc_pid_rusage
    sample.argtypes = [ctypes.c_int, ctypes.c_int, ctypes.POINTER(ResourceUsage)]
    sample.restype = ctypes.c_int

    def read(pid):
        value = ResourceUsage()
        if sample(pid, 0, ctypes.byref(value)) != 0:
            raise ProcessLookupError(f"macOS could not sample process {pid}, errno {ctypes.get_errno()}")
        value.user_time = value.user_time * numer // denom
        value.system_time = value.system_time * numer // denom
        return value

    return read


def desktop_display_issue():
    graphics = ctypes.CDLL("/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics")
    display = graphics.CGMainDisplayID
    display.restype = ctypes.c_uint32
    main_screen = display()
    if not main_screen:
        return "This session cannot access a macOS display. Use the app from the active desktop session."
    is_active = graphics.CGDisplayIsActive
    is_asleep = graphics.CGDisplayIsAsleep
    for check in (is_active, is_asleep):
        check.argtypes = [ctypes.c_uint32]
        check.restype = ctypes.c_uint32
    if not is_active(main_screen) or is_asleep(main_screen):
        return "The Mac display is inactive or asleep."
    return None


def display_is_awake():
    return desktop_display_issue() is None


def console_unlocked():
    result = subprocess.run(["/usr/sbin/ioreg", "-n", "Root", "-d1", "-w0"],
                            capture_output=True, text=True, timeout=10, check=True)
    state = re.search(r'^\s*"IOConsoleLocked" = (Yes|No)$', result.stdout, re.MULTILINE)
    return state is not None and state.group(1) == "No"


def bundle_executable(bundle):
    with (bundle / "Contents" / "Info.plist").open("rb") as stream:
        executable = plistlib.load(stream)["CFBundleExecutable"]
    return bundle / "Contents" / "MacOS" / executable


def idle_room_processes():
    probe = subprocess.run(
        ["/usr/sbin/lsof", "-c", "BreakBuddy", "-c", "摸鱼搭子", "-c", "IdleRoom", "-c", "Desk Days", "-c", "A Wage Slave", "-c", "Another Day",
         "-c", "牛马的一天", "-a", "-d", "txt", "-Fn"],
        capture_output=True, text=True, timeout=10,
    )
    if probe.returncode not in (0, 1) or probe.stderr.strip():
        raise OSError("Could not check for an existing BreakBuddy process")
    processes = {}
    pid = None
    for line in probe.stdout.splitlines():
        if line.startswith("p") and line[1:].isdigit():
            pid = int(line[1:])
        elif pid is not None and line.endswith(("/BreakBuddy.app/Contents/MacOS/BreakBuddy",
                                               "/摸鱼搭子.app/Contents/MacOS/摸鱼搭子",
                                               "/IdleRoom.app/Contents/MacOS/IdleRoom",
                                               "/DeskDays.app/Contents/MacOS/Desk Days",
                                               "/Desk Days.app/Contents/MacOS/Desk Days",
                                               "/A Wage Slave’s Day.app/Contents/MacOS/A Wage Slave’s Day",
                                               "/Another Day of the Grind.app/Contents/MacOS/Another Day of the Grind",
                                               "/牛马的一天.app/Contents/MacOS/牛马的一天")):
            processes[pid] = Path(line[1:]).resolve()
    return processes


def _cpu_time(usage):
    return usage.user_time + usage.system_time


def measure(pid, duration, interval, output, *, read, awake=display_is_awake):
    previous = read(pid)
    start_id = previous.start_abstime
    started = time.monotonic()
    last = started
    elapsed = 0.0
    count = 0
    total_cpu = 0
    footprint_start = previous.physical_footprint
    footprint_end = footprint_start
    peak = footprint_start
    awake_count = 0
    interrupted = False

    with output.open("x", encoding="utf-8", newline="") as stream:
        rows = csv.writer(stream)
        rows.writerow(["elapsed_seconds", "interval_seconds", "cpu_percent_of_one_core",
                       "resident_bytes", "physical_bytes", "main_display_awake"])
        try:
            while elapsed < duration:
                time.sleep(min(interval, duration - elapsed))
                current = read(pid)
                now = time.monotonic()
                if current.start_abstime != start_id or current.exit_abstime:
                    break
                dt = now - last
                step_cpu = _cpu_time(current) - _cpu_time(previous)
                if dt <= 0 or step_cpu < 0:
                    break
                elapsed = now - started
                screen_awake = awake()
                rows.writerow([round(elapsed, 3), round(dt, 3), round(100 * step_cpu / NANOSECONDS / dt, 3),
                               current.resident_size, current.physical_footprint, int(screen_awake)])
                stream.flush()
                total_cpu += step_cpu
                awake_count += int(screen_awake)
                footprint_end = current.physical_footprint
                peak = max(peak, footprint_end)
                count += 1
                last, previous = now, current
        except (ProcessLookupError, KeyboardInterrupt):
            interrupted = True

    return {
        "seconds": round(elapsed, 3),
        "samples": count,
        "average_cpu_percent_of_one_core": round(100 * total_cpu / NANOSECONDS / elapsed, 3) if elapsed else None,
        "physical_footprint_start_mib": round(footprint_start / MEBIBYTE, 2),
        "physical_footprint_end_mib": round(footprint_end / MEBIBYTE, 2),
        "physical_footprint_peak_mib": round(peak / MEBIBYTE, 2),
        "main_display_awake_samples": awake_count,
        "complete": not interrupted and elapsed >= duration,
    }
