#!/bin/sh
# Boot hook: keep unused LG voice/telemetry services off. Undo: sh /var/lib/snappy/undo.sh
D=/var/lib/snappy
[ -e $D/disabled ] && exit 0
pass() {
  while read -r u; do systemctl stop "$u" 2>/dev/null; done < $D/units.list
  while read -r b; do
    [ -e "$b" ] || continue
    mount | grep -q " on $b " || mount --bind /dev/null "$b"
    killall "$(basename "$b")" 2>/dev/null
  done < $D/binaries.list
  echo "$(date -u +%FT%TZ) pass $1" >> $D/boot.log
}
(
  sleep 20; pass early
  sleep 120; pass late
) </dev/null >/dev/null 2>&1 &
exit 0
