#!/bin/sh
# usage: ./run.sh <python script> [args]   (runs inside KiCad 9 container, /work = this folder)
exec docker run --rm -e PUBLIC -u $(id -u):$(id -g) -e HOME=/tmp -v "$PWD":/work -w /work kicad/kicad:9.0 "$@"
