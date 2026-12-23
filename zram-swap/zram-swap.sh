#!/bin/sh
# Boot hook: compressed swap in RAM (zram) before LG's flash swap, and gentler swapping.
#   zram 1 GiB lz4, swap priority 10 (flash f2io stays at -2 as overflow)
#   vm.swappiness 20 (LG: 100), vm.page-cluster 0 (LG: 3; no read-ahead for zram)
# Undo now: swapoff /dev/zram0; echo 1 > /sys/block/zram0/reset; echo 100 > /proc/sys/vm/swappiness; echo 3 > /proc/sys/vm/page-cluster
# Undo for good: also remove /var/lib/webosbrew/init.d/70-zram-swap
LOG=/var/lib/zram-swap/boot.log
Z=/sys/block/zram0
mkdir -p /var/lib/zram-swap

tune() {
  echo 20 > /proc/sys/vm/swappiness
  echo 0 > /proc/sys/vm/page-cluster
}

if ! grep -q '^/dev/zram0 ' /proc/swaps; then
  if [ -e $Z ]; then
    echo lz4 > $Z/comp_algorithm 2>/dev/null
    echo 4 > $Z/max_comp_streams 2>/dev/null
    echo 1024M > $Z/disksize && mkswap /dev/zram0 >/dev/null && swapon -p 10 /dev/zram0 \
      && echo "$(date -u +%FT%TZ) zram on" >> $LOG \
      || echo "$(date -u +%FT%TZ) zram setup failed" >> $LOG
  fi
fi
tune
# LG's boot sequence may set these again later; reapply after it settles.
( sleep 120; tune; echo "$(date -u +%FT%TZ) tuned swappiness=$(cat /proc/sys/vm/swappiness) page-cluster=$(cat /proc/sys/vm/page-cluster)" >> $LOG ) </dev/null >/dev/null 2>&1 &
exit 0
