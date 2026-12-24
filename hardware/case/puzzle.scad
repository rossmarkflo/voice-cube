// Glow inserts as puzzle pieces (2026-12-12, per pattern since 12-14): neighbouring inserts of one face joined by thin
// bridges that sit in the wall slot. The 32 pieces come in 14 shapes ("patterns"): one STL per pattern, print it COUNT times.
// Side patterns (S1..S9) have the 45-degree underside of the dark voxels; top patterns (T1..T5) stay square.
// -D GLOW_SLOPE=false gives the all-square variant (12-19, owner prefers 90-degree edges; both sets kept).
// Each piece carries its pattern name raised inside the recess of one plug: readable from inside the cube.
// Export one pattern:  -D PAT=\"S6\"   (visible face down).   Old per-face plate: -D FACE=1 (PAT="").
include <cube_v4.scad>
include <puzzle_data.scad>
FACE = 0; PAT = "";
function in(cells, i, j) = len([for (c=cells) if (c[0]==i && c[1]==j) 1]) > 0;
module bridge_x() { translate([cell/2 - 1.05, -3, 0]) cube([2.1, 6, 1.2]); translate([cell/2 - 0.7, -3, -W + 0.4]) cube([1.4, 6, W - 0.4 + 0.01]); }
// vertical bridge; on side faces the upper block's underside slopes away, so the outer part reaches 1.3 mm further up into it
module bridge_y(slope) {
  translate([-3, cell/2 - 1.05, 0]) cube([6, 2.1 + (slope && GLOW_SLOPE ? 1.3 : 0), 1.2]);
  translate([-3, cell/2 - 0.7, -W + 0.4]) cube([6, 1.4, W - 0.4 + 0.01]);
}
module piece(side, cells, label, f=-1) {
  for (c=cells) translate([cx(c[0]), f < 0 ? cx(c[1]) : cy(c[1],f), 0]) {
    glow_insert(slope=side);
    if (in(cells, c[0]+1, c[1])) bridge_x();
    if (in(cells, c[0], c[1]+1)) bridge_y(side);
  }
  c0 = cells[0];
  translate([cx(c0[0]), f < 0 ? cx(c0[1]) : cy(c0[1],f), -W + 0.6]) mirror([0,0,1]) mirror([1,0,0])
    linear_extrude(0.55) text(label, size=3.6, halign="center", valign="center");
}
// print orientation: visible face down, pattern moved to the origin
if (PAT != "") for (p=PATTERNS) if (p[0] == PAT)
  translate([0, 0, CAP]) rotate([180, 0, 0]) translate([-cx(0), -cx(0), 0]) piece(p[1], p[2], p[0]);
if (PAT == "") translate([0, 0, CAP]) rotate([180, 0, 0]) for (p=PIECES) if (p[0] == FACE) piece(FACE != 0, p[1], p[2], FACE);
// all 14 patterns on one plate for the handbook picture (not a print file)
PITCH = 72;
if (PAT == "ALL") for (k=[0:len(PATTERNS)-1]) translate([(k%5)*PITCH, -floor(k/5)*PITCH*0.78, 0])
  translate([0, 0, CAP]) rotate([180, 0, 0]) translate([-cx(0), -cx(0), 0]) piece(PATTERNS[k][1], PATTERNS[k][2], PATTERNS[k][0]);
