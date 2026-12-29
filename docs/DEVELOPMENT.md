# Development

## Requirements

- JDK 17
- Android SDK Platform 35 for the legacy Gecko Cast shell
- Android SDK Platform 36, NDK 27.0.12077973 and CMake 3.22.1 for the pinned AirPlay receiver CI build
- The upstream AirPlay receiver uses its own Gradle wrapper and Android build plugin configuration.

## Current build outputs

GitHub Actions produces two separate APKs while the integration is being stabilized:

- `gecko-cast-airplay-debug`: current device-test target. The upstream AirPlay receiver is rebranded with application ID `com.geckotouch.cast` and launcher label `Gecko Cast`.
- `gecko-cast-shell-debug`: the original lightweight shell, retained temporarily as a separate build and not the current device-test target.

The AirPlay APK contains the working receiver implementation. Do not install the shell APK over it: both are development outputs and package/signing identities may differ.

## Android version compatibility policy

The product target is Android 14–17 (API 34–37). Compatibility is treated as a runtime requirement, not inferred from a successful compile.

| Android version | API level | Validation status |
|---|---:|---|
| Android 14 | 34 | AirPlay receiver manually tested on a Geckotouch A311D2 panel; initial iPhone mirroring succeeded. Full stability acceptance remains open. |
| Android 15 | 35 | Planned compatibility test |
| Android 16 | 36 | Planned compatibility test |
| Android 17 | 37 | Planned compatibility test; API 37 local-network permission behavior must be validated |

The current AirPlay candidate CI job temporarily compiles the pinned upstream candidate against SDK/target 36 because the hosted runner is not provisioned with API 37. Its CI-only source adaptation preserves the API 37 permission name as a string and the API 37 version constant as a numeric value. This is a build workaround only; it does not prove Android 17 runtime compatibility and must not be mistaken for the final Android 17 target configuration.

Before release, validate on each supported Android version:
- installation, launch, foreground-service startup and process recovery;
- local-network permission and multicast/mDNS discovery;
- AirPlay discovery from iPhone/iPad on the same network;
- connection, video rendering, audio playback and disconnect/reconnect;
- behavior after screen sleep/wake and Wi-Fi changes.

For Android 17, build and test with the official API 37 SDK and implement the platform's local-network permission flow as required by that release. Do not silently suppress permission failures.

## Integration approach

The working AirPlay implementation remains isolated from the original shell while it is being productized. CI applies branding changes to the pinned upstream source at build time:
- application ID becomes `com.geckotouch.cast`;
- launcher and service notification labels become Gecko Cast;
- protocol implementation and native dependencies are not rewritten as part of the branding change.

This is an intermediate integration step, not yet a unified source tree. The next engineering work is to move the tested AirPlay receiver into the maintained Gecko Cast source tree without changing its native pipeline, then add a Geckotouch waiting screen and settings.

## Current protocol status

- AirPlay: manually demonstrated on the target panel with an iPhone. Full release acceptance tests remain.
- Miracast / Windows Win + K: not implemented and not yet proven on the panel.
- Android sender compatibility: not claimed; protocol-specific evaluation remains.
