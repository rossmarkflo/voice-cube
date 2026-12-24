# Voice Cube carrier PCB v1 generator (run inside kicad/kicad:9.0, see build.sh)
# Board 90 x 70 mm, 2 layers, 1.6 mm. Coordinates in mm seen from the component side
# (the side facing the cube's back wall); y grows downwards, bottom edge (y=70) rests on the rail shoulders.
import pcbnew, sys, os
from pcbnew import FromMM, VECTOR2I

OUT = sys.argv[1] if len(sys.argv) > 1 else "/work/out/carrier.kicad_pcb"
VARIANT = sys.argv[2] if len(sys.argv) > 2 else "A"   # A = INMP441 mic, B = ReSpeaker Lite (XMOS, 2 mics, echo cancel)
B_RS = VARIANT == "B"
LIB = "/usr/share/kicad/footprints"
W, H = 90.0, 70.0

b = pcbnew.BOARD()
b.SetCopperLayerCount(2)
ds = b.GetDesignSettings()
ds.SetBoardThickness(FromMM(1.6))

# ---------- net classes ----------
ns = ds.m_NetSettings
dflt = ns.GetDefaultNetclass()
dflt.SetTrackWidth(FromMM(0.35)); dflt.SetClearance(FromMM(0.25))
dflt.SetViaDiameter(FromMM(0.8)); dflt.SetViaDrill(FromMM(0.4))
pwr = pcbnew.NETCLASS("PWR")
pwr.SetTrackWidth(FromMM(0.8)); pwr.SetClearance(FromMM(0.3))
pwr.SetViaDiameter(FromMM(1.0)); pwr.SetViaDrill(FromMM(0.5))
ns.SetNetclass("PWR", pwr)
for n in ["VBUS", "+5V", "5V_ESP", "IR_LED_A", "AMP_VIN", "RS_5V"]:
    ns.SetNetclassPatternAssignment(n, "PWR")
mid = pcbnew.NETCLASS("MID")
mid.SetTrackWidth(FromMM(0.6)); mid.SetClearance(FromMM(0.25))
mid.SetViaDiameter(FromMM(0.8)); mid.SetViaDrill(FromMM(0.4))
ns.SetNetclass("MID", mid)
for n in ["IR_K1", "IR_K2", "IR_K3", "IR_COL", "MIC_VDD"]:
    ns.SetNetclassPatternAssignment(n, "MID")

nets = {}
def net(name):
    if name not in nets:
        ni = pcbnew.NETINFO_ITEM(b, name)
        b.Add(ni)
        nets[name] = ni
    return nets[name]

def fp(lib, name, ref, val, x, y, rot=0, padnets=None, silk=None):
    f = pcbnew.FootprintLoad(os.path.join(LIB, lib + ".pretty"), name)
    if f is None:
        raise SystemExit("footprint not found: %s:%s" % (lib, name))
    f.SetReference(ref); f.SetValue(val)
    b.Add(f)
    f.SetPosition(VECTOR2I(FromMM(x), FromMM(y)))
    f.SetOrientationDegrees(rot)
    f.Value().SetVisible(False)
    for p in f.Pads():
        n = (padnets or {}).get(p.GetNumber())
        if n:
            p.SetNet(net(n))
    return f

def text(s, x, y, size=1.0, rot=0, layer=pcbnew.F_SilkS):
    t = pcbnew.PCB_TEXT(b)
    t.SetText(s); t.SetPosition(VECTOR2I(FromMM(x), FromMM(y)))
    t.SetTextSize(VECTOR2I(FromMM(size), FromMM(size))); t.SetTextThickness(FromMM(size * 0.15))
    t.SetTextAngleDegrees(rot); t.SetLayer(layer)
    b.Add(t)
    return t

def line(x1, y1, x2, y2, layer=pcbnew.Edge_Cuts, w=0.1):
    s = pcbnew.PCB_SHAPE(b)
    s.SetShape(pcbnew.SHAPE_T_SEGMENT)
    s.SetStart(VECTOR2I(FromMM(x1), FromMM(y1))); s.SetEnd(VECTOR2I(FromMM(x2), FromMM(y2)))
    s.SetLayer(layer); s.SetWidth(FromMM(w))
    b.Add(s)

def rect(x1, y1, x2, y2, layer, w=0.15):
    line(x1, y1, x2, y1, layer, w); line(x2, y1, x2, y2, layer, w)
    line(x2, y2, x1, y2, layer, w); line(x1, y2, x1, y1, layer, w)

# ---------- outline ----------
rect(0, 0, W, H, pcbnew.Edge_Cuts, 0.1)

# ---------- ESP32-S3-DevKitC-1 (2 x 22 female headers) ----------
# Antenna end (pin 1) to the left. J3 (GND, TX, RX, 1, 2, 42 ...) is the upper row, J1 (3V3, 3V3, RST, 4 ...) the lower.
# Official board: rows 22.86 mm apart (Espressif DXF). Wide clones: 25.4 mm -> second J1 row "J1W".
ESP_X1, J3_Y = 16.0, 10.5
J1_Y, J1W_Y = J3_Y + 22.86, J3_Y + 25.40
J1 = ["3V3", "3V3", None, None if B_RS else "MIC_SCK", None if B_RS else "MIC_WS", "RS_DOUT" if B_RS else "MIC_SD", "AMP_BCLK", "AMP_LRC", "AMP_DIN", "AMP_SD",
      "LED_3V", "SDA", None, None, "SCL", "CC_CSN", "CC_MOSI", "CC_SCK", "CC_MISO", "CC_GDO0", "5V_ESP", "GND"]
J3 = ["GND", None, None, "BTN", "MUTE_SW", "IR_TX", "RADAR_OUT", "RADAR_TX", "RADAR_RX", None, None, None, None,
      None, None, None, "IR_RX", "CC_GDO2", "USB_DP", "USB_DN", "GND", "GND"]
# GPIO40 = ESP RX <- LD2410C TX (net RADAR_TX); GPIO39 = ESP TX -> LD2410C RX (net RADAR_RX)
pin = lambda lst: {str(i + 1): n for i, n in enumerate(lst) if n}
S22 = "PinSocket_1x22_P2.54mm_Vertical"
fp("Connector_PinSocket_2.54mm", S22, "J3", "ESP J3", ESP_X1, J3_Y, 90, pin(J3))
fp("Connector_PinSocket_2.54mm", S22, "J1", "ESP J1", ESP_X1, J1_Y, 90, pin(J1))
fp("Connector_PinSocket_2.54mm", S22, "J1W", "ESP J1 wide", ESP_X1, J1W_Y, 90, pin(J1))
ex0 = ESP_X1 - 3.19; ex1 = ex0 + 62.86
rect(ex0, J3_Y - 1.27, ex1, J1_Y + 1.27, pcbnew.F_SilkS, 0.12)
text("I2C", 74.3, 6.3, 0.9)
text("ESP32-S3 USB end", 72.3, J3_Y + 11.4, 0.8, 90)
text("ANTENNA", ex0 + 2.0, J3_Y + 11.4, 0.9, 90)
t_ = text("J1 = official ESP 22.86 mm / J1W = wide clone 25.4 mm: solder ONE row", ESP_X1 + 26.7, J1W_Y + 2.6, 0.8, 0, pcbnew.B_SilkS); t_.SetMirrored(True)
text("J1 / J1W: solder ONE (see back)", 43.0, J1W_Y + 2.4, 0.8)
text("3V3", ESP_X1, J1W_Y + 2.4, 0.8)
text("GND", ESP_X1, J3_Y + 2.3, 0.8, 0, pcbnew.F_SilkS)
XH = lambda n: "JST_XH_B%dB-XH-A_1x%02d_P2.50mm_Vertical" % (n, n)
def xh(ref, label, x, y, pins):
    """JST-XH vertical, pin 1 at x. Front silk: function name. Back silk: pin names (added at the end)."""
    fp("Connector_JST", XH(len(pins)), ref, label, x, y, 0, {str(i + 1): n for i, n in enumerate(pins)})
    f = b.FindFootprintByReference(ref); f.Reference().SetVisible(False)
    text(label, x + 2.5 * (len(pins) - 1) / 2, y + 4.75 if y < 20 else y - 3.9, 0.9)
PN = {"MIC_VDD": "V", "GND": "G", "MIC_SCK": "SCK", "MIC_WS": "WS", "MIC_SD": "SD", "RS_5V": "5V*", "AMP_BCLK": "BCLK", "AMP_LRC": "LRCK", "AMP_DIN": "DIN", "RS_DOUT": "RSDO", "3V3": "3V3", "+5V": "5V",
      "SDA": "SDA", "SCL": "SCL", "BTN": "IO1", "RING_DIN": "DIN", "RADAR_TX": "TX", "RADAR_RX": "RX",
      "RADAR_OUT": "OUT", "IR_RX": "OUT", "VBUS": "VBUS", "USB_DN": "D-", "USB_DP": "D+", "MUTE_SW": "IO2",
      "MUTE_LED_SW": "LS", "MUTE_LED_A": "LED+", "IR_K1": "K1", "IR_K2": "K2", "IR_K3": "K3"}

# ---------- top row (cables from the top face / left side) ----------
TY = 3.4
xh("J17", "RING", 5.5, TY, ["+5V", "GND", "RING_DIN"])
xh("J15", "GY-302", 16.5, TY, ["3V3", "GND", "SDA", "SCL"])
if B_RS:
    # ReSpeaker Lite (no XIAO) on its XIAO header pads: 5V, GND, I2S BCLK/LRCLK shared with the MAX98357A,
    # ESP data out -> ReSpeaker I2S DIN (also feeds the MAX98357A = echo-cancel reference), ReSpeaker DOUT -> GPIO6.
    # I2C (XMOS 0x42, codec 0x18) goes on the spare I2C header J16 (same bus as SHT40/GY-302).
    xh("J12", "RESPEAKER", 30.0, TY, ["RS_5V", "GND", "AMP_BCLK", "AMP_LRC", "AMP_DIN", "RS_DOUT"])
else:
    xh("J12", "MIC", 30.0, TY, ["MIC_VDD", "GND", "GND", "MIC_SCK", "MIC_WS", "MIC_SD"])   # pin 3 = L/R, tied to GND here
xh("J13", "BUTTON", 48.5, TY, ["BTN", "GND"])
# CC1101: 2x4 header, common green-module pinout (dupont jumpers, so any order works - follow the silk)
fp("Connector_PinHeader_2.54mm", "PinHeader_2x04_P2.54mm_Vertical", "J22", "CC1101", 57.5, 5.6, 90,
   {"1": "GND", "2": "3V3", "3": "CC_GDO0", "4": "CC_CSN", "5": "CC_SCK", "6": "CC_MOSI", "7": "CC_MISO", "8": "CC_GDO2"})
text("CC1101", 61.3, 8.3, 0.9)
fp("Connector_PinHeader_2.54mm", "PinHeader_1x04_P2.54mm_Vertical", "J16", "I2C spare", 70.5, 3.6, 90, {"1": "3V3", "2": "GND", "3": "SDA", "4": "SCL"})

# ---------- under the ESP (all parts low, <= 5 mm; unplug the ESP to reach them) ----------
R_H = "R_Axial_DIN0207_L6.3mm_D2.5mm_P7.62mm_Horizontal"
DISC = "C_Disc_D4.3mm_W1.9mm_P5.00mm"   # owner's 104 ceramics: 5.08 mm legs
fp("Package_DIP", "DIP-14_W7.62mm", "U1", "74AHCT125", 24.0, 24.5, 90,
   {"1": "GND", "2": "LED_3V", "3": "LED_5V", "4": "+5V", "5": "GND", "7": "GND",
    "9": "GND", "10": "+5V", "12": "GND", "13": "+5V", "14": "+5V"})
fp("Capacitor_THT", DISC, "C3", "100nF", 24.5, 13.9, 0, {"1": "+5V", "2": "GND"})
fp("Resistor_THT", R_H, "R4", "470", 24.0, 29.0, 0, {"1": "LED_5V", "2": "RING_DIN"})
fp("Resistor_THT", R_H, "R6", "10k", 43.0, 15.0, 0, {"1": "IR_B", "2": "GND"})
fp("Package_TO_SOT_THT", "TO-92_Inline_Wide", "Q1", "2N2222 E-B-C", 44.5, 21.0, 0, {"1": "GND", "2": "IR_B", "3": "IR_COL"})
fp("Resistor_THT", R_H, "R5", "470", 43.0, 25.5, 0, {"1": "IR_TX", "2": "IR_B"})
fp("Resistor_THT", R_H, "R3", "470", 43.0, 29.5, 0, {"1": "MUTE_LED_SW", "2": "MUTE_LED_A"})
fp("Resistor_THT", R_H, "R7", "33", 54.0, 15.0, 0, {"1": "IR_K1", "2": "IR_COL"})
fp("Resistor_THT", R_H, "R8", "33", 54.0, 19.0, 0, {"1": "IR_K2", "2": "IR_COL"})
fp("Resistor_THT", R_H, "R9", "33", 54.0, 23.0, 0, {"1": "IR_K3", "2": "IR_COL"})
fp("Resistor_THT", R_H, "R10", "10k", 54.0, 27.5, 0, {"1": "AMP_SD", "2": "GND"})   # amp stays off while booting
fp("Capacitor_THT", DISC, "C2", "100nF", 65.5, 18.5, 90, {"1": "3V3", "2": "GND"})
fp("Capacitor_THT", DISC, "C6", "100nF", 65.5, 26.0, 90, {"1": "3V3", "2": "GND"})
fp("Capacitor_THT", DISC, "C4", "100nF", 68.5, 30.0, 90, {"1": "3V3", "2": "GND"})

# ---------- power (bottom left) ----------
fp("Capacitor_THT", "CP_Radial_D8.0mm_P3.50mm", "C1", "1000uF 10V 8x12", 7.5, 44.5, 0, {"1": "+5V", "2": "GND"})
fp("Diode_THT", "D_DO-15_P12.70mm_Horizontal", "D1", "P6KE6.8CA", 17.0, 41.5, 0, {"1": "+5V", "2": "GND"})
fp("Diode_THT", "D_DO-41_SOD81_P10.16mm_Horizontal", "D2", "1N5819", 17.0, 46.5, 0, {"1": "5V_ESP", "2": "+5V"})
fp("Fuse", "Fuse_Bourns_MF-RG300", "F1", "PTC GF300", 34.0, 41.5, 0, {"1": "VBUS", "2": "+5V"})
text("band -> ESP", 23.0, 49.4, 0.8)

# ---------- MAX98357A: 7-pin socket, breakout lies DOWNWARDS over the empty area (LRC at the right) ----------
fp("Connector_PinSocket_2.54mm", "PinSocket_1x07_P2.54mm_Vertical", "J21", "MAX98357A", 81.5, 41.0, 270,
   {"1": "AMP_LRC", "2": "AMP_BCLK", "3": "AMP_DIN", "5": "AMP_SD", "6": "GND", "7": "+5V"})
rect(64.0, 39.7, 82.8, 59.0, pcbnew.F_SilkS, 0.12)
text("MAX98357A board lies here", 73.4, 50.0, 0.8)
text("LRC at the right", 73.4, 52.0, 0.8)
fp("Capacitor_THT", "CP_Radial_D8.0mm_P3.50mm", "C5", "470uF 16V 8x12", 56.0, 44.0, 0, {"1": "+5V", "2": "GND"})

# ---------- bottom rows ----------
B2, B1 = 55.0, 65.8
xh("J19", "IR LEDS", 5.5, B2, ["+5V", "IR_K1", "IR_K2", "IR_K3"])
xh("J14", "SHT40", 5.5, B1, ["3V3", "GND", "SDA", "SCL"])
xh("J20", "IR RX", 19.0, B1, ["IR_RX", "GND", "3V3"])
xh("J10", "USB-C", 33.0, B1, ["VBUS", "GND", "USB_DN", "USB_DP"])
xh("J18", "RADAR", 46.5, B1, ["+5V", "GND", "RADAR_TX", "RADAR_RX", "RADAR_OUT"])
if B_RS:
    xh("J11", "MUTE", 63.0, B1, ["+5V", "RS_5V", "MUTE_LED_SW", "MUTE_LED_A", "MUTE_SW", "GND"])
else:
    xh("J11", "MUTE", 63.0, B1, ["3V3", "MIC_VDD", "MUTE_LED_SW", "MUTE_LED_A", "MUTE_SW", "GND"])
text("CERN-OHL-S-2.0", 27.0, 52.6, 1.0)
text("VOICE CUBE", 27.0, 54.6, 1.2)
text("carrier v1 %s - %s" % (("B", "ReSpeaker") if B_RS else ("A", "INMP441")), 27.0, 56.7, 0.9)
text("2026-12  parts face the back wall", 27.0, 58.5, 0.8)

# back silk: pin name next to every connector pin (read it when making the pigtails)
SHORT = dict(PN)
SHORT.update({"AMP_SD": "SD", "MUTE_LED_A": "L+", "MUTE_LED_SW": "LS", "CC_GDO0": "G0", "CC_GDO2": "G2",
              "CC_CSN": "CS", "CC_SCK": "SCK", "CC_MOSI": "MOSI", "CC_MISO": "MISO", "AMP_VIN": "VIN"})
for f in b.GetFootprints():
    r = f.GetReference()
    if not r.startswith("J") or r in ("J1", "J1W", "J3"):
        continue
    ys = [pcbnew.ToMM(p.GetPosition().y) for p in f.Pads()]
    ymid = (min(ys) + max(ys)) / 2
    for p in f.Pads():
        n = p.GetNetname()
        if not n:
            continue
        px, py = pcbnew.ToMM(p.GetPosition().x), pcbnew.ToMM(p.GetPosition().y)
        nm = SHORT.get(n, n)[:4]
        if B_RS and r == "J12":   # ReSpeaker pad names are from the host side: (dout) = host out, (din) = host in
            nm = {"AMP_DIN": "dout", "RS_DOUT": "din"}.get(n, nm)
        if r == "J22" and py < 4.5:       # upper row of the CC1101 header: short names, close to the edge
            nm = {"3V3": "3V", "CC_CSN": "CS", "CC_MOSI": "MO", "CC_GDO2": "G2"}.get(n, nm[:2])
        off = 1.4 + 0.4 * len(nm)
        if max(ys) - min(ys) > 1:            # 2-row header: label away from the other row
            sign = 1 if py > ymid else -1
        else:                                # single row: top area labels below, everything else above
            sign = 1 if (py < 20 or r == "J21") else -1
        t = text(nm, px, py + sign * off, 0.8, 90, pcbnew.B_SilkS)
        t.SetMirrored(True)
# power-return ground pads: solid to both planes (no thermal spokes) - USB-C in, bulk caps, TVS, amp
for ref, pn in [("J10", "2"), ("C1", "2"), ("C5", "2"), ("D1", "2"), ("J21", "6"), ("J17", "2"), ("J12", "2"), ("J19", "1")]:
    for p_ in b.FindFootprintByReference(ref).Pads():
        if p_.GetNumber() == pn:
            p_.SetLocalZoneConnection(pcbnew.ZONE_CONNECTION_FULL)
# JLCPCB serial number ("2D barcode - Number only - Specify Position"): solid 2 x 10 mm silk block on the back,
# with a no-track/no-via zone around it on B.Cu so it sits on plain ground pour
SN_X, SN_Y = 40.0, 57.0
blk = pcbnew.PCB_SHAPE(b); blk.SetShape(pcbnew.SHAPE_T_RECT); blk.SetFilled(True); blk.SetWidth(0)
blk.SetStart(VECTOR2I(FromMM(SN_X), FromMM(SN_Y))); blk.SetEnd(VECTOR2I(FromMM(SN_X + 10), FromMM(SN_Y + 2)))
blk.SetLayer(pcbnew.B_SilkS); b.Add(blk)
k = pcbnew.ZONE(b); k.SetIsRuleArea(True); k.SetDoNotAllowTracks(True); k.SetDoNotAllowVias(True)
k.SetDoNotAllowCopperPour(False); k.SetDoNotAllowPads(False); k.SetDoNotAllowFootprints(False)
ls_ = pcbnew.LSET(); ls_.AddLayer(pcbnew.B_Cu); k.SetLayerSet(ls_); k.SetZoneName("serial")
o = k.Outline(); o.NewOutline()
for x, y in [(SN_X - 1.5, SN_Y - 1.5), (SN_X + 11.5, SN_Y - 1.5), (SN_X + 11.5, SN_Y + 3.5), (SN_X - 1.5, SN_Y + 3.5)]:
    o.Append(FromMM(x), FromMM(y))
b.Add(k)
# keep tracks out of the rail slots (left/right 2.2 mm) and off the top/bottom edge
for (x0, y0, x1, y1) in [(0, 0, 2.2, H), (W - 2.2, 0, W, H), (0, 0, W, 0.7), (0, H - 0.7, W, H)]:
    k = pcbnew.ZONE(b); k.SetIsRuleArea(True); k.SetDoNotAllowTracks(True); k.SetDoNotAllowVias(True)
    k.SetDoNotAllowCopperPour(False); k.SetDoNotAllowPads(False); k.SetDoNotAllowFootprints(False)
    k.SetLayerSet(pcbnew.LSET.AllCuMask()); k.SetZoneName("edge")
    o = k.Outline(); o.NewOutline()
    for x, y in [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]:
        o.Append(FromMM(x), FromMM(y))
    b.Add(k)
# print the value next to the reference on the silk (R6 10k, D1 P6KE6.8CA ...), so nobody mixes parts up
for f in b.GetFootprints():
    r = f.GetReference()
    if r[0] in "RCDFQU" and not r.startswith("J"):
        rt = f.Reference()
        rt.SetText(r + " " + f.GetValue().split(" max")[0])
        rt.SetTextSize(VECTOR2I(FromMM(0.8), FromMM(0.8))); rt.SetTextThickness(FromMM(0.12))
b.Save(OUT)
print("saved", OUT, "footprints", len(b.GetFootprints()), "nets", len(nets))
