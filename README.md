# Voice Cube

A complete room node for Home Assistant in a 3D-printed cube: local voice control, an LED ring, temperature, humidity
and light sensors, optional presence radar, IR and 433 MHz to control the TV, fans or the Christmas tree, and a
Bluetooth proxy. One design for every room, one firmware package for all of them.

> Project page and build manual: https://www.it-admins.com/lab-projects/voice-cube/ · manual: https://www.it-admins.com/lab-projects/voice-cube/manual/

## Features
- ESP32-S3 (N16R8) voice satellite with ESPHome: wake word on the device, Home Assistant Assist pipeline
- 12-LED ring behind a translucent inner box, auto-dims when the room is dark
- SHT40 temperature/humidity (self-heating corrected), BH1750 light, optional LD2410C radar presence
- IR transmitter + receiver and a CC1101 433 MHz radio: one hub per room for remote-controlled devices
- Hardware mute switch with a red LED; protected USB-C power input
- Custom carrier PCB in two variants: A with INMP441 (built, in use) or B with ReSpeaker Lite / XMOS (not yet tested)

## Repository
| Folder | What | Licence |
|---|---|---|
| `firmware/` | ESPHome: shared package + one small file per room | MIT |
| `hardware/case/` | STL files ready to print + OpenSCAD source | CERN-OHL-S 2.0 |
| `hardware/pcb/` | Carrier PCB, KiCad + Gerbers | CERN-OHL-S 2.0 |
| `homeassistant/` | Example automations | MIT |
| `docs/` | Manual (web + PDF) | CC BY-SA 4.0 |

## Quick start
1. Print the case (`hardware/case/stl/`, see its README), order the PCB (`hardware/pcb/gerbers/`, variant A).
2. Copy `firmware/secrets.example.yaml` to `secrets.yaml`, copy `voice-cube-kitchen.yaml` per room, set name, room
   and offsets.
3. Install with the ESPHome builder in Home Assistant, adopt the device, put it in the right area.

## Licence
Open source hardware: CERN-OHL-S 2.0 (hardware), MIT (firmware), CC BY-SA 4.0 (docs), see [LICENSE.md](LICENSE.md).
The Woiperdinger name and logo are not licensed, see [TRADEMARK.md](TRADEMARK.md).
