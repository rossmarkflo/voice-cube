// Voice Cube v4 (2026-12-04) - v3 + Dayton CE54N-4 2" driver in a sealed box (separate print), shorter lantern on top.
// Voice Cube case v4 (OpenSCAD). Parts were measured on real modules; check yours, especially the mute switch and sensor positions.
$fn = 40;
S     = 120;   // cube edge
BASE  = 5;     // base plate thickness
FEET  = 8;     // 8 mm speaker gap under the plate (speaker fires down), feet set in -> still reads as floating
W     = 2.4;   // shell wall
H     = S - BASE;  // shell height
N     = 7;     // voxels per face edge
RIM   = 3;
GAP   = 1.8;   // slot width between voxels (sound + light)
BR    = 3.2;   // bridge length at slot crossings
SEED  = 11;
VIEW  = 0;     // 0 assembled, 1 exploded, 2 base only
LIFT  = 95;    // exploded lift

cell = (S - 2*RIM) / N;

function rnd(seed, i, j) = rands(0, 1, 1, seed*997 + i*31 + j)[0];
// cell type: 0 plain voxel, 1 tall voxel, 2 glow voxel, 3 open port
function ctype(seed, i, j) = let(r = rnd(seed, i, j))
  r < 0.30 ? 2 : (r < 0.55 ? 1 : 0);   // ~30% glow inserts; sound/light also go through the slots
function vh(seed, i, j) = ctype(seed,i,j) == 1 ? 4.5 : 2.2 + 1.5*rnd(seed+50, i, j);

// special cells per face: radar window (front), button + mic (top)
function special(f, i, j) =
  (f == 1 && i >= 2 && i <= 4 && j >= 2 && j <= 3) ? 1 :   // radar window
  (f == 0 && i == 3 && j == 3) ? 2 :                        // button voxel
  (f == 0 && i == 5 && j == 5) ? 3 :                        // mic port
  (f == 0 && i == 6 && j == 4) ? 6 :                        // light sensor window (GY-302); no glow inserts next to it
  (f == 1 && j == 0 && (i == 1 || i == 3 || i == 5)) ? 4 :     // IR LED windows (inserts with aimed channels)
  (f == 1 && j == 0 && (i == 0 || i == 6)) ? 5 :               // flat cells beside the outer IR LEDs: clear beam path
  (f == 1 && i == 3 && j == 1) ? 4 : 0;                       // IR receiver window (straight channel insert = ir_c)

function cx(i) = -(S-2*RIM)/2 + cell*(i+0.5);
function cyf(j, f) = f == 0 ? cx(j) : -H/2 + RIM + cell*(j+0.5) - (S-H)/2*0;  // side faces use H

// face frame: local XY = face, +Z = outward. Side faces are S wide x H tall.
module on_face(f) {
  if (f == 0) translate([0,0,H]) children();
  if (f == 1) translate([0,-S/2,H/2]) rotate([90,0,0]) children();
  if (f == 2) translate([S/2,0,H/2]) rotate([90,0,90]) children();
  if (f == 3) translate([0,S/2,H/2]) rotate([90,0,180]) children();
  if (f == 4) translate([-S/2,0,H/2]) rotate([90,0,-90]) children();
}
function fh(f) = f == 0 ? S : H;
function cy(j, f) = -(N*cell)/2 + cell*(j+0.5);   // square cells on every face -> one insert size
function cellh(f) = cell;

module voxels(f, glow=false) {
  ch = cellh(f);
  for (i=[0:N-1], j=[0:N-1]) {
    t = ctype(SEED+f, i, j); sp = special(f, i, j);
    if (sp == 0 && !glow && (t == 0 || t == 1))
      translate([cx(i), cy(j,f), 0]) translate([-(cell-GAP)/2, -(ch-GAP)/2, 0]) let(h = vh(SEED+f, i, j))
        if (f == 0) cube([cell-GAP, ch-GAP, h]);
        else hull() {   // side faces: 45-degree underside (local -Y = down) -> prints without supports (12-11)
          cube([cell-GAP, ch-GAP, 0.01]);
          translate([0, h, h-0.01]) cube([cell-GAP, ch-GAP-h, 0.01]);
        }
    if (glow && t == 2 && sp == 0) translate([cx(i), cy(j,f), 0]) glow_insert(slope=(f != 0));
    if (glow && sp == 4) translate([cx(i), cy(j,f), 0]) ir_insert(IR_ANG*(i-3)/2);
    if (glow && sp == 2) translate([cx(i), cy(j,f), 0]) button_cap();
  }
  if (f == 1 && !glow)  // radar window plate: flat, solid, 1.2 mm thin over the sensor
    translate([cx(3), (cy(2,f)+cy(3,f))/2, 0.8]) cube([3*cell-GAP, 2*ch-GAP, 1.6], center=true);
}

module face_cuts(f) {
  ch = cellh(f);
  for (i=[0:N-1], j=[0:N-1]) {
    t = ctype(SEED+f, i, j); sp = special(f, i, j);
    translate([cx(i), cy(j,f), 0]) {
      if (sp == 0 && t == 2 || sp == 4) cube([HOLE, HOLE, 20], center=true);      // glow insert socket (also IR windows)
      if (sp == 2) cube([HOLE+0.6, HOLE+0.6, 20], center=true);                   // button: sliding fit
      if (sp == 3) cylinder(d=2.5, h=20, center=true);                              // mic port
      if (sp == 6) cylinder(d=LUX_HOLE, h=20, center=true);                         // light sensor window
      // slots along right and top edges of this cell (bridges at crossings)
      if (i < N-1 && !(special(f,i,j)==1 && special(f,i+1,j)==1))
        translate([cell/2, 0, 0]) cube([GAP, ch-BR, 20], center=true);
      if (j < N-1 && !(special(f,i,j)==1 && special(f,i,j+1)==1))
        translate([0, ch/2, 0]) cube([cell-BR, GAP, 20], center=true);
    }
  }
}


// GY-302 light sensor board 13.9 x 18.5 mm (+0.4 mm clearance per side); BH1750 chip assumed near the board centre
LUX_W = 14.7; LUX_L = 19.3; LUX_HOLE = 4;

// ---------- glow insert (print in translucent PETG, press in from outside) ----------
CAP   = 3.5;              // how far the glow block stands out
LEDGE = 1.2;              // cap overlaps the wall by this much on each side = hard stop
HOLE  = cell - GAP - 2*LEDGE;   // square socket in the wall
FIT   = 0.25;             // stem clearance per side
RIB   = 0.35;             // crush ribs stand out this far -> ~0.1 mm interference = glueless hold (tune after fit test)
// slope=true (side faces, 12-14): 45-degree underside like the dark voxels (local -Y = down) -> one shape language
// GLOW_SLOPE=false (12-19, owner): square variant, plain 90-degree caps everywhere; both sets are exported (stl/v4/square/)
GLOW_SLOPE = true;
module glow_cap(slope=false) {
  s = cell-GAP-0.2;
  if (!(slope && GLOW_SLOPE)) translate([-s/2, -s/2, 0]) cube([s, s, CAP]);
  else hull() { translate([-s/2, -s/2, 0]) cube([s, s, 0.01]); translate([-s/2, -s/2+CAP, CAP-0.01]) cube([s, s-CAP, 0.01]); }
}
module glow_insert(slope=false) {
  glow_cap(slope);                                                                               // visible cap
  difference() {                                                                                 // stem in the wall
    translate([-(HOLE-2*FIT)/2, -(HOLE-2*FIT)/2, -W]) cube([HOLE-2*FIT, HOLE-2*FIT, W]);
    translate([0,0,-W-0.1]) cube([HOLE-2*FIT-2.4, HOLE-2*FIT-2.4, 1.2], center=true);         // thin centre = brighter glow
  }
  for (a=[0:90:270], o=[-HOLE/4, HOLE/4]) rotate([0,0,a])                                        // 2 crush ribs per side
    translate([(HOLE-2*FIT)/2 - 0.01, o - 0.5, -W]) cube([RIB, 1, W - 0.3]);
}
// IR window insert: glow insert with a clear 3.3 mm channel along the LED's aim -> full IR power out
IR_ANG = 55;   // outer LEDs aim +-55 deg, centre LED straight
function IR_OFF(a) = a == 0 ? 0 : -sign(a)*4;   // start off-centre so the angled channel exits through the block's face
module ir_insert(a=0) {
  difference() {
    glow_insert(slope=true);
    translate([IR_OFF(a),0,-W-0.5]) rotate([0,a,0]) cylinder(d=3.3, h=30);
  }
}
// top button: same cap, longer free-sliding stem that presses the tact switch
// 12-19 fix (owner): the old one-piece button had a cap AND a lip both wider than the hole -> could not be fitted at all.
// Now: hollow stem with 2 snap tongues (push in from ABOVE until it clicks; catches go under the plate) + a centre
// pin that still presses the switch. Hole = HOLE+0.6 (sliding), stem = HOLE-0.2.
BT_WALL = 1.2; BT_CATCH = 0.6; BT_SLOT = 0.8;   // catch reaches 0.45 under the plate edge (tune after test)
module button_cap() {
  st = HOLE-0.2; hs = st/2;
  translate([-(cell-GAP-0.2)/2, -(cell-GAP-0.2)/2, 0]) cube([cell-GAP-0.2, cell-GAP-0.2, CAP]);   // visible cap
  difference() {   // hollow square stem
    translate([-hs, -hs, -W-2]) cube([st, st, W+2]);
    translate([-hs+BT_WALL, -hs+BT_WALL, -W-3]) cube([st-2*BT_WALL, st-2*BT_WALL, W+3]);
    // two U-slots on +/-x walls -> free tongues 6 mm wide, from the bottom up to just under the plate top
    for (sx=[-1,1]) for (sy=[-1,1]) translate([sx*hs - BT_WALL, sy*3 - BT_SLOT/2, -W-2.1]) cube([2*BT_WALL, BT_SLOT, W+1.5]);
  }
  // catches at the bottom of the two tongues: ramp below (slides in from above), flat top catches under the plate
  for (sx=[-1,1]) translate([sx*hs, 0, -W-2]) mirror([sx<0?1:0,0,0]) hull() {
    translate([0, -3+BT_SLOT/2, 1.9]) cube([BT_CATCH+0.2, 6-BT_SLOT, 0.01]);
    translate([0, -3+BT_SLOT/2, 0]) cube([0.01, 6-BT_SLOT, 0.01]);
  }
  translate([0, 0, -W-2]) cylinder(d=4, h=W+2, $fn=24);   // centre pin -> switch plunger
}
function glow_count() = len([for (f=[0:4], i=[0:N-1], j=[0:N-1]) if (ctype(SEED+f,i,j)==2 && special(f,i,j)==0) 1]);
echo(GLOW_INSERTS = glow_count());

module shell_solid() {
  difference() {
    union() {
      translate([-S/2, -S/2, 0]) cube([S, S, H]);
      for (f=[0:4]) on_face(f) voxels(f);
    }
    translate([-S/2+W, -S/2+W, -1]) cube([S-2*W, S-2*W, H-W+1]);   // bottomless
    for (f=[0:4]) on_face(f) face_cuts(f);
    // fix radar window: re-fill handled by plate (cuts skipped there)
    translate([0, S/2, 5.2]) cube([12.5, 12, 7], center=true);      // USB-C plug opening (back, bottom), clears the plug overmold
    translate([MUTE_X, S/2, 6]) cube([7, 12, 3], center=true);      // mute switch lever slot (back)
    translate([MUTE_LED_X, S/2, MUTE_LED_Z]) rotate([90,0,0]) cylinder(d=3.2, h=12, center=true, $fn=24);   // red mute LED window
  }
  // corner bosses for M3 heat-set inserts (screws from below)
  for (x=[-1,1], y=[-1,1]) translate([x*(S/2-W-4), y*(S/2-W-4), 0])
    difference() { cylinder(d=9, h=14); translate([0,0,-1]) cylinder(d=4.2, h=10); }
}


// ---------- shell split (12-11): 4-wall tube + top lid + sensor holders, every part prints without supports ----------
// Tube: open bottom on the bed, full height; the lid drops in from above onto a 45-degree ledge (seam sits in the
// top face's 3 mm rim, between the wall and the first voxels). Lid: flat side down, voxels up.
// 12-19 (owner): lid is NOT glued - crush ribs on its 4 edges hold it, a pry slot at the back (+Y) lifts it with a
// fingernail. Holders press into the (unchanged) 0.6 mm lid grooves with crush-ribbed tongues -> no glue, and they fit
// lids printed before 12-19 too. The button goes in from below before the lid is pressed in.
LID_CLR = 0.15; LEDGE_W = 1.6; GROOVE = 0.6;
LID_RIB = 0.25;   // lid edge crush ribs: 0.25 out vs 0.15 clearance = 0.1 interference (tune after fit test)
TNG_RIB = 0.2;    // holder tongue crush ribs (groove is 0.2 wider than the old tongue -> 0.1 grip per side at a rib)
PRY_W = 8; PRY_D = 1.6; PRY_H = 1.4;   // pry slot in the lid edge at the back
LID_IN = S/2 - W - LID_CLR;                      // lid half-size
LUX_C = [cx(6), cy(4,0)];  MIC_C = [cx(5), cy(5,0)];
MIC_D = 14;   // INMP441 board diameter (owner measured 12-15)
// Holders printed before 12-15 (square 15.6 pocket): centre the round board over the port and fix it with 3 dabs of hot glue.
module holders_placed() {
  intersection() {
    union() {
      // mic pocket under the mic port (12-15: owner's INMP441 is ROUND, d14 -> round pocket d14.4, was 15.6 square)
      // 12-19: thin ring (1 mm wall) instead of the solid 19 x 19 block -> less material under the lid
      translate([cx(5), cy(5,0), H-W]) difference() {
        translate([0,0,-5]) cylinder(d=MIC_D+0.4+2, h=5, $fn=64);
        translate([0,0,-6]) cylinder(d=MIC_D+0.4, h=7, $fn=64);
      }
      // 2 clip tabs left + right (owner 12-15: the round board's two 3-pin rows sit at its top and bottom edge -> turn
      // the pin rows front/back). Top 2.6 mm under the ceiling: 1/16" gasket squeezed to ~1.4 + 1.2 mm board -> sealed
      translate([cx(5), cy(5,0), H-W-3.4]) for (a=[0,180]) rotate([0,0,a]) translate([MIC_D/2-0.8, -2, 0]) cube([1.2, 4, 0.8]);
      // light sensor pocket (GY-302 / BH1750): black collar keeps the lantern glow away from the sensor.
      // Chip side up against the window (1.4 mm gap for the parts), header pins point down, 2 clip ledges on the long sides.
      translate([cx(6), cy(4,0), H-W]) difference() {
        translate([-LUX_W/2-1.6, -LUX_L/2-1.6, -5]) cube([LUX_W+3.2, LUX_L+3.2, 5]);
        translate([-LUX_W/2, -LUX_L/2, -6]) cube([LUX_W, LUX_L, 7]);
      }
      translate([cx(6), cy(4,0), H-W-1.4-1.6-0.8]) for (d=[-1,1]) translate([d*(LUX_W/2-0.5)-0.5, -5, 0]) cube([1.0, 10, 0.8]);
      // tongues into the lid grooves
      for (c=[MIC_C]) translate([c[0], c[1], H-W]) { difference() { translate([-9.5,-9.5,0]) cube([19,19,GROOVE]); translate([-7.8,-7.8,-1]) cube([15.6,15.6,3]); }
        tongue_ribs(19, 19, 15.6, 15.6); }
      // mic ring meets the square tongue: 4 short spokes so the ring hangs from it
      translate([MIC_C[0], MIC_C[1], H-W-1]) for (a=[0:90:270]) rotate([0,0,a]) translate([MIC_D/2+0.4, -1.5, 0]) cube([2.0, 3, 1+GROOVE]);   // inside the tongue footprint (7.8..9.5)
      translate([LUX_C[0], LUX_C[1], H-W]) { difference() { translate([-LUX_W/2-1.6, -LUX_L/2-1.6, 0]) cube([LUX_W+3.2, LUX_L+3.2, GROOVE]);
                                                     translate([-LUX_W/2, -LUX_L/2, -1]) cube([LUX_W, LUX_L, 3]); }
        tongue_ribs(LUX_W+3.2, LUX_L+3.2, LUX_W, LUX_L); }
    }
    translate([-LID_IN+0.05, -LID_IN+0.05, 0]) cube([2*LID_IN-0.1, 2*LID_IN-0.1, H]);   // keep clear of the tube wall
  }
}
// half-round crush ribs on the outer and inner faces of a square tongue ring (2 per side), grip in the lid groove
module tongue_ribs(ox, oy, ix, iy) {
  for (sx=[-1,1], k=[-1,1]) {
    translate([sx*ox/2, k*oy/5, 0]) cylinder(r=TNG_RIB, h=GROOVE, $fn=12);
    translate([sx*ix/2, k*iy/5, 0]) cylinder(r=TNG_RIB, h=GROOVE, $fn=12);
    translate([k*ox/5, sx*oy/2, 0]) cylinder(r=TNG_RIB, h=GROOVE, $fn=12);
    translate([k*ix/5, sx*iy/2, 0]) cylinder(r=TNG_RIB, h=GROOVE, $fn=12);
  }
}
module holder_grooves() {   // in the lid underside, 0.2 mm wider than the tongues
  translate([MIC_C[0], MIC_C[1], H-W-1]) difference() { translate([-9.7,-9.7,0]) cube([19.4,19.4,1+GROOVE+0.2]); translate([-7.6,-7.6,-1]) cube([15.2,15.2,4]); }
  translate([LUX_C[0], LUX_C[1], H-W-1]) difference() { translate([-LUX_W/2-1.8, -LUX_L/2-1.8, 0]) cube([LUX_W+3.6, LUX_L+3.6, 1+GROOVE+0.2]);
                                                     translate([-LUX_W/2+0.2, -LUX_L/2+0.2, -1]) cube([LUX_W-0.4, LUX_L-0.4, 4]); }
}
// ---------- sensor bracket (12-19, owner idea): one piece for mic + light sensor, NO glue, works on every top ----------
// The mic and light-sensor cells of the top are flat 2.4 mm islands ringed by the 1.8 mm voxel slots. Snap lips go up
// through those slots and hook over the island top (ramp on top = clicks in when pushed up from below, flat catch under).
// 2 lips at the mic (front/back slots), 1 at the light sensor (its left slot; the board covers the others) + a thin bridge.
SB_T = 1.0;     // lip tab thickness (in the 1.8 slot: 0.1 to the island, 0.7 left for the tab to flex)
SB_LIP = 0.4;   // how far the catch reaches over the island (tune after the test print)
SB_TW = 6;      // tab width along the slot
SB_CLR = 0.1;   // gap between tab and island edge
module sb_lip(len) {   // tab in local frame: island edge at y=0 (+y = into the island), plate top at z=0, underside z=-W
  translate([-len/2, -SB_CLR-SB_T, -W-1]) cube([len, SB_T, W+1+0.1]);                               // tab through the slot
  translate([-len/2, -SB_CLR-SB_T, 0.1]) hull() {                                                    // catch + ramp
    cube([len, SB_T+SB_CLR+SB_LIP, 0.01]);
    translate([0, 0, 0.8]) cube([len, SB_T, 0.01]);
  }
}
module sensor_bracket() {
  isl = (cell-GAP)/2;   // island half-size (edge of the slot)
  intersection() {
    union() {
      // mic ring (thin wall) + 2 board clip tabs, top flush with the plate underside
      translate([MIC_C[0], MIC_C[1], H-W]) difference() {
        translate([0,0,-5]) cylinder(d=MIC_D+0.4+2, h=5, $fn=64);
        translate([0,0,-6]) cylinder(d=MIC_D+0.4, h=7, $fn=64);
      }
      translate([MIC_C[0], MIC_C[1], H-W-3.4]) for (a=[0,180]) rotate([0,0,a]) translate([MIC_D/2-0.8, -2, 0]) cube([1.2, 4, 0.8]);
      // light-sensor collar (black, keeps the ring glow out) + 2 clip ledges
      translate([LUX_C[0], LUX_C[1], H-W]) difference() {
        translate([-LUX_W/2-1.6, -LUX_L/2-1.6, -5]) cube([LUX_W+3.2, LUX_L+3.2, 5]);
        translate([-LUX_W/2, -LUX_L/2, -6]) cube([LUX_W, LUX_L, 7]);
      }
      translate([LUX_C[0], LUX_C[1], H-W-1.4-1.6-0.8]) for (d=[-1,1]) translate([d*(LUX_W/2-0.5)-0.5, -5, 0]) cube([1.0, 10, 0.8]);
      // mic lips: front (-y) and back (+y) slots, catches pointing into the island
      for (sgn=[-1,1]) translate([MIC_C[0], MIC_C[1]+sgn*isl, H]) rotate([0,0, sgn>0 ? 180 : 0]) sb_lip(SB_TW);
      // pads joining the mic lips to the ring wall
      for (sgn=[-1,1]) translate([MIC_C[0]-SB_TW/2, MIC_C[1]+sgn*(isl+SB_CLR+SB_T/2)-SB_T/2-(sgn>0?0:0), H-W-1.5]) cube([SB_TW, SB_T, 1.5]);
      // light-sensor lip: left slot (-x), catch pointing +x
      translate([LUX_C[0]-isl, LUX_C[1], H]) rotate([0,0,-90]) sb_lip(SB_TW);
      // thin bridge mic ring -> light collar (1.6 x 3 mm, under the plate)
      hull() {
        translate([MIC_C[0]+5, MIC_C[1]-5, H-W-1.6]) cylinder(d=3, h=1.6, $fn=16);
        translate([LUX_C[0]-LUX_W/2-0.8, LUX_C[1]+LUX_L/2+0.8, H-W-1.6]) cylinder(d=3, h=1.6, $fn=16);
      }
    }
    translate([-LID_IN+0.05, -LID_IN+0.05, 0]) cube([2*LID_IN-0.1, 2*LID_IN-0.1, H+5]);   // keep clear of the tube wall
  }
}
module sensor_bracket_print() { translate([0,0,-(H-W-5)]) sensor_bracket(); }   // upright: lips up, nothing on supports

module shell_tube() {
  difference() {
    shell_solid();
    translate([-S/2+W, -S/2+W, H-W-0.01]) cube([S-2*W, S-2*W, 20]);
  }
  // 45-degree support ledge under the lid, all 4 walls (gap where the light-sensor holder meets the +X wall)
  difference() {
    for (a=[0:90:270]) rotate([0,0,a]) hull() {
      translate([-S/2+W, -S/2+W, H-W-0.01]) cube([S-2*W, LEDGE_W, 0.01]);
      translate([-S/2+W, -S/2+W, H-W-LEDGE_W]) cube([S-2*W, 0.01, 0.01]);
    }
    translate([LUX_C[0]-LUX_W/2-2, LUX_C[1]-LUX_L/2-2, H-W-6]) cube([LUX_W+4, LUX_L+4, 7]);
    for (f=[1:4]) on_face(f) face_cuts(f);
  }
}
module shell_top() {
  difference() {
    union() {
      intersection() { shell_solid(); translate([-LID_IN, -LID_IN, H-W]) cube([2*LID_IN, 2*LID_IN, 20]); }
      // crush ribs on the 4 lid edges (2 per side, over the lid thickness): glueless press fit into the tube
      for (a=[0:90:270], t=[-0.3, 0.3]) rotate([0,0,a]) translate([t*2*LID_IN, LID_IN, H-W]) cylinder(r=LID_RIB, h=W, $fn=12);
    }
    holder_grooves();
    // pry slot at the back edge (+Y, USB side): fingernail / small screwdriver between tube wall and lid
    translate([-PRY_W/2, LID_IN-PRY_D, H-PRY_H]) cube([PRY_W, PRY_D+1, PRY_H+1]);
  }
}
module shell_body() { shell_tube(); shell_top(); holders_placed(); }
module shell_onepiece() { shell_solid(); holders_placed(); }   // original single-piece shell (needs supports under the ceiling)
// print layouts
module shell_top_print() { translate([0,0,-(H-W)]) shell_top(); }
module holders_print() {   // flipped: lid side on the bed
  for (c=[[MIC_C, [-13,0], [9.6,9.6]], [LUX_C, [13,0], [LUX_W/2+1.7, LUX_L/2+1.7]]]) translate([c[1][0], c[1][1], H-W+GROOVE]) rotate([180,0,0])
    intersection() { translate([-c[0][0], -c[0][1], 0]) holders_placed(); translate([-c[2][0], -c[2][1], 0]) cube([2*c[2][0], 2*c[2][1], H]); }
}
module flat_cap_down() { translate([0,0,CAP]) rotate([180,0,0]) children(); }   // inserts: visible face on the bed
module glow_plate() { for (k=[0:glow_count()-1]) translate([(k%10)*(cell+1), floor(k/10)*(cell+1), 0]) flat_cap_down() glow_insert(); }

module glow_inserts() { for (f=[0:4]) on_face(f) voxels(f, glow=true); }

include <base_v4.scad>

module shell_parts() {   // things mounted in the shell (move with it)
  color("#777") translate([cx(5)-7, cy(5,0)-7, H-W-1.5]) cube([14,14,1.5]);       // foam gasket
  color("#5a2a6b") translate([cx(5)-7, cy(5,0)-7, H-W-2.7]) cube([14,14,1.2]);   // INMP441 under mic port
  color("#1b4b8b") translate([cx(6)-6.95, cy(4,0)-9.25, H-W-3.0]) cube([13.9,18.5,1.6]); // GY-302 light sensor
}

module assembly(lift=0) {
  color("#2b2e33") { base_plate(); feet_placed(); }
  electronics();
  translate([0,0,lift]) {
    color("#33373d") shell_body();
    color([1,0.5,0.1,0.85]) glow_inserts();
    if (lift > 0) shell_parts();
  }
}

//MAIN if (VIEW == 0) assembly(0);
//MAIN if (VIEW == 1) assembly(LIFT);
//MAIN if (VIEW == 2) { color("#2b2e33") base_plate(); electronics(); }
