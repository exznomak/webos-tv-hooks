#!/bin/sh
# Boot hook: keep Amazon Alexa off. It is a read-only system app that LG's voice
# framework starts as a voice assistant, so it can't be deleted or kept closed. This bind-mounts an
# empty folder over its two app folders so it can't load, then closes the running copy.
# Installed as /var/lib/block-alexa/block.sh, linked from /var/lib/webosbrew/init.d/74-block-alexa
# Skip at boot:  touch /var/lib/block-alexa/disabled
# Undo now:      umount /usr/palm/applications/amazon.alexapr /usr/palm/applications/amazon.alexa.view
# Undo for good: also rm /var/lib/webosbrew/init.d/74-block-alexa, then restart the TV
D=/var/lib/block-alexa
LOG=$D/boot.log
[ -f $D/disabled ] && exit 0
mkdir -p $D/empty
for a in amazon.alexapr amazon.alexa.view; do
  p=/usr/palm/applications/$a
  [ -d "$p" ] || continue
  if grep -q " $p " /proc/mounts; then continue; fi
  if mount --bind $D/empty "$p"; then
    echo "$(date -u +%FT%TZ) hidden $a" >> $LOG
  else
    echo "$(date -u +%FT%TZ) FAILED to hide $a" >> $LOG
  fi
done
r=$(luna-send -n 1 luna://com.webos.applicationManager/closeByAppId '{"id":"amazon.alexapr"}' </dev/null 2>&1)
case "$r" in *'"returnValue":true'*) echo "$(date -u +%FT%TZ) closed running alexapr" >> $LOG ;; esac
exit 0
