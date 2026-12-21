# Gecko Cast — Engineering Roadmap

## Phase 0 — Project foundation
- [x] Create GitHub repository.
- [x] Record initial product scope and target hardware.
- [ ] Add Android project skeleton.
- [ ] Establish build instructions and CI.

## Phase 1 — Firmware and hardware discovery
- [ ] Obtain factory firmware archive.
- [ ] Inventory firmware partitions and system applications.
- [ ] Identify actual Wi-Fi module.
- [ ] Identify kernel and Wi-Fi driver versions.
- [ ] Check Wi-Fi Direct / P2P support.
- [ ] Inventory Android MediaCodec decoders.
- [ ] Record findings in HARDWARE.md.

Deliverable: hardware and firmware feasibility report.

## Phase 2 — Windows Miracast proof of concept
- [ ] Confirm Wi-Fi P2P interface availability.
- [ ] Confirm receiver-side Miracast implementation options.
- [ ] Test discovery from Windows 10/11 using Win + K.
- [ ] Establish a session and render video.
- [ ] Test audio and reconnect.
- [ ] Record performance and stability.

Deliverable: verified Windows Miracast Sink prototype, or documented blocker / system-integration requirement.

## Phase 3 — iOS AirPlay proof of concept
- [ ] Evaluate receiver implementations and licensing.
- [ ] Verify discovery on the panel network.
- [ ] Receive and render iPhone screen mirroring.
- [ ] Test audio, reconnect and sustained operation.

Deliverable: verified AirPlay receiver prototype, or documented blocker.

## Phase 4 — Android source-device proof of concept
- [ ] Select supported Android protocol(s).
- [ ] Test representative Android devices.
- [ ] Document vendor and OS compatibility.

Deliverable: explicit Android compatibility matrix.

## Phase 5 — Unified Gecko Cast application
- [ ] Integrate proven protocol adapters.
- [ ] Implement unified receiver UI and session lifecycle.
- [ ] Implement receiver naming and connection policy.
- [ ] Optimize media pipeline and resource use.
- [ ] Produce signed test APK.

Deliverable: integrated Gecko Cast beta.

## Phase 6 — Validation and release
- [ ] Test sustained sessions.
- [ ] Test reconnect and failure recovery.
- [ ] Test hotspot / infrastructure Wi-Fi scenarios.
- [ ] Verify security and third-party license obligations.
- [ ] Publish release notes and installation guide.
- [ ] Replace Quick Share only after acceptance tests pass.

Deliverable: Gecko Cast 1.0 release candidate.

## Release rule

A protocol must not be advertised as supported until it passes the acceptance criteria on the target Geckotouch hardware.
