"""Unit tests for find_simulator.py (R10)."""

import io
import json
import unittest
from unittest.mock import patch

import find_simulator

PLAIN_27_2 = "com.apple.CoreSimulator.SimRuntime.iOS-27-2"
VARIANT_27_2 = "com.apple.CoreSimulator.SimRuntime.iOS-27-2-iPhone19-4"
POINT_RELEASE_27_2_1 = "com.apple.CoreSimulator.SimRuntime.iOS-27-2-1"
TARGET_NAME = "iPhone 18 Pro"
TARGET_OS = "27.2"


def device(udid: str, name: str = TARGET_NAME, available: bool = True) -> dict:
    return {"udid": udid, "name": name, "isAvailable": available}


def run_cli(argv: list[str], devices: dict) -> tuple[int, str, str]:
    stdin = io.StringIO(json.dumps({"devices": devices}))
    stdout = io.StringIO()
    stderr = io.StringIO()
    with (
        patch("sys.argv", ["find_simulator.py", *argv]),
        patch("sys.stdin", stdin),
        patch("sys.stdout", stdout),
        patch("sys.stderr", stderr),
    ):
        code = find_simulator.main()
    return code, stdout.getvalue(), stderr.getvalue()


class FindSimulatorTests(unittest.TestCase):
    def test_findSimulators_whenExactRuntimeMatches_returnsUDID(self) -> None:
        # Arrange
        devices = {PLAIN_27_2: [device("UDID-EXACT")]}

        # Act
        matches = find_simulator.find_simulators(devices, TARGET_NAME, TARGET_OS)

        # Assert
        self.assertEqual(matches, ["UDID-EXACT"])

    def test_findSimulators_whenOnlyDeviceVariantMatches_returnsVariantUDID(self) -> None:
        # Arrange
        devices = {VARIANT_27_2: [device("UDID-VARIANT")]}

        # Act
        matches = find_simulator.find_simulators(devices, TARGET_NAME, TARGET_OS)

        # Assert
        self.assertEqual(matches, ["UDID-VARIANT"])

    def test_findSimulators_whenExactAndVariantMatch_ordersExactBeforeVariant(self) -> None:
        # Arrange
        devices = {
            VARIANT_27_2: [device("UDID-VARIANT")],
            PLAIN_27_2: [device("UDID-EXACT")],
        }

        # Act
        matches = find_simulator.find_simulators(devices, TARGET_NAME, TARGET_OS)

        # Assert
        self.assertEqual(matches, ["UDID-EXACT", "UDID-VARIANT"])

    def test_findSimulators_whenOnlyPointReleaseExists_returnsEmptyList(self) -> None:
        # Arrange
        devices = {POINT_RELEASE_27_2_1: [device("UDID-27-2-1")]}

        # Act
        matches = find_simulator.find_simulators(devices, TARGET_NAME, TARGET_OS)

        # Assert
        self.assertEqual(matches, [])

    def test_findSimulators_whenDeviceIsUnavailable_skipsUnavailableDevice(self) -> None:
        # Arrange
        devices = {
            PLAIN_27_2: [
                device("UDID-UNAVAILABLE", available=False),
                device("UDID-AVAILABLE", available=True),
            ]
        }

        # Act
        matches = find_simulator.find_simulators(devices, TARGET_NAME, TARGET_OS)

        # Assert
        self.assertEqual(matches, ["UDID-AVAILABLE"])

    def test_main_whenMultipleSimulatorsMatch_printsFirstUDIDAndLogsRuntime(self) -> None:
        # Arrange
        devices = {
            VARIANT_27_2: [device("UDID-VARIANT")],
            PLAIN_27_2: [device("UDID-EXACT")],
        }

        # Act
        result = run_cli([TARGET_NAME, TARGET_OS], devices)

        # Assert
        self.assertEqual(
            result,
            (
                0,
                "UDID-EXACT\n",
                "2 available iPhone 18 Pro with iOS 27.2; using the first.\n"
                "Found iPhone 18 Pro (UDID-EXACT) on runtime iOS-27-2.\n",
            ),
        )

    def test_main_whenNoSimulatorMatches_returnsExitCodeOne(self) -> None:
        # Arrange
        devices = {POINT_RELEASE_27_2_1: [device("UDID-27-2-1")]}

        # Act
        code, stdout, _ = run_cli([TARGET_NAME, TARGET_OS], devices)

        # Assert
        self.assertEqual((code, stdout), (1, ""))

    def test_main_whenArgumentsAreWrong_returnsExitCodeTwo(self) -> None:
        # Arrange
        devices: dict = {}

        # Act
        code, stdout, _ = run_cli([TARGET_NAME], devices)

        # Assert
        self.assertEqual((code, stdout), (2, ""))


if __name__ == "__main__":
    unittest.main()
