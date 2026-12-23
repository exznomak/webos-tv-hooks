#!/bin/sh
# Undo snappy now and on future boots. Run as root.
D=/var/lib/snappy
touch $D/disabled
rm -f /var/lib/webosbrew/init.d/66-snappy
while read -r b; do umount "$b" 2>/dev/null; done < $D/binaries.list
while read -r u; do systemctl start "$u"; done < $D/units.list
echo "undone; boot hook removed (re-enable: rm $D/disabled; ln -s $D/apply.sh /var/lib/webosbrew/init.d/66-snappy)"
