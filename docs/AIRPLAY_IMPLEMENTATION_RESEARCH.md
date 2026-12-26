
# Gecko Cast — AirPlay implementation research

Date: 2026-12-24

## Objective

Select a legally redistributable AirPlay receiver implementation that can be built for the target Amlogic A311D2 / Android 14 panel, with a path to decode and render on Android hardware. This document records upstream repository claims and a preliminary technical assessment. No candidate has yet been built or tested on the Geckotouch panel.

## Candidate A — Android port based on UxPlay

Repository: https://github.com/jqssun/android-airplay-server

The upstream project describes itself as an Android AirPlay receiver based on the C implementation in UxPlay, with a JNI bridge. Its README lists Android 7+ compatibility and same-subnet iOS/iPadOS/macOS senders. It claims support for screen mirroring with H.264 and H.265, audio decoding for AAC-ELD, AAC-LC and ALAC, optional PIN authentication, MediaCodec video decoding and SurfaceView rendering. It explicitly states that DRM-protected content such as Apple TV app content is not supported.

The inspected Android project contains:

- CMake / NDK native build (arm64-v8a is included in the ABI list).
- UxPlay source as a Git submodule.
- JNI bridge and an Android DNS-SD/mDNS shim.
- libplist, OpenSSL, FFmpeg and Oboe dependencies.
- An Android foreground service for the receiver lifecycle.
- Android MediaCodec / SurfaceView integration, according to its project documentation.

Build configuration observed upstream at inspection time: NDK 27.0.12077973, CMake 3.22.1, JDK 17 toolchain, and a newer Android Gradle Plugin / compile SDK than the current Gecko Cast skeleton. It should not be dropped into the existing project without reconciling Gradle, NDK, CMake, native dependency and manifest requirements.

### License gate

The Android receiver repository declares GPL-3.0. Its UxPlay/FairPlay lineage also includes GPL-licensed components. If this code is incorporated into and distributed as part of Gecko Cast, GPLv3 source-distribution and licensing obligations need to be accepted and reviewed. Keeping it in a separate process or separate APK does not automatically settle whether a combined distribution is a derivative/combined work; that is a legal assessment, not an engineering assumption.

This is currently the strongest technical candidate for a rapid Android AirPlay proof of concept, but it is not approved for integration until the product licensing decision is made.

## Candidate B — Java AirPlay

Repository: https://github.com/serezhka/java-airplay

The project declares MIT licensing and provides an AirPlay audio / screen-mirroring server in Java. However, the inspected README describes a desktop/server application with GStreamer, FFmpeg or Chromium playback backends and a Java 21 toolchain. It is not presented as an Android receiver application. Porting it to Android would require significant work around its runtime, discovery, playback and native dependencies. Its MIT license is attractive, but the current repository is not a drop-in Android module.

## Candidate C — UxPlay desktop receiver

Repository: https://github.com/FDH2/UxPlay

UxPlay is an actively developed Unix-like AirPlay mirror/audio receiver and a key upstream for the Android port. It is useful as protocol reference and for comparing behavior, but the upstream project targets desktop/server environments and is GPLv3. It is not a direct Android app integration by itself.

## Preliminary decision

1. Use the Android UxPlay port as the primary technical proof-of-concept candidate, subject to the GPLv3 decision.
2. Do not copy any QuickSharePro proprietary SDK or binary into Gecko Cast.
3. Keep the receiver behind a protocol adapter so the Gecko Cast UI and session manager are not coupled to UxPlay internals.
4. First build an isolated arm64-v8a debug APK and verify install/start/discovery on the A311D2 panel. Then test iPhone discovery, screen mirroring, audio, reconnect and sustained operation.
5. Keep the current Gecko Cast application shell buildable while the receiver integration is evaluated.

## Open risks / validation checklist

- Confirm the exact installed Wi-Fi module and panel network topology; same-subnet AirPlay discovery is not the same as Miracast Wi-Fi Direct.
- Confirm Android 14 multicast / local-network permissions and mDNS behavior on this vendor firmware.
- Confirm the native libraries build and load on the panel's Android ABI and Bionic environment.
- Measure hardware decoder selection, resolution, frame rate, latency, thermal load and memory use on A311D2.
- Test screen mirroring separately from AirPlay video URL playback and audio-only streaming.
- Verify iOS versions and DRM limitations before advertising compatibility.
- Audit every transitive license, especially FairPlay-related code, FFmpeg build configuration and native dependencies, before redistributing binaries.

## Source inspection versus inference

The feature list and build settings above are claims from the candidate repositories as inspected on 2026-12-24. The A311D2 compatibility assessment is a hypothesis based on the Android/ARM64 build design, not a successful target-device test. No APK from these repositories has yet been installed on the Geckotouch panel.

## Native integration details verified in the Android candidate

A source-level inspection of the Android candidate's CMake, JNI bridge, service and discovery classes clarifies its runtime design:

1. AirPlayService is a foreground-capable LifecycleService. It creates a native server context through NativeBridge.nativeInit(), configures the audio/video capabilities and display dimensions, then starts the native HTTP/RTSP listener through NativeBridge.nativeStart().
2. The native bridge is not a thin wrapper around an external executable: it links UxPlay's RAOP/AirPlay C sources into one Android shared library and forwards media callbacks through JNI.
3. Video packets are passed to the Android callback and fed into a dedicated VideoRenderer; audio packets are sent into a native audio engine. The source includes MediaCodec integration for video and Oboe/FFmpeg audio paths.
4. The Android DNS-SD shim builds the AirPlay and RAOP TXT records, while Kotlin's NsdManager registers _airplay._tcp and _raop._tcp. NsdServiceManager acquires a Wi-Fi multicast lock. This design does not rely on QuickSharePro's /dev/socket/mdnsd vendor socket.
5. The service keeps receiver state, connection count, playback state and renderer state separate from the Compose UI. This is a useful reference for keeping Gecko Cast's protocol adapter independent of the UI.

This reduces one known integration risk: we do not need to reproduce the vendor mdnsd socket behavior to try the candidate on Android. It does not prove that the target firmware's NsdManager implementation will advertise correctly; that remains a panel test.

## Approved direction — GPL-3.0 candidate

Decision recorded on 2026-12-27: the project owner approved publishing Gecko Cast source code, so GPL-3.0 is acceptable as a project direction. The selected technical candidate is jqssun/android-airplay-server.

Pinned upstream revision for reproducible evaluation:
- Commit: `a46cca0a6a1274e9e33c0e750f0f1c1eb1d881ea`
- Date: 2026-10-19
- License: GPL-3.0-only as declared by the upstream project.

The upstream README describes an Android AirPlay receiver based on UxPlay, with JNI, MediaCodec video rendering to SurfaceView, AAC/ALAC audio paths, optional PIN and same-subnet discovery. DRM-protected content is explicitly outside its stated support. These are upstream feature claims; none is yet validated on the A311D2 panel.

### Integration sequence

1. Build the pinned upstream project independently for ARM64; keep Gecko Cast's existing shell build separate because the upstream project uses a newer AGP / compile SDK / native build configuration.
2. Install the candidate alongside Quick Share on an A311D2 Android 14 panel.
3. Test iPhone discovery on the same subnet, initial connection, home-screen mirroring, ordinary non-DRM video, audio, disconnect/reconnect and a 30-minute continuous session.
4. Capture logs and measure decoder selection, resolution, frame pacing, latency, CPU/RAM use and thermal behavior.
5. After the candidate passes, adapt its receiver service and renderer behind Gecko Cast's protocol-adapter boundary and replace the candidate app identity/UI.
6. Keep Miracast as a separate protocol adapter and feasibility track.

### Release and license checklist

Before distributing a Gecko Cast APK containing this implementation:
- Publish the corresponding source for the covered combined/modified work under GPLv3.
- Preserve upstream copyright and attribution notices and include the full GPL-3.0 license text.
- Audit UxPlay, FFmpeg build configuration, libplist, OpenSSL-related code and all other transitive dependencies separately; their obligations may differ.
- Record exact upstream commits and local patches in the repository.
- Review whether the intended product distribution triggers additional GPLv3 requirements, including installation information for consumer products. Obtain legal review before commercial deployment.

The GPL decision is an engineering direction, not a legal opinion. No proprietary QuickSharePro library or code is to be copied into Gecko Cast.

