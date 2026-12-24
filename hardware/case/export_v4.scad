include <cube_v4.scad>
PART = "shell";
if (PART == "shell") shell_tube();
if (PART == "shell_onepiece") shell_onepiece();
if (PART == "top") shell_top_print();
if (PART == "holders") holders_print();
if (PART == "sensor_bracket") sensor_bracket_print();   // 12-19: replaces holders.stl, no glue, fits every top
if (PART == "glow") glow_plate();
if (PART == "base") base_plate();
if (PART == "lantern") rotate([180,0,0]) translate([0,0,-LAN_H]) lantern_body();   // closed top on the bed
if (PART == "switch_block") translate([0,0,-(LAN_H - 0.6)]) switch_block();          // flat side down, recess up
if (PART == "spkbox") speaker_tube();
if (PART == "spklid") translate([0,0,-TUBE_H]) speaker_lid();
if (PART == "foot") foot();
if (PART == "insert") flat_cap_down() glow_insert(slope=true);   // spare side single (= glow pattern S1 without label)
if (PART == "button") flat_cap_down() button_cap();   // visible cap on the bed
if (PART == "ir_c") flat_cap_down() ir_insert(0);
if (PART == "ir_l") flat_cap_down() ir_insert(-IR_ANG);
if (PART == "ir_r") flat_cap_down() ir_insert(IR_ANG);
if (PART == "fittest") difference() {
  translate([-14,-14,0]) cube([28,28,2.4]);
  translate([0,0,1.2]) cube([HOLE, HOLE, 10], center=true);
}
if (PART == "usb_addon") usb_addon();   // one-off: glue onto bases printed before 12-14
