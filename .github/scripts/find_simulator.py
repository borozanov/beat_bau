"""Prints the UDID of the available simulator with the given name and iOS version.

CI boots that one simulator once and runs every simulator stage on it (R10, ci.yml).

Usage:
  xcrun simctl list devices available --json | python3 find_simulator.py "iPhone 18 Pro" 27.2

Exit status 1 when no such simulator is available, so the CI step fails with that message.
"""

import json
import re
import sys

SIMRUNTIME_PREFIX = "com.apple.CoreSimulator.SimRuntime."
RUNTIME_PREFIX = SIMRUNTIME_PREFIX + "iOS-"
VARIANT_SUFFIX = re.compile(r"[A-Za-z][A-Za-z0-9-]*")


def find_simulator_matches(devices: dict, name: str, version: str) -> list[tuple[str, str]]:
    """(UDID, short runtime key) pairs for available `name` simulators on iOS `version`.

    Xcode can list device-specific variants of a runtime ("iOS-27-2-iPhone19-4") next to the
    runtime itself ("iOS-27-2"); both count, the plain runtime first. Point releases such as
    "iOS-27-2-1" start with a digit after the version and do not match.
    """
    runtime = RUNTIME_PREFIX + version.replace(".", "-")
    variant_prefix = runtime + "-"
    exact, variants = [], []
    for key, entries in devices.items():
        if key == runtime:
            bucket = exact
        elif key.startswith(variant_prefix) and VARIANT_SUFFIX.fullmatch(key[len(variant_prefix):]):
            bucket = variants
        else:
            continue
        short_runtime = key.removeprefix(SIMRUNTIME_PREFIX)
        for device in entries:
            if device.get("name") == name and device.get("isAvailable", True):
                bucket.append((device["udid"], short_runtime))
    return exact + variants


def find_simulators(devices: dict, name: str, version: str) -> list[str]:
    """UDIDs of the available simulators named `name` on iOS `version`, exact runtime first."""
    return [udid for udid, _ in find_simulator_matches(devices, name, version)]


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: find_simulator.py <device name> <iOS version>", file=sys.stderr)
        return 2
    name, version = sys.argv[1], sys.argv[2]
    matches = find_simulator_matches(json.load(sys.stdin)["devices"], name, version)
    if not matches:
        print(f"No available {name} with iOS {version}.", file=sys.stderr)
        return 1
    if len(matches) > 1:
        print(f"{len(matches)} available {name} with iOS {version}; using the first.", file=sys.stderr)
    udid, runtime_name = matches[0]
    print(f"Found {name} ({udid}) on runtime {runtime_name}.", file=sys.stderr)
    print(udid)
    return 0


if __name__ == "__main__":
    sys.exit(main())
