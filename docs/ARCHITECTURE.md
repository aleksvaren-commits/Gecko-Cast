# Gecko Cast — Initial Architecture

## 1. Architectural principle

Build one Android receiver application with a common UI and session lifecycle, while keeping each casting protocol isolated behind a receiver adapter.

Do not assume that AirPlay, Miracast and Google Cast can share the same transport implementation.

## 2. Logical components

```text
Gecko Cast Android App
├── Receiver UI
│   ├── Device name / discoverability state
│   ├── Connection status
│   └── End-session control
├── Session Manager
│   ├── Active receiver selection
│   └── Session lifecycle
├── Protocol Adapters
│   ├── Miracast Sink (Windows; feasibility gate)
│   ├── AirPlay Receiver (iOS; feasibility and licensing gate)
│   └── Android-compatible receiver path (to be determined)
├── Media Pipeline
│   ├── Stream input
│   ├── Demux / decode
│   ├── Audio output
│   └── Surface rendering
└── Platform Integration
    ├── Wi-Fi / Wi-Fi Direct / P2P
    ├── Android media codecs
    └── Network discovery
```

## 3. Protocol-specific constraints

### Miracast
- Windows Win + K requires a Miracast-compatible receiver.
- Miracast commonly uses Wi-Fi Direct (P2P); a normal infrastructure hotspot is not a substitute.
- Feasibility depends on the exact Wi-Fi chipset, firmware, kernel driver, Android framework integration and receiver implementation.
- A normal third-party APK may not have sufficient access on every Android build. A system integration or vendor support may be required.

### AirPlay
- AirPlay receiver discovery and streaming are separate from Miracast.
- Network discovery commonly depends on Bonjour / mDNS and suitable network reachability.
- Receiver implementation, protocol compatibility, protected-content handling and licensing must be assessed before selecting a dependency.
- Do not assume a generic open-source project is production-ready or commercially redistributable.

### Android
- Android devices do not all use one universal casting protocol.
- Miracast, Google Cast and vendor-specific systems are not interchangeable.
- Select the initial supported Android path after testing representative source devices and reviewing licensing / SDK requirements.

## 4. Media pipeline

Prefer Android platform MediaCodec and Surface rendering when the received stream format and implementation permit it. Confirm hardware decoder availability on the actual firmware rather than inferring it from the SoC model alone.

## 5. Network modes

The product should support the panel's available network arrangements, but the first proof of concept must test them separately:
- Panel and source on the same infrastructure Wi-Fi network.
- Panel hotspot with source connected to it.
- Miracast Wi-Fi Direct / P2P session.

Do not assume simultaneous hotspot and Wi-Fi Direct operation. Validate the Wi-Fi module and driver.

## 6. Build strategy

- Android application shell and receiver UI.
- Protocol adapters introduced independently.
- Keep third-party receiver components isolated and document their licenses.
- No proprietary firmware or binary blobs in the source repository.
- Add CI for compile and static checks after the Android project is established.

## 7. Architecture decision gates

1. Confirm actual Wi-Fi module and driver.
2. Confirm Wi-Fi Direct / P2P capabilities on Android 14.
3. Demonstrate Windows Miracast Sink discovery and stream reception.
4. Demonstrate AirPlay reception.
5. Determine the Android source protocol.
6. Select production dependencies only after compatibility, security and licensing review.
