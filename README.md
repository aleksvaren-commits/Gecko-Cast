# Gecko Cast

Lightweight wireless display receiver for Geckotouch interactive panels.

## Project goal

Replace the existing Quick Share receiver workflow with a Geckotouch-owned receiver application for wireless screen casting to the panel.

## Target hardware

- SoC: Amlogic A311D2
- Memory: 8 GB RAM
- Storage: 128 GB
- OS: Android 14
- Mainboard: C.A1516.61 (board specification supplied; exact Wi-Fi module variant is not yet confirmed)

## Target source devices

- Windows 10/11: native connection through **Win + K** using Miracast.
- iPhone/iPad: AirPlay screen mirroring.
- Android: supported native wireless-display protocol(s); compatibility depends on the source device and receiver implementation.

## Current engineering priorities

1. Inspect the factory firmware and identify the actual Wi-Fi chipset, driver capabilities, media codecs and relevant system services.
2. Prove Miracast Sink / Wi-Fi Direct feasibility on the target Android 14 build.
3. Prove AirPlay receiver feasibility.
4. Evaluate Android source-device compatibility.
5. Integrate proven receivers into one lightweight panel application.

## Important constraints

- The panel is the receiver; no companion app should be required for the basic Windows or iOS path.
- Local-network operation is preferred; internet access must not be required for core casting.
- A Wi-Fi hotspot does not by itself provide Miracast. Miracast commonly relies on Wi-Fi Direct / P2P and driver support.
- AirPlay, Miracast and Google Cast are different protocols. Support for one does not imply support for the others.
- Do not remove or replace the factory receiver until Gecko Cast passes device-level acceptance tests.
- Do not commit factory firmware, proprietary binaries, credentials, signing keys or other large/private artifacts to this repository.

## Repository layout

```text
docs/       Product requirements, architecture, hardware notes and roadmap
android/    Android receiver application (planned)
receiver/   Protocol receiver modules (planned)
tests/      Test plans and compatibility notes
.github/    CI workflows (planned)
```

## Status

Project foundation and technical discovery. No protocol compatibility is claimed until it is demonstrated on the target panel and documented in test results.
