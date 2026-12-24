#!/bin/sh
# Fab files for one finished board: Gerbers + drill zipped for JLCPCB/PCBWay, plus front/back renders.
# usage: ./export.sh A   (needs out/carrier_A.kicad_pcb with routes + zones)
set -e
V=$1; B=${BOARD:-out/carrier_$V.kicad_pcb}; G=out/gerber_${SUFFIX:-}$V; FAB=${FAB:-fab}
rm -rf "$G"; mkdir -p "$G" "$FAB"
./run.sh kicad-cli pcb export gerbers -l F.Cu,B.Cu,F.Paste,B.Paste,F.Silkscreen,B.Silkscreen,F.Mask,B.Mask,Edge.Cuts --subtract-soldermask -o "$G/" "$B" >/dev/null
./run.sh kicad-cli pcb export drill --format excellon --excellon-units mm -o "$G/" "$B" >/dev/null
(cd "$G" && rm -f ../../$FAB/voice-cube-carrier-$V-gerbers.zip && zip -q ../../$FAB/voice-cube-carrier-$V-gerbers.zip *)
./run.sh kicad-cli pcb render --side top --width 2000 --height 1600 --quality high -o $FAB/carrier_${V}_front.png "$B" >/dev/null 2>&1
./run.sh kicad-cli pcb render --side bottom --width 2000 --height 1600 --quality high -o $FAB/carrier_${V}_back.png "$B" >/dev/null 2>&1
ls -la $FAB | grep "_$V\|-$V-"
