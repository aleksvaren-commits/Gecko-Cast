# QuickSharePro APK — forensic inventory

Date: 2026-12-24

This document records observations made from the user-supplied `QuickSharePro.apk` extracted from a working Geckotouch panel. It is an inventory of a compiled package, not its source code. Findings below are based on the APK ZIP contents, binary Android manifest, DEX string tables, ELF exports and embedded strings. They do not prove that every code path is active on every firmware.

## 1. File identity

- File: `QuickSharePro.apk`
- Size: 213,490,082 bytes
- SHA-256: `c0b27c89e131547498351e80b6be9b0cb231c22d7c9d083b14c6494e383e4b07`
- ZIP entries: 3,229
- DEX files: `classes.dex` (10,301,044 bytes), `classes2.dex` (7,023,344 bytes)
- Native ABIs: `arm64-v8a` and `armeabi-v7a`

## 2. Android package and signing

Binary manifest observations:

- Package: `com.bozee.usbdisplay`
- Version: `6.2.42` (versionCode 62052)
- minSdkVersion: 26
- targetSdkVersion: 33
- compileSdkVersion: 34 (Android 14)
- Application class: `com.bozee.usbdisplay.USBDisplayApplication`
- Shared user ID: `android.uid.system`

The APK's embedded signing certificate is self-issued with subject `EMAILADDRESS=iip@cvte.com, CN=IIP, OU=IIP, O=IIP, L=Guangzhou, ST=GuangDong, C=CN`. Its SHA-256 certificate fingerprint is:

`51:2B:B0:2A:DF:C0:50:CA:DE:EC:9C:66:2A:37:7B:45:13:23:E5:4F:50:D6:DD:A1:ED:E8:58:32:19:49:87:94`

This supports the conclusion that the package is built for a vendor-integrated environment. The manifest's `android.uid.system` declaration does not mean an ordinary sideloaded install can acquire system privileges: package-manager signature and platform allowlisting rules still apply.

## 3. Manifest components relevant to casting

Declared activities include:

- `com.bozee.andisplay.activities.airplay.AirPlayActivity` — not exported.
- `com.bozee.andisplay.activities.soft.MiracastActivity` — not exported.
- `com.bozee.andisplay.activities.soft.SinkActivity` — not exported.

The application also declares `USBDisplayService`, `MirrorBackService`, and vendor / Huawei services. This package is a larger display-sharing suite, not a narrowly scoped AirPlay-only receiver.

Permissions include (not exhaustive):

- `INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE`, `CHANGE_WIFI_STATE`, `CHANGE_WIFI_MULTICAST_STATE`
- `CONFIGURE_WIFI_DISPLAY`, `LOCAL_MAC_ADDRESS`
- `INJECT_EVENTS`, `WRITE_SETTINGS`, `SYSTEM_ALERT_WINDOW`, `SYSTEM_OVERLAY_WINDOW`
- `BLUETOOTH_PRIVILEGED`, `INTERACT_ACROSS_USERS`, `MANAGE_USERS`
- `INSTALL_PACKAGES`, `DELETE_PACKAGES`, `MOUNT_UNMOUNT_FILESYSTEMS`
- location, microphone, camera, foreground-service and storage permissions

These are application-wide permissions and should not all be assumed to be required by AirPlay itself.

## 4. AirPlay implementation evidence

ARM64 libraries:

- `libBzAirplay-lib.so` — 47,560 bytes
- `libairplay_sdk.so` — 3,912,880 bytes

The JNI bridge exports methods on `com.bozee.andisplay.jni.BzAirplayWrapper`, including:

- `nativeStartAirplayServer` / `nativeStopAirplayServer`
- `nativeOpenAirplayDiscoverable` / `nativeCloseAirplayDiscoverable`
- `nativeStartAirplayP2PServer` / `nativeStopAirplayP2PServer`
- `nativeUpdateServerName`
- `nativeUpdateAuthPassword`
- `nativeStartAuth` / `nativeStopAuth` / `nativeOpenAuthorize`
- `nativeKickOutAirplayDevice`
- `nativeUpdateP2pState` / `nativeUpdateAirplayDirectMode` / `nativeSetAirplayDirectParameter`
- `nativeGetAudioClientBuffer`
- `nativeSetAudioClientPlayerWaiting` / `nativeSetAudioClientPlayerPlaying`
- `nativeCreateUuid`

The SDK library exports a corresponding C API, including `BZAirplayReceiverStartServer`, `BZAirplayReceiverStopServer`, `BZAirplayReceiverSetDiscoverableState`, `BZAirplayReceiverUpdateServerName`, `BZAirplayReceiverUpdateDevicePassword`, `BZAirplayReceiverUpdateServerPinCode`, `BZAirplayReceiverSetAuthState`, `BZAirplayReceiverStartP2PServer`, `BZAirplayReceiverStopP2PServer`, and client kick-out / audio-buffer functions.

Embedded strings in the AirPlay SDK include:

- Bonjour service types `_airplay._tcp` and `_raop._tcp`
- mDNSResponder / DNS-SD symbols and `/dev/socket/mdnsd`
- AirPlay HTTP / plist endpoints such as `/server-info`, `/pair-setup`, `/pair-verify`, `/pair-pin-start`, `/pair-setup-pin`
- P2P-related endpoints and pairing strings
- Audio / video stream and codec metadata

The APK therefore contains a distinct native AirPlay receiver stack with server lifecycle, discovery, pairing/authentication, client and audio callbacks. The strings do not establish which exact AirPlay protocol revisions, codecs, encryption modes or protected-content paths are supported.

DEX strings also show an application broadcast action `com.bozee.usbdisplay.action.AIRPLAY_ENABLED` and logging that this action starts or stops the native server. This suggests the app layer controls receiver lifecycle through its own state / broadcast flow.

## 5. Video and audio path evidence

Relevant ARM64 libraries include:

- `libopenGlDisplay.so` — exports OpenGL ES / EGL display routines and YUV420P / NV12 rendering routines.
- `libmiracast-lib.so` and `librtsp.so` — separate Miracast / RTSP components.
- `libffmpeg.so`, `libfdk-aac.so`, `libijkplayer.so`, `libAudioDecoderWrapper.so`, `libDecoderWrapper.so` and related JNI libraries.

The Miracast library exports native callbacks for video / audio buffers, RTSP start / stop, media-surface configuration, MediaCodec surface configuration, and audio decode. RTSP strings include Wi-Fi Display parameters such as `wfd_video_formats`, `wfd_audio_codecs`, RTP, TCP / UDP receiver and UIBC (input-back-channel) handling.

This supports a separation between AirPlay and Miracast stacks. It does not prove that AirPlay video uses the same OpenGL renderer or the same decoder path as Miracast; that must be traced further.

## 6. Consequences for Gecko Cast

1. Do not copy or redistribute the proprietary `libairplay_sdk.so` or `libBzAirplay-lib.so` without explicit rights / licensing.
2. Do not assume the QuickSharePro APK can be installed as a normal third-party app: its system shared UID and privileged permissions are material integration constraints.
3. Treat AirPlay as its own receiver adapter. Its app-facing lifecycle appears to include server start/stop, discoverability, receiver name, password / PIN authorization, P2P mode and client disconnect.
4. Treat Miracast as a separate adapter using Wi-Fi Display / RTSP / RTP and Wi-Fi P2P.
5. The presence of `/dev/socket/mdnsd` makes the panel's mDNS service a concrete item to inspect. Do not assume a stock Android app can use the same socket.
6. For Gecko Cast, prefer a licensed, independently implementable receiver stack and Android MediaCodec / Surface output where compatible. Confirm all behavior on the target panel.

## 7. Remaining analysis

- Recover the exact Java/Kotlin method signatures and callback interfaces around `BzAirplayWrapper`.
- Trace how `AirPlayActivity` starts the SDK, obtains display surfaces and handles client / PIN events.
- Inspect the panel's actual mDNS service, Wi-Fi module and network modes.
- Verify AirPlay screen mirroring from an iPhone on the target firmware.
- Review licensing before selecting any third-party implementation.

## Scope and limitations

This is static APK inspection. No runtime tracing, network capture, decompilation into a full source tree, or test of the SDK on another device was performed. Names and strings are evidence of compiled components and intended interfaces, not proof that each feature is enabled in the tested panel configuration.

## 8. Additional DEX method and lifecycle trace (2026-12-24)

A targeted DEX class-data and bytecode inspection was performed for AirPlayActivity and BzAirplayWrapper. This is a method-level static trace, not a full source decompilation.

### JNI bridge loading and native API signatures

BzAirplayWrapper loads two libraries in its class initializer, in this order:

- System.loadLibrary("airplay_sdk")
- System.loadLibrary("BzAirplay-lib")

Native method declarations recovered from DEX:

- nativeStartAirplayServer(String, String, boolean, boolean, boolean, String, boolean, boolean, boolean, int, boolean, boolean, String): void
- nativeStopAirplayServer(): void
- nativeOpenAirplayDiscoverable() / nativeCloseAirplayDiscoverable()
- nativeStartAirplayP2PServer(String, String, String, boolean, byte[], int, boolean): boolean
- nativeStopAirplayP2PServer(): boolean
- nativeUpdateServerName(String), nativeUpdateAuthPassword(String)
- nativeStartAuth(String), nativeStopAuth(), nativeOpenAuthorize(boolean)
- nativeUpdateP2pState(byte[], int, boolean), nativeSetAirplayDirectParameter(byte[], int)

The large argument list of nativeStartAirplayServer has not been semantically decoded; assigning names or meanings to those booleans and strings would be speculation.

### Callback contract visible in DEX

The wrapper declares Java callbacks for:

- Video mirror start / frame / stop: onVideoMirrorStart(String), onVideoMirrorFrame(String, byte[], int, long), onVideoMirrorStop(String).
- Audio mirror start / frame / stop and audio processing: onAudioMirrorStart(String), onAudioMirrorFrame(String, byte[], int, long), onAudioMirrorStop(String), onAudioProcess(String, byte[], int, long, int).
- Client connection and authentication: onAirplayPushConnect(String), onAirplayPushDisconnect(String), onAirplayClientAuthRequestConnecting(String), onAirplayClientAuthRequestStart(String), onAirplayClientAuthRequestTimeout(String).
- PIN pairing: onPairPinning(String, String), onPairPinSuccess(String, String), onPairPinFail(String, String).
- Receiver capability negotiation: onAirplayRequestReceiverAbility(String) returns an AirplayAbilityInfo object with integer resolution, orientation and video-FPS fields; onAirplayRequestPushAbility(String) returns an integer.

The video-frame callback delegates to an internal Java handler after a client check. Start and stop callbacks notify internal handlers. The exact internal handler implementations are obfuscated and have not yet been mapped end-to-end.

### Activity lifecycle

AirPlayActivity is a per-session UI component, not the native server bootstrap:

- onCreate reads an intent bundle named data_bundle, then the ipAddr string, resolves a sender-device object and attaches the session's video view.
- onStart registers the activity with EventBus.
- onStop unregisters it, performs session/device cleanup and finishes the activity.
- Device-state and AirPlay-mode events replace or configure the active video view. A separate URL event is passed to VideoPlayerView.setUrl.

This confirms that the visible activity is downstream of receiver/server callbacks. The native server lifecycle must be traced in the service/application layer rather than inferred from AirPlayActivity.

### Important correction to the implementation model

QuickSharePro's AirPlay path is not just a generic MediaCodec Surface receiver. DEX evidence shows distinct mirror-frame callbacks and a separate URL/video-player path. The exact decoder/rendering chain for mirror frames remains unresolved. Do not assume that libopenGlDisplay.so or the Miracast decoder path is used by AirPlay.
