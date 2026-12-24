# Case (3D print)

`stl/` = the exact files the cubes in use were printed from. `*.scad` = OpenSCAD source (v4): export one part with
`openscad -D 'PART="shell"' -o shell.stl export_v4.scad`. Press fit of the glow pieces and inserts: `FIT` in
`cube_v4.scad` (default 0.25 mm per side). **Supports off for every part**: all parts are shaped to print without them.

## 1. Test first
`fittest.stl` + one `insert.stl`, printed in the same mode as the shell: checks the press fit before you print 70 inserts.

## 2. Dark parts (PLA or PETG), per cube
| File | Qty | On the bed | Notes |
|---|---|---|---|
| `shell.stl` | 1 | open bottom down | the four walls |
| `top.stl` | 1 | flat side down | press fit into the walls (ribs + pry slot at the back) |
| `sensor_bracket.stl` | 1 | upright, lips up | microphone ring + light-sensor pocket, clips under the top |
| `base.stl` | 1 | flat side down | |
| `foot.stl` | 4 | flat side down | glued (CA gel or epoxy) |
| `spkbox.stl` | 1 | open end up | speaker box walls |
| `spklid.stl` | 1 | flat side down | speaker box lid, glue airtight (epoxy, CA gel or silicone) |

## 3. Translucent parts (clear PETG), per cube
| File | Qty | Notes |
|---|---|---|
| `lantern.stl` | 1 | one piece, printed upside down |
| `switch_block.stl` | 1 | glued into the recess on the lantern top; 6x6 mm tact switch (5 mm tall) drops in |
| `button.stl` | 1 | cap down; goes into the top from below before the top is fitted |
| `glow_patterns/glow_<name>_x<N>.stl` | N each | 32 glow pieces from 14 files (S = side faces, sloped underside; T = top face); the name is printed inside one plug, map in `glow_patterns_overview.png` and the manual |
| `insert.stl` | 1 | fit test (= S1 without name); fallback: 70 single inserts instead of the glow pieces |
| `ir_c.stl` / `ir_l.stl` / `ir_r.stl` | 2 / 1 / 1 | IR windows: centre LED + receiver, left LED, right LED |

`stl/square/`: the same translucent parts with plain square caps instead of the 45-degree underside. Pick one set per cube.

Full instructions with pictures: https://www.it-admins.com/lab-projects/voice-cube/manual/printing/
