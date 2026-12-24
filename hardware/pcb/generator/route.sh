#!/bin/sh
# Route one board with Freerouting in a locked-down container:
# no network, read-only root, no capabilities, user nobody, only a scratch copy of the DSN is visible.
# usage: ./route.sh out/carrier_A.dsn out/carrier_A.ses
set -e
JAR="$(cd "$(dirname "$0")" && pwd)/tools/freerouting-2.6.0.jar"   # sha256 a2929fe3...5729 (GitHub release digest)
SB=$(mktemp -d /tmp/frsandbox.XXXXXX); chmod 777 "$SB"; cp "$1" "$SB/in.dsn"
docker run --rm --network none --read-only --tmpfs /tmp:size=512m --cap-drop ALL \
  --security-opt no-new-privileges --pids-limit 512 --memory 2g --cpus 2 -u 65534:65534 -e HOME=/tmp \
  -v "$JAR":/app/fr.jar:ro -v "$SB":/w -w /w eclipse-temurin:25-jre \
  java -Djava.awt.headless=true -Duser.home=/tmp -jar /app/fr.jar -de in.dsn -do out.ses -mp 30 \
  --gui.enabled=false --usage_and_diagnostic_data.disable_analytics=true 2>&1 | grep -E "unrouted|  - |Net '|saved output" | tail -12
cp "$SB/out.ses" "$2"; rm -rf "$SB"
