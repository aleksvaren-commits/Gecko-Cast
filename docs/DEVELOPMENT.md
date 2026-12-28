# Development

## Requirements
- JDK 17
- Gradle 8.13 for the Gecko Cast shell
- Android SDK Platform 35 for the Gecko Cast shell
- Android Gradle Plugin 8.9.2 for the Gecko Cast shell

## Build a debug APK

```bash
gradle --no-daemon :app:assembleDebug
```

APK output: app/build/outputs/apk/debug/app-debug.apk

## Android version compatibility policy

The product target is Android 14–17 (API 34–37). Compatibility is treated as a runtime requirement, not inferred from a successful compile.

| Android version | API level | Validation status |
|---|---:|---|
| Android 14 | 34 | Primary hardware baseline; must be tested on the Geckotouch A311D2 panel |
| Android 15 | 35 | Planned compatibility test |
| Android 16 | 36 | Planned compatibility test |
| Android 17 | 37 | Planned compatibility test; API 37 local-network permission behavior must be validated |

The current AirPlay candidate CI job temporarily compiles the pinned upstream candidate against SDK/target 36 because the hosted runner is not currently provisioned with API 37. Its CI-only source adaptation preserves the API 37 permission name as a string and the API 37 version constant as a numeric value. This is a build workaround only; it does not prove Android 17 runtime compatibility and must not be mistaken for the final Android 17 target configuration.

Before release, validate on each supported Android version:
- installation, launch, foreground-service startup and process recovery;
- local-network permission and multicast/mDNS discovery;
- AirPlay discovery from iPhone/iPad on the same network;
- connection, video rendering, audio playback and disconnect/reconnect;
- behavior after screen sleep/wake and Wi-Fi changes.

For Android 17, build and test with the official API 37 SDK and implement the platform's local-network permission flow as required by that release. Do not silently suppress permission failures.

## Current application status

The Gecko Cast Android module is an initial receiver UI shell. It does not yet implement AirPlay, Miracast, Google Cast, Wi-Fi Direct session negotiation, or media decoding.

The AirPlay candidate is built separately from the Gecko Cast shell from a pinned GPL-3.0 upstream project. A successful candidate build is only a packaging milestone; it does not establish protocol operation or compatibility with Geckotouch firmware.

The first build validates the Android project structure and CI pipeline. Protocol work follows hardware and firmware discovery documented in docs/HARDWARE.md and docs/ROADMAP.md.
