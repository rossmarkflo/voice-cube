# Home Assistant examples

Examples from the author's setup, generalised (MIT). Adapt entity ids, areas and labels. The cubes are found by the
label `voice_cube` (put it on each cube device after adoption) and by their area.

| File | What | Goes to |
|---|---|---|
| `voice_room_temperature.yaml` | "How warm is it in here?" / "What's the humidity in the kitchen?" answered from room sensors, room = spoken area or the cube's area | Automation (YAML mode) |
| `voice_cube_fun_commands.yaml` | Fun commands: sounds and LED effects | Automation |
| `voice_cube_front_door_flash.yaml` | Flash the rings of selected cubes when someone is at the door | Automation |
| `voice_cube_effect_script.yaml` | Helper: LED effect on one or more cubes | Script |
| `voice_cube_sound_script.yaml` | Helper: play a sound on a cube as an announcement | `scripts.yaml` |

Sounds are not included (licences of third-party sounds). Put your own mp3 files into `/media/voice_cube_sounds/`.
