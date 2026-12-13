"""Prints the UDID of the available simulator with the given name and iOS version.

CI boots that one simulator once and runs every simulator stage on it (R10, ci.yml).

Usage:
  xcrun simctl list devices available --json | python3 find_simulator.py "iPhone 18 Pro" 27.2

Exit status 1 when no such simulator is available, so the CI step fails with that message.
"""

import json
import sys

RUNTIME_PREFIX = "com.apple.CoreSimulator.SimRuntime.iOS-"


def find_simulators(devices: dict, name: str, version: str) -> list:
    """UDIDs of the available simulators named `name` on iOS `version`, exact runtime first.

    Xcode can list device-specific variants of a runtime ("iOS-27-2-iPhone19-4") next to the
    runtime itself ("iOS-27-2"); both count, the plain runtime first.
    """
    runtime = RUNTIME_PREFIX + version.replace(".", "-")
    exact, variants = [], []
    for key, entries in devices.items():
        if key == runtime:
            bucket = exact
        elif key.startswith(runtime + "-"):
            bucket = variants
        else:
            continue
        for device in entries:
            if device.get("name") == name and device.get("isAvailable", True):
                bucket.append(device["udid"])
    return exact + variants


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: find_simulator.py <device name> <iOS version>", file=sys.stderr)
        return 2
    name, version = sys.argv[1], sys.argv[2]
    matches = find_simulators(json.load(sys.stdin)["devices"], name, version)
    if not matches:
        print(f"No available {name} with iOS {version}.", file=sys.stderr)
        return 1
    if len(matches) > 1:
        print(f"{len(matches)} available {name} with iOS {version}; using the first.", file=sys.stderr)
    print(matches[0])
    return 0


if __name__ == "__main__":
    sys.exit(main())
