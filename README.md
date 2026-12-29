# Gecko Cast

Gecko Cast is the Geckotouch-branded wireless screen receiver for interactive panels.

## Current implementation

The first working receiver path is AirPlay. The project builds a pinned GPL-3.0 Android AirPlay receiver as the Gecko Cast application:
- Android application ID: `com.geckotouch.cast`
- Launcher label: `Gecko Cast`
- Native AirPlay receiver, discovery, video and audio pipeline are retained from the pinned upstream implementation.
- The receiver has been manually tested on a Geckotouch panel: an iPhone successfully discovered the receiver and mirrored content. This is an initial device proof, not a complete release acceptance test.

The previous standalone Gecko Cast shell is still built separately by CI for development comparison. The branded AirPlay APK is the current device-test target.

## Target hardware

- SoC: Amlogic A311D2
- Memory: 8 GB RAM
- Storage: 128 GB
- OS baseline: Android 14
- Mainboard: C.A1516.61
- Exact installed Wi-Fi module and driver: not yet confirmed.

## Target source devices

- iPhone/iPad: AirPlay screen mirroring — working on the test panel.
- Windows 10/11: Miracast receiver through Win + K — not implemented / not yet proven.
- Android: protocol support depends on source-device vendor and must be tested separately.

## Engineering priorities

1. Preserve the working AirPlay receiver and maintain it as the first Gecko Cast protocol adapter.
2. Replace remaining upstream visual identity with Geckotouch branding and a panel-first waiting screen.
3. Validate AirPlay stability, reconnect, sleep/wake, audio and long-running sessions on target panels.
4. Identify the installed Wi-Fi module, driver and Android framework support.
5. Investigate Miracast Sink / Wi-Fi Direct feasibility for Windows.
6. Evaluate Android source-device compatibility without claiming universal support.

## Important constraints

- The panel is the receiver; no companion app should be required for the basic Windows or iOS path.
- Local-network operation is preferred; internet access must not be required for core casting.
- A Wi-Fi hotspot does not by itself provide Miracast. Miracast commonly relies on Wi-Fi Direct / P2P and driver support.
- AirPlay, Miracast and Google Cast are different protocols. Support for one does not imply support for the others.
- Keep the factory receiver available until Gecko Cast passes device-level acceptance tests.
- Do not commit factory firmware, proprietary binaries, credentials, signing keys or private artifacts to this repository.

## Licensing

The AirPlay receiver is based on a pinned GPL-3.0 upstream project and its dependencies. Preserve required license texts, notices, source availability and corresponding-source obligations for distributed builds. Review the complete dependency/license inventory before commercial distribution.

## Build

The GitHub Actions workflow builds:
- `gecko-cast-airplay-debug` — branded Gecko Cast AirPlay receiver APK (current device-test target).
- `gecko-cast-shell-debug` — legacy UI shell build, retained temporarily for comparison.

See [Development](docs/DEVELOPMENT.md) for compatibility and validation policy.
