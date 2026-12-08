#!/usr/bin/env python3
"""Prints why tests failed, straight into the CI log.

Usage: print_test_failures.py <path to .xcresult>

For every failed test it prints the failure messages and the test's steps with the time each
one started (taps, waits, launches), so a failure can be read in the job log without
downloading the result bundle. Needs Xcode 16 or later (`xcresulttool get test-results`).
"""

import json
import subprocess
import sys


def xcresulttool(*arguments):
    """Runs `xcrun xcresulttool get test-results ...` and returns its JSON, or None."""
    command = ["xcrun", "xcresulttool", "get", "test-results", *arguments]
    result = subprocess.run(command, capture_output=True, text=True, check=False)
    if result.returncode != 0:
        print(f"(xcresulttool {' '.join(arguments[:1])} failed: {result.stderr.strip()})")
        return None
    return json.loads(result.stdout)


def failed_tests(node):
    """Yields every failed test case under `node`."""
    if node.get("nodeType") == "Test Case" and node.get("result") == "Failed":
        yield node
    for child in node.get("children", []):
        yield from failed_tests(child)


def print_activities(activities, started, depth=0):
    """Prints each step and its children, with seconds since the test started."""
    for activity in activities:
        offset = activity.get("startTime", started) - started
        marker = "  <-- failure" if activity.get("isAssociatedWithFailure") else ""
        print(f"{offset:8.1f}s {'  ' * depth}{activity.get('title', '?')}{marker}")
        print_activities(activity.get("childActivities", []), started, depth + 1)


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    path = sys.argv[1]

    tree = xcresulttool("tests", "--path", path)
    if tree is None:
        return
    failures = [test for node in tree.get("testNodes", []) for test in failed_tests(node)]
    if not failures:
        print("No failed tests in the result bundle (the failure was outside the tests).")
        return

    for test in failures:
        identifier = test.get("nodeIdentifierURL") or test.get("nodeIdentifier", "?")
        print(f"FAILED {test.get('name', identifier)}")
        for child in test.get("children", []):
            if child.get("nodeType") == "Failure Message":
                print(f"  {child.get('name', '')}")
        print(f"::group::Steps of {test.get('name', identifier)}")
        details = xcresulttool("activities", "--test-id", identifier, "--path", path)
        for run in (details or {}).get("testRuns", []):
            activities = run.get("activities", [])
            if not activities:
                continue
            device = run.get("device", {}).get("deviceName", "")
            print(f"Steps{f' on {device}' if device else ''}:")
            print_activities(activities, activities[0].get("startTime", 0))
        print("::endgroup::")


if __name__ == "__main__":
    main()
