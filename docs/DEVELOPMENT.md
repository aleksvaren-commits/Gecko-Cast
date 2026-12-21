# Development

## Requirements
- JDK 17
- Gradle 8.13
- Android SDK Platform 35
- Android Gradle Plugin 8.9.2

## Build a debug APK

```bash
gradle --no-daemon :app:assembleDebug
```

APK output: app/build/outputs/apk/debug/app-debug.apk

## Current application status

The Android module is an initial receiver UI shell. It does not yet implement AirPlay, Miracast, Google Cast, Wi-Fi Direct session negotiation, or media decoding.

The first build validates the Android project structure and CI pipeline. Protocol work follows hardware and firmware discovery documented in docs/HARDWARE.md and docs/ROADMAP.md.
