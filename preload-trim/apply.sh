#!/bin/sh
# Boot hook: stop LG from keeping unused apps resident in RAM. LG resets this policy at boot and after
# a Quick Start+ wake, so it is applied again each time. Trimmed apps still open, only with a cold start.
# After each pass it also closes trimmed apps that LG already started, unless one is on screen.
# Edit APPS to match what you do not use. YouTube, Home and most inputs are not in the list.
# Run by hand:   sh /var/lib/preload-trim/apply.sh now
# Start watcher: sh /var/lib/preload-trim/apply.sh watch   (boot does this itself)
# Skip at boot:  touch /var/lib/preload-trim/disabled      (also pauses the watcher)
# Undo:          sh /var/lib/preload-trim/apply.sh undo ; rm /var/lib/webosbrew/init.d/68-preload-trim
D=/var/lib/preload-trim
APPS="amazon com.webos.app.browser com.webos.app.voice com.webos.app.lgchannels vudu com.webos.app.miracast netflix airplay com.webos.app.livetv com.webos.app.hdmi1"
# Closed in the background, but has no preload policy
CLOSE_ONLY="amazon.alexapr"
# Preload is turned off, but never closed: closing AirPlay makes the TV relaunch Home.
NO_CLOSE="airplay"
PIDFILE=/tmp/preload-trim-watch.pid
WAKELOG=/var/log/initctl.log
SAM=luna://com.webos.applicationManager
set_all() { # $1 = true|false
  ok=0; fail=0
  for a in $APPS; do
    r=$(luna-send -n 1 luna://com.webos.service.preloadmanager/setPreloadPolicy "{\"application\":{\"id\":\"$a\",\"isEnabled\":$1}}" </dev/null 2>&1)
    case "$r" in *"\"returnValue\":true"*) ok=$((ok+1)) ;; *) fail=$((fail+1)) ;; esac
  done
  echo "$(date -u +%FT%TZ) $2 isEnabled=$1 ok=$ok fail=$fail" >> $D/boot.log
  [ $fail -eq 0 ]
}
close_bg() { # close trimmed apps running in the background; never the one on screen
  fg=$(luna-send -n 1 $SAM/getForegroundAppInfo '{}' </dev/null 2>/dev/null | sed -n 's/.*"appId":"\([^"]*\)".*/\1/p')
  run=$(luna-send -n 1 $SAM/running '{}' </dev/null 2>/dev/null)
  closed=""
  for a in $APPS $CLOSE_ONLY; do
    [ "$a" = "$fg" ] && continue
    case " $NO_CLOSE " in *" $a "*) continue ;; esac
    case "$run" in *"\"id\":\"$a\""*)
      r=$(luna-send -n 1 $SAM/closeByAppId "{\"id\":\"$a\"}" </dev/null 2>&1)
      case "$r" in *'"returnValue":true'*) closed="$closed $a" ;; *) closed="$closed $a(failed)" ;; esac ;;
    esac
  done
  [ -n "$closed" ] && echo "$(date -u +%FT%TZ) $1 closed:$closed" >> $D/boot.log
  return 0
}
pass() { # $1 = label; returns the set_all result
  set_all false "$1"; rc=$?
  close_bg "$1"
  return $rc
}
wakes() { grep -c 'TOUCH : instant-boot-done' $WAKELOG 2>/dev/null; }
watch_loop() { # one instance only; reapplies 60 s and 4 min after each wake
  old=$(cat $PIDFILE 2>/dev/null)
  [ -n "$old" ] && [ -d /proc/$old ] && grep -q preload-trim /proc/$old/cmdline 2>/dev/null && exit 0
  echo $$ > $PIDFILE
  last=$(wakes)
  while :; do
    sleep 30
    n=$(wakes)
    [ "$n" = "$last" ] && continue
    last=$n
    [ -e $D/disabled ] && continue
    sleep 60; pass wake-early || { sleep 60; pass wake-retry; }
    sleep 180; pass wake-late
  done
}
case "${1:-boot}" in
  now)  pass manual ;;
  early) [ -e $D/disabled ] || pass boot-20s ;;
  undo) set_all true undo; kill "$(cat $PIDFILE 2>/dev/null)" 2>/dev/null; rm -f $PIDFILE ;;
  watch-loop) watch_loop ;;
  watch) setsid sh $D/apply.sh watch-loop </dev/null >/dev/null 2>&1 & ;;
  boot)
    [ -e $D/disabled ] && exit 0
    ( sleep 60; pass early || { sleep 60; pass retry; }
      sleep 180; pass late ) </dev/null >/dev/null 2>&1 &
    setsid sh $D/apply.sh watch-loop </dev/null >/dev/null 2>&1 &
    ;;
esac
exit 0
