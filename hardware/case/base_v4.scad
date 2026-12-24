// ---------- base plate v3: everything that holds a part is printed with the plate ----------
// Boards slide into slotted rails from above (no screws, swap any module). Coordinates: base top = z 0,
// front (radar, IR) = -Y, back (USB-C, mute) = +Y, inside of the walls = +-IN.
// Dayton CE54N-4 (spec sheet): frame 53.5 x 55.5, 4 slots 5.8x3.5 on a 61 mm circle (corners), cutout/cone 49,
// overall depth 32, magnet 33. Vas 0.111 L, Qts 0.58 -> ~180 ml net sealed box = Qtc ~0.74, fc ~215 Hz.
// speaker stand (12-12): the rubber surround sticks out past the frame and the cone moves ~2-3 mm, so face down it
// would rub on the plate. The frame sits on a raised ring; SP_H = surround height above the frame + 2.5 mm (measure!).
SP_H = 4; SP_ID = 50;
DRV_A = 53.5; DRV_B = 55.5; DRV_BC = 61; DRV_D = 32; DRV_MAG = 33; DRV_CONE = 49;
BOX = 64; BOX_T = 2.2; BOX_H = 62.5;      // speaker box outer size, wall, top surface height (internal 59.6 x 59.6 x 58.1)
BOX_TOP = 4.4;                             // top skin: thick so the ring's solder joints + wires get a 3 mm pocket (1.4 mm left)
SHT_X = -S/2 + W + 9; SHT_Y = -22;
SHT_B = 13;   // SHT40 board width across the rails (owner's board 10 x 13 mm, 12-15; slot was for 15.6)
// USB-C breakout (owner measured 12-14): 21 x 12 mm, 2 holes d2.4, hole edge 1.35 mm from the sides -> centres 15.9 mm apart.
// Lies flat, socket toward the back wall; receptacle (assumed 1.5 mm past the board edge) pokes ~1.2 mm into the wall slot.
// Held by 2 posts with pegs through its holes (push/pull of the cable goes into the pegs) + a dab of glue on each peg.
USB_W = 21; USB_L = 12; USB_OUT = 1.5; USB_HOLE_E = 1.35 + 1.2;   // hole centre to side / socket edge (socket-edge value from the photo)
USB_Y1 = S/2 - W + 1.2 - USB_OUT;     // board edge on the socket side
USB_Y0 = USB_Y1 - USB_L;
USB_HX = USB_W/2 - USB_HOLE_E; USB_HY = USB_Y1 - USB_HOLE_E;
USB_POST = 2.0;                        // board underside height: receptacle centred on the shell slot (z 5.2); 2 mm room for trimmed pins
module usb_posts() {
  for (x=[-1,1]) translate([x*USB_HX, USB_HY, 0]) {
    cylinder(d=5, h=USB_POST);
    cylinder(d=2.1, h=USB_POST + 1.6 + 0.8);       // peg through the 2.4 mm hole, 0.8 mm proud for the glue dab
  }
}
// ONE-OFF for bases printed before 12-14 (they have 2 small 4 mm posts at x +-4.5): this frame drops over those old posts
// (2 holes = locator), its own posts carry the board. Glue the frame down, glue the board on the pegs.
OLD_USB_Y = S/2 - W + 1.2 - 22 + 4;   // old post centre
module usb_addon() {
  difference() {
    union() {
      for (x=[-1,1]) translate([x*USB_HX - 1.5 + x*1.2, OLD_USB_Y - 3, 0]) cube([3, USB_HY - OLD_USB_Y + 3, 1.2]);  // 2 side arms (outside the pin row)
      translate([-USB_HX - 2.7, OLD_USB_Y - 3, 0]) cube([2*USB_HX + 5.4, 6, 1.2]);                                   // cross bar over the old posts
      for (x=[-1,1]) translate([x*USB_HX, USB_HY, 0]) { cylinder(d=5, h=USB_POST); cylinder(d=2.1, h=USB_POST + 1.6 + 0.8); }   // same height as on new bases: socket stays centred on the wall slot
    }
    for (x=[-4.5,4.5]) translate([x, OLD_USB_Y, -1]) cylinder(d=4.4, h=4);   // sits over the old 4 mm posts
  }
}
MUTE_X = -30;
MUTE_LED_X = MUTE_X + 13; MUTE_LED_Z = 6;   // red mute LED, back wall, next to the switch
IN    = S/2 - W;          // inner wall face
CLR   = 0.4;              // gap to the shell wall so the shell slides down freely
// mute switch: vertical micro DPDT (WMYCONGCONG 50 pcs, listing 8.7 x 3 x 7 mm incl. pins), lies on its side,
// lever points through the back-wall slot (z 4.5-7.5), pins point inwards. Measure the real part and adjust:
MS_L = 9.1; MS_T = 3.65;      // length incl. metal end tabs 9.1; thickness (Z) 3.65 (listing drawing read by owner 12-08; text said 3)
MS_DEPTH = 5.4;               // body + lever without pins: drawing says 8.55 total incl. ~3 mm pins (measure on arrival)
MS_TIP = IN + 1.0;            // lever tip pokes 1 mm into the wall slot (same idea as the USB-C receptacle)
MS_Z = 6 - MS_T/2;            // body bottom, lever centred on the shell slot (z = 6)
SLOT  = 1.8;              // rail slot for 1.6 mm boards
// carrier: 70 x 90 mm perfboard standing in landscape behind the lantern, parts face the back wall
CAR_W = 90; CAR_H = 70; CAR_Y = 36; CAR_Z = 12;   // 2 mm behind the speaker box
// lantern (translucent inner box) and LED ring
LAN = BOX; LAN_T = 1.6; LAN_Z = BOX_H; LAN_H = 100;  RING_Z = BOX_H; RING_D = 37;   // lantern sits on the box, ring lies on the box top
// radar, IR, RF
LDZ  = H/2 + (cy(2,1)+cy(3,1))/2;   // radar window centre height
IRZ  = H/2 + cy(0,1);               // IR LED row height
IRRZ = H/2 + cy(1,1);               // IR receiver height
LD_W = 22; LD_H = 16; LD_Y = -IN + CLR + 3.2;
CC_X = 50; CC_W = 15; CC_L = 28; CC_Z = 6;

// a vertical post with a board slot cut into one side. dir = direction the slot opens (+-1 along axis)
module rail_x(x, y, z0, z1, dir, slot_z0=0) {     // board plane = YZ? no: board plane = XZ, edge at x, slot opens to -dir*X
  difference() {
    translate([x - (dir>0?0:5), y-3, z0]) cube([5, 6, z1-z0]);
    translate([x - (dir>0?0.01:1.6), y-SLOT/2, max(z0,slot_z0)]) cube([1.61, SLOT, z1]);
  }
}
module rail_y(x, y, z0, z1, dir, slot_z0=0) {     // board plane = YZ, edge at y
  difference() {
    translate([x-3, y - (dir>0?0:5), z0]) cube([6, 5, z1-z0]);
    translate([x-SLOT/2, y - (dir>0?0.01:1.6), max(z0,slot_z0)]) cube([SLOT, 1.61, z1]);
  }
}

BOX_TABS = [[-(BOX/2+4.5), 0], [BOX/2+4.5, 0], [0, -(BOX/2+4.5)]];   // left, right, front (back is the carrier)

FEET_XY = [for (x=[-1,1], y=[-1,1]) [x*(S/2-22), y*(S/2-22)]];   // feet set 22 mm in from the edges
// one foot (print 4): flat on the bed, spigot up. GLUED (owner 12-14: no screws, nothing metal underneath):
// the 8 mm spigot centres it in the base recess (0.2 mm glue gap), a drop of CA or 2K epoxy. Solid, closed bottom,
// 0.6 mm chamfer on the bottom edge (no elephant foot, softer edge on furniture).
module foot() {
  hull() { translate([0,0,0.6]) cylinder(d=16, h=FEET-0.6); cylinder(d=16-1.2, h=0.6); }
  translate([0,0,FEET]) cylinder(d=8, h=1);
}
module feet_placed() { for (f=FEET_XY) translate([f[0], f[1], -BASE-FEET]) foot(); }

module base_plate() {
  difference() {
    translate([-S/2, -S/2, -BASE]) cube([S, S, BASE]);
    // speaker grille: hex holes over the cone (49 mm)
    for (ix=[-7:7], iy=[-7:7]) let(x = ix*3.9 + (iy%2)*1.95, y = iy*3.38)
      if (sqrt(x*x+y*y) < DRV_CONE/2-3) translate([x,y,-BASE]) cylinder(d=3.3, h=3*BASE, center=true, $fn=6);
    // driver: 4 pilot holes for M3 self-tapping screws through the frame slots (blind, 1 mm skin left)
    for (a=[45:90:315]) rotate([0,0,a]) translate([DRV_BC/2, 0, -BASE+1]) cylinder(d=2.5, h=BASE);
    // speaker box: 3 pilot holes for its foot tabs
    for (p=BOX_TABS) translate([p[0], p[1], -BASE+0.6]) cylinder(d=2.5, h=BASE);   // M3x10 since 12-15 (tab 4 + foam 1.6): 0.6 mm skin left
    for (ix=[-5.5,-3,6,8.5], iy=[-1:1]) translate([SHT_X + ix, SHT_Y + iy*4, -BASE]) cylinder(d=2.4, h=3*BASE, center=true);  // SHT40 air intake
    // feet (printed separately, glued since 12-14): 1.2 mm deep centring recess = glue pocket
    for (f=FEET_XY) translate([f[0], f[1], -BASE]) translate([0,0,-1]) cylinder(d=8.4, h=2.2);
    for (x=[-1,1], y=[-1,1]) translate([x*(S/2-W-4), y*(S/2-W-4), -BASE]) {
      cylinder(d=3.4, h=3*BASE, center=true); cylinder(d1=6.5, d2=3.4, h=2);  // countersunk M3
    }
  }
  // driver locating ring (frame drops in face down, on a 1/16" foam gasket) - keeps it centred over the grille
  difference() {   // raised stand under the frame: cone + surround hang free above the grille
    translate([-DRV_A/2, -DRV_B/2, 0]) cube([DRV_A, DRV_B, SP_H]);
    translate([0, 0, -1]) cylinder(d=SP_ID, h=SP_H + 2);
    for (a=[45:90:315]) rotate([0,0,a]) translate([DRV_BC/2, 0, -1]) cylinder(d=2.5, h=SP_H + 2);   // screw pilots continue
  }
  difference() { translate([-DRV_A/2-1.6, -DRV_B/2-1.6, 0]) cube([DRV_A+3.2, DRV_B+3.2, SP_H + 2]);
                 translate([-DRV_A/2-0.4, -DRV_B/2-0.4, -1]) cube([DRV_A+0.8, DRV_B+0.8, SP_H + 4]);
                 for (a=[0:90:270]) rotate([0,0,a]) translate([DRV_A/2-6, -6, SP_H]) cube([10, 12, 4]); } // finger/screwdriver gaps
  // SHT40 corner (front-left): baffle + slot for a breakout up to 15 mm wide, standing on edge
  translate([SHT_X, SHT_Y, 0]) difference() {
    translate([-9, -9, 0]) cube([18, 18, 22]);
    translate([-7.8, -7.8, -1]) cube([18, 15.6, 24]);   // open towards the left wall slots
  }
  translate([SHT_X, SHT_Y, 0]) { rail_y(1, -(SHT_B/2+0.2), 0, 14, 1, 3); rail_y(1, SHT_B/2+0.2, 0, 14, -1, 3); }   // 0.2 mm play per side
  // USB-C board standoffs + mute switch bracket
  usb_posts();
  // mute: vertical micro DPDT on its side in a cradle; pole 1 = GPIO2 sense, pole 2 = mic 3V3 <-> red mute LED
  // floor + 2 side cheeks (take the slide force) + 2 back stops at the ends (take the push); centre stays open for the pins
  translate([MUTE_X, 0, 0]) difference() {
    translate([-MS_L/2-2.2, MS_TIP-MS_DEPTH-2.5, 0]) cube([MS_L+4.4, MS_DEPTH+2.5-1.0-CLR, MS_Z+MS_T]);
    translate([-MS_L/2-0.15, MS_TIP-MS_DEPTH-0.1, MS_Z]) cube([MS_L+0.3, 10, 10]);     // switch pocket, open top + front
    translate([-3.5, MS_TIP-MS_DEPTH-5, MS_Z-0.3]) cube([7.0, 10, 10]);               // pin + wire gap through the back
  }
  // red 3 mm mute LED holder: LED tip sits just inside the wall, shines through a 3.2 mm hole (shell still slides down)
  translate([MUTE_LED_X, IN-CLR, 0]) difference() {
    translate([-3.5, -6, 0]) cube([7, 6, 8.5]);
    translate([0, 1, MUTE_LED_Z]) rotate([90,0,0]) cylinder(d=3.15, h=8, $fn=24);   // LED body
    translate([0, -4.8, MUTE_LED_Z]) rotate([90,0,0]) cylinder(d=4.0, h=2, $fn=24);   // flange seat, legs out the back
  }
  // carrier rails (70 x 90 board slides in from above, rests on the rail shoulders at CAR_Z)
  for (s=[-1,1]) rail_x(s*(CAR_W/2-1.5), CAR_Y+0.8, 0, CAR_Z+CAR_H-4, s<0 ? -1 : 1, CAR_Z);
  // radar: LD2410C (22 x 16) stands in two rails 2.5 mm behind the radar window
  for (s=[-1,1]) rail_x(s*(LD_W/2-1.5), LD_Y, 0, LDZ+LD_H/2, s<0 ? -1 : 1, LDZ-LD_H/2);
  // IR: 3 LED holders aimed like the window channels + the 1838 receiver cradle in the middle
  difference() {
    union() {
      for (k=[-1:1]) translate([cx(3+2*k) + IR_OFF(IR_ANG*k), -IN+CLR, 0]) rotate([0,0,IR_ANG*k])
        translate([-4, 0, 0]) cube([8, 9, IRZ+4]);
      translate([-4.5, -IN+CLR, 0]) cube([9, 7, IRRZ+4]);                               // receiver post
    }
    for (k=[-1:1]) translate([cx(3+2*k) + IR_OFF(IR_ANG*k), -IN+CLR, IRZ]) rotate([0,0,IR_ANG*k]) {
      translate([0,-1,0]) rotate([-90,0,0]) cylinder(d=3.15, h=6);                       // LED body (tip at the wall)
      translate([0,4.6,0]) rotate([-90,0,0]) cylinder(d=4.2, h=10);                       // flange + leads out the back
    }
    translate([-3.2, -IN+CLR-1, IRRZ-3.9]) cube([6.4, 6.2, 20]);                         // 1838 body, drops in from above
    translate([-2, -IN+CLR+3, IRRZ-9]) cube([4, 10, 6]);                                 // legs out the back
    // keep the shell's front wall slide path clear
    translate([-S/2, -S/2-5, -1]) cube([S, 5+W+CLR, 100]);
  }
  // CC1101 (28 x 15, SMA end up, pins at the bottom facing the centre) in two rails on the right
  for (s=[-1,1]) rail_y(CC_X+0.8, s*(CC_W/2-1.5), 0, CC_Z+CC_L-6, s<0 ? -1 : 1, CC_Z);
  translate([CC_X+0.8-3, -CC_W/2-3.5, 0]) cube([6, CC_W+7, 3]);
}

// sealed speaker box: printed upside down (top on the bed, no supports), foot tabs screw into the base,
// 1/16" foam gasket under the rim. Wires leave through one 3.5 mm hole, sealed with hot glue. Light polyester fill inside.
module speaker_box_solid() {
  difference() {
    union() {
      translate([-BOX/2, -BOX/2, 0]) cube([BOX, BOX, BOX_H]);
      for (p=BOX_TABS) hull() { translate([p[0], p[1], 0]) cylinder(d=9, h=4); translate([p[0]*0.85, p[1]*0.85, 0]) cylinder(d=9, h=4); }
    }
    translate([-BOX/2+BOX_T, -BOX/2+BOX_T, -1]) cube([BOX-2*BOX_T, BOX-2*BOX_T, BOX_H-BOX_TOP+1]);
    for (p=BOX_TABS) translate([p[0], p[1], -1]) { cylinder(d=3.4, h=20); translate([0,0,5]) cylinder(d=6.5, h=20); }
    translate([-BOX/2-1, 18, 8]) rotate([0,90,0]) cylinder(d=3.5, h=5);                   // wire hole (left wall, rear): 3.5 mm since 12-15, two 22 AWG silicone wires were very tight in 3 mm
    translate([0, 0, BOX_H-1]) cylinder(d=RING_D+0.8, h=2);                               // LED ring recess (1 mm)
    // wire groove, 3 mm deep, all the way round: covers the ring's through-hole pads (r ~16.5, spread over ~150 deg:
    // PWR5V, GND, DI, DO) and the space just outside the ring, so wires run round to the exit at +X in any orientation
    translate([0,0,BOX_H-3]) difference() { cylinder(d=44, h=4); translate([0,0,-1]) cylinder(d=29, h=6); }
    translate([20, -4, BOX_H-3]) cube([BOX/2-20+1, 8, 4]);                                 // exit channel to the +X edge
  }
  // centring boss in the ring's 23 mm hole (the groove removed the recess edge)
  translate([0,0,BOX_H-1]) cylinder(d=22.4, h=1.6);
  // locating lip for the lantern
  translate([0,0,BOX_H]) difference() {
    translate([-(BOX-2*LAN_T-0.6)/2, -(BOX-2*LAN_T-0.6)/2, 0]) cube([BOX-2*LAN_T-0.6, BOX-2*LAN_T-0.6, 2]);
    translate([-(BOX-2*LAN_T-4)/2, -(BOX-2*LAN_T-4)/2, -1]) cube([BOX-2*LAN_T-4, BOX-2*LAN_T-4, 4]);
    translate([BOX/2-8, -6, -1]) cube([10, 12, 4]);                                         // ring wires out (lines up with the lantern's +X cable exit)
  }
}

TUBE_H = BOX_H - BOX_TOP;        // tube = walls + foot tabs, lid = the 4.4 mm top with ring recess/groove/lip
// tongue and groove (12-12, replaces 1.8 mm corner pegs that did not print): ridge on the wall top, groove under the lid.
// Interrupted where the LED-ring wire channel crosses the +X wall (the groove would break through there).
TG_W = 1.2; TG_H = 1.5; TG_CLR = 0.25; TG_D = TG_H + 0.4;
TG_MID = BOX/2 - BOX_T/2;
module tg_ring(w, h) {
  difference() {
    translate([-TG_MID - w/2, -TG_MID - w/2, 0]) cube([2*TG_MID + w, 2*TG_MID + w, h]);
    translate([-TG_MID + w/2, -TG_MID + w/2, -1]) cube([2*TG_MID - w, 2*TG_MID - w, h + 2]);
    translate([TG_MID - 5, -6, -1]) cube([10, 12, h + 2]);      // gap at the ring-wire exit channel
  }
}
// tube: printed open end up, tabs on the bed, no supports
module speaker_tube() {
  intersection() { speaker_box_solid(); translate([-100,-100,-1]) cube([200,200,TUBE_H+1]); }
  translate([0, 0, TUBE_H - 0.01]) tg_ring(TG_W, TG_H + 0.01);
}
// lid: printed flat side down, no supports; glue + seal onto the tube rim (CA or a thin silicone bead)
module speaker_lid() {
  difference() {
    intersection() { speaker_box_solid(); translate([-100,-100,TUBE_H]) cube([200,200,50]); }
    translate([0, 0, TUBE_H - 1]) tg_ring(TG_W + 2*TG_CLR, TG_D + 1);
  }
}
module speaker_box() { speaker_tube(); speaker_lid(); }

// translucent lantern: sits on the speaker box, open bottom, closed top with the button tact switch pocket
// owner's kit (2026-12-08): 6 x 6.8 mm body (legs kink wider below the body). SW_H = total height incl. plunger.
SW_A = 6.4; SW_B = 7.2; SW_H = 5;
SW_Z = H - W - 2 - SW_H - 0.2;   // switch body bottom: plunger ends 0.2 mm under the button stem
module lantern(block=true, recess=false) {   // block = switch block on top; recess = 0.6 mm locating pocket for a glued-on block
  translate([0,0,LAN_Z]) difference() {
    union() {
      difference() {
        translate([-LAN/2, -LAN/2, 0]) cube([LAN, LAN, LAN_H-LAN_Z]);
        translate([-LAN/2+LAN_T, -LAN/2+LAN_T, -1]) cube([LAN-2*LAN_T, LAN-2*LAN_T, LAN_H-LAN_Z-LAN_T+1]);
        for (a=[0:90:270]) rotate([0,0,a]) {
          for (k=[0:5]) translate([LAN/2, -20+k*8, (LAN_H-LAN_Z)-12]) cube([4, 3, 12], center=true);  // air slots up high
          translate([LAN/2, 0, 3]) cube([4, 12, 8], center=true);                                   // cable exit at the bottom
        }
      }
      if (block) translate([-7, -7, LAN_H-LAN_Z-1]) cube([14, 14, SW_Z - LAN_H + 3]);              // switch block
    }
    translate([-SW_A/2, -SW_B/2, SW_Z-LAN_Z]) cube([SW_A, SW_B, SW_H]);
    for (a=[0:90:270]) rotate([0,0,a]) translate([2.5, -0.6, SW_Z-LAN_Z-0.6]) cube([6, 1.2, 4]);
    translate([0,0,LAN_H-LAN_Z-5]) cylinder(d=4, h=20);
    if (recess) translate([-7.2, -7.2, LAN_H-LAN_Z-0.6]) cube([14.4, 14.4, 1]);                     // where the block goes
  }
}

// lantern (12-13, owner's idea): one-piece body printed upside down (closed top on the bed, no supports, no glue seam
// at the top edge); only the small switch block is printed separately and glued into a 0.6 mm locating recess.
module lantern_body() { lantern(block=false, recess=true); }
module switch_block() {
  intersection() { lantern(block=true); translate([-7, -7, LAN_H]) cube([14, 14, 20]); }
  difference() { translate([-7, -7, LAN_H - 0.6]) cube([14, 14, 0.6]); translate([0, 0, LAN_H - 1]) cylinder(d=4, h=2); }   // plug into the recess
}

module electronics() {
  // CE54N-4 face down: frame, basket, magnet
  translate([0,0,SP_H]) color("#222") difference() { translate([-DRV_A/2, -DRV_B/2, 0]) cube([DRV_A, DRV_B, 3]); translate([0,0,-1]) cylinder(d=DRV_CONE-4, h=5); }
  translate([0,0,SP_H]) color("#333") translate([0,0,3]) cylinder(d1=48.5, d2=DRV_MAG+2, h=9.5);
  translate([0,0,SP_H]) color("#666") translate([0,0,12.5]) cylinder(d=DRV_MAG, h=DRV_D-12.5);
  translate([0,0,SP_H]) color("#c33") translate([0,0,1]) cylinder(d=DRV_CONE-6, h=0.5);
  color([1,0.55,0.15]) translate([0,0,RING_Z]) difference() { cylinder(d=RING_D, h=1.6); cylinder(d=23, h=5, center=true); }
  for (a=[15:30:359]) color([1,0.8,0.3]) rotate([0,0,a]) translate([15,0,RING_Z+2.2]) cube([5,5,1.4], center=true);
  color("#222") translate([-3,-3.4,SW_Z]) cube([6,6.8,3.5]); color("#333") translate([0,0,SW_Z+3.5]) cylinder(d=3.5,h=SW_H-3.5);
  // carrier 70 x 90 + ESP32-S3 DevKitC on female headers, MAX98357A, 74AHCT125, JST row along the bottom edge
  color("#2e6b3a") translate([-CAR_W/2, CAR_Y, CAR_Z]) cube([CAR_W, 1.6, CAR_H]);
  color("#111") for (r=[0,1]) translate([-29, CAR_Y+1.6, CAR_Z+38+r*23]) cube([56, 8.5, 2.5]);     // female headers
  color("#1b2a8b") translate([-34, CAR_Y+10.1, CAR_Z+35]) cube([69, 1.6, 30]);                  // ESP32-S3 DevKitC
  color("#ccc") translate([-24, CAR_Y+11.7, CAR_Z+40]) cube([18, 3.2, 20]);                     // module can
  color("#6b1b1b") translate([20, CAR_Y+1.6, CAR_Z+8]) cube([18, 3, 19]);                       // MAX98357A
  color("#111") translate([-8, CAR_Y+1.6, CAR_Z+10]) cube([19, 4, 7]);                          // 74AHCT125
  color("#eee") for (k=[0:5]) translate([-42+k*10, CAR_Y+1.6, CAR_Z+1]) cube([8, 6, 5]);        // JST-XH sockets
  // USB-C breakout + mute switch
  color("#c0392b") translate([-USB_W/2, USB_Y0, USB_POST]) difference() { cube([USB_W, USB_L, 1.6]);
    for (x=[-1,1]) translate([USB_W/2 + x*USB_HX, USB_HY - USB_Y0, -1]) cylinder(d=2.4, h=4); }
  color("#aaa") translate([-4.5, USB_Y1 + USB_OUT - 7.3, USB_POST + 1.6]) cube([9, 7.3, 3.2]);
  color("#222") translate([MUTE_X-MS_L/2, MS_TIP-MS_DEPTH, MS_Z]) cube([MS_L, MS_DEPTH-1.5, MS_T]);   // DPDT micro slide
  color("#bbb") for (i=[-1:1], k=[0:1]) translate([MUTE_X+i*2-0.25, MS_TIP-MS_DEPTH-2.5, MS_Z+0.7+k*1.6]) cube([0.5, 2.5, 0.3]);  // pins
  color("red") translate([MUTE_LED_X, IN-CLR-0.3, MUTE_LED_Z]) rotate([90,0,0]) cylinder(d=3, h=5.3, $fn=24);
  color("#ddd") translate([MUTE_X-0.8, MS_TIP-1.5, 6-0.75]) cube([1.6, 1.5, 1.5]);   // lever
  // radar
  color("#3b7b2a") translate([-LD_W/2, LD_Y-0.8, LDZ-LD_H/2]) cube([LD_W, 1.6, LD_H]);
  // IR LEDs + receiver
  for (k=[-1:1]) translate([cx(3+2*k) + IR_OFF(IR_ANG*k), -IN+CLR, IRZ]) rotate([0,0,IR_ANG*k]) {
    color([0.45,0.3,0.6]) rotate([-90,0,0]) cylinder(d=3, h=4.6);
    color("#aaa") translate([0,4.6,0]) rotate([-90,0,0]) cylinder(d=0.5, h=8);
  }
  color("#111") translate([-3, -IN+CLR+0.1, IRRZ-3.7]) cube([6, 5, 7.5]);
  // CC1101 + antenna straight up
  color("#1b5b8b") translate([CC_X, -CC_W/2, CC_Z]) cube([1.6, CC_W, CC_L]);
  color("#d4af37") translate([CC_X+0.8, 0, CC_Z+CC_L]) cylinder(d=6.5, h=10);
  color("#111") translate([CC_X+0.8, 0, CC_Z+CC_L+10]) cylinder(d=8, h=50);
  // SHT40 breakout on edge in its rails
  color("#8b6b1b") translate([SHT_X+0.2, SHT_Y-6, 4]) cube([1.6, 12, 10]);
}
