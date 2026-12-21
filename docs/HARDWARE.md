# Gecko Cast — Hardware Notes

## Confirmed project target

| Item | Value | Status |
|---|---|---|
| SoC | Amlogic A311D2 | User-confirmed |
| RAM | 8 GB | User-confirmed |
| Storage | 128 GB | User-confirmed |
| Android | 14 | User-confirmed |
| Mainboard | C.A1516.61, specification revision B24535 | From supplied board specification |
| Wi-Fi module | Not yet identified | Open |
| Wi-Fi driver / firmware | Not yet identified | Open |
| Kernel version | Not yet identified | Open |
| Android build fingerprint | Not yet identified | Open |

## Why the Wi-Fi module matters

The SoC model and RAM capacity do not establish Miracast Sink compatibility. The actual wireless module, kernel driver, firmware and Android integration determine whether Wi-Fi Direct / P2P is available and stable.

The board specification lists optional wireless module configurations. It does not, by itself, prove which option is populated on the user's particular board.

## Required diagnostics

Collect from the running panel:
- Exact Wi-Fi chip / module marking or vendor product ID.
- Wi-Fi driver name and version.
- Kernel version.
- Android build fingerprint.
- Wi-Fi Direct / P2P support and available interfaces.
- Supported hardware video decoder MIME types.
- Whether the panel can maintain hotspot and P2P concurrently.

## Safe handling

- Do not flash modified firmware during discovery.
- Keep an untouched copy of the factory firmware.
- Do not connect to UART until logic voltage and serial parameters are confirmed by the board vendor.
- Do not commit firmware images, private keys, passwords or proprietary vendor binaries to this repository.
