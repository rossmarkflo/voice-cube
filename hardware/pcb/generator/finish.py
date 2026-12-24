# import the Freerouting result, add antenna keep-out + GND planes, fill, save
import pcbnew, sys
from pcbnew import FromMM
src, ses, out = sys.argv[1], sys.argv[2], sys.argv[3]
b = pcbnew.LoadBoard(src)
print("SES import:", pcbnew.ImportSpecctraSES(b, ses))
za = pcbnew.ZONE(b)
za.SetIsRuleArea(True); za.SetDoNotAllowCopperPour(True); za.SetDoNotAllowTracks(False)
za.SetDoNotAllowVias(False); za.SetDoNotAllowPads(False); za.SetDoNotAllowFootprints(False)
za.SetLayerSet(pcbnew.LSET.AllCuMask()); za.SetZoneName("antenna")
ol = za.Outline(); ol.NewOutline()
for x, y in [(0, 8.5), (20.5, 8.5), (20.5, 38), (0, 38)]:
    ol.Append(FromMM(x), FromMM(y))
b.Add(za)
gnd = b.FindNet("GND")
for layer in (pcbnew.F_Cu, pcbnew.B_Cu):
    z = pcbnew.ZONE(b)
    z.SetLayer(layer); z.SetNet(gnd); z.SetZoneName("GND")
    z.SetLocalClearance(FromMM(0.3)); z.SetMinThickness(FromMM(0.25))
    z.SetPadConnection(pcbnew.ZONE_CONNECTION_THERMAL)
    z.SetThermalReliefGap(FromMM(0.3)); z.SetThermalReliefSpokeWidth(FromMM(0.6)); z.SetIslandRemovalMode(pcbnew.ISLAND_REMOVAL_MODE_ALWAYS)
    o = z.Outline(); o.NewOutline()
    for x, y in [(0.4, 0.4), (89.6, 0.4), (89.6, 69.6), (0.4, 69.6)]:
        o.Append(FromMM(x), FromMM(y))
    b.Add(z)
pcbnew.ZONE_FILLER(b).Fill(b.Zones())
b.Save(out)
print("saved", out, "tracks", len(b.GetTracks()))
