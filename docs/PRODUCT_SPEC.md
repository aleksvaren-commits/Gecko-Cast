# Gecko Cast — Product Requirements

## 1. Product definition

Gecko Cast is a lightweight wireless screen receiver for Geckotouch interactive panels. It is intended to replace the current Quick Share receiver application, not to add a second parallel BYOD product.

The first release is focused only on receiving and displaying a remote screen stream, including audio where supported.

## 2. Target platform

- Panel SoC: Amlogic A311D2
- RAM: 8 GB
- Storage: 128 GB
- OS: Android 14
- Mainboard: C.A1516.61 (per supplied board specification)
- Exact Wi-Fi module and driver version: to be confirmed from the installed panel / firmware.

## 3. Source platforms and desired user experience

### Windows
- User presses Win + K.
- Gecko Cast receiver is discoverable as a wireless display.
- User selects the Geckotouch panel.
- The panel receives and displays video and, where supported, audio.
- Target protocol: Miracast Sink.

### iOS / iPadOS
- User opens Screen Mirroring.
- Geckotouch panel is discoverable as an AirPlay receiver.
- User selects the panel and mirrors the device.
- Target protocol: AirPlay receiver.

### Android
- User uses the device's native Cast / wireless display feature where compatible.
- Receiver support must be identified per protocol and tested across representative devices.
- Do not claim universal Android compatibility: Android vendors implement different casting systems.

## 4. MVP scope

### In scope
- Receiver discovery and connection for the protocols proven feasible.
- Video display on the panel.
- Audio playback when supported by the selected protocol and implementation.
- Clear connected / disconnected state.
- Ability to end a casting session.
- Basic receiver settings and device name.
- Stable single-source casting for the first release.
- Local operation without a cloud service.

### Out of scope for MVP
- File sharing.
- Whiteboard and collaboration tools.
- Remote control of the source device.
- Voting, polling and classroom features.
- Cloud management.
- Multi-source split-screen.
- Mandatory sender applications for Windows or iOS.

## 5. Initial performance targets (to validate)

These are engineering targets, not verified capabilities:
- 1920×1080 output.
- Up to 60 fps where source, protocol and hardware permit.
- One active source at a time.
- Responsive connection and disconnection.
- Stable operation in a sustained session.
- Low CPU usage through hardware decoding where supported.

## 6. Security and privacy
- Do not accept unsolicited sessions without an appropriate receiver policy.
- Provide a visible indication when a source is connected.
- Allow the user to end the session from the panel.
- Avoid retaining stream content.
- Do not expose debug services or unauthenticated control endpoints in production.

## 7. Acceptance criteria

A protocol is considered supported only after a test on the target Geckotouch panel demonstrates:
1. Receiver discovery from a real source device.
2. Successful connection.
3. Stable video display.
4. Audio operation where claimed.
5. Successful disconnect and reconnect.
6. No unacceptable thermal, memory or stability issue during a sustained test.

Record source model, OS version, Wi-Fi module, firmware build, resolution, frame rate, latency observations and test outcome for each test.
