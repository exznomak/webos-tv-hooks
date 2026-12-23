#!/bin/sh
# Ask the TV to route a soundbar or receiver to one of the HDMI-CEC devices plugged into it. Same as
# picking the device in the TV's input list, for when the device's own <Active Source> is ignored.
#   sh route.sh [device name] [input app]     default: OSMC com.webos.app.hdmi3
# Does nothing unless that input is on screen, so it never interrupts another app.
# Exit: 0 sent, 2 another app or input is on screen, 3 device not listed, 4 luna call failed.
NAME=${1:-OSMC}
APP=${2:-com.webos.app.hdmi3}

app=$(luna-send -n 1 luna://com.webos.applicationManager/getForegroundAppInfo '{}' </dev/null |
      sed -n 's/.*"appId":"\([^"]*\)".*/\1/p')
if [ "$app" != "$APP" ]; then
    echo "skip: foreground is '$app'"
    exit 2
fi

# The uniqueId changes when devices re-register, so look it up by name each time.
id=$(luna-send -n 1 -f luna://com.webos.service.eim/getAllInputStatus '{}' </dev/null | awk -v want="$NAME" '
    /[{]/ { id = ""; name = "" }
    /"uniqueId"/ { v = $0; gsub(/[^0-9]/, "", v); id = v }
    /"osdName"/ { v = $0; sub(/.*"osdName": *"/, "", v); sub(/".*/, "", v); name = v }
    id != "" && name == want { print id; exit }')
if [ -z "$id" ]; then
    echo "skip: no SIMPLINK device named $NAME"
    exit 3
fi

out=$(luna-send -n 1 luna://com.webos.service.eim/cec/setCECUniqueId "{\"uniqueId\":$id}" </dev/null)
case "$out" in
    *'"returnValue":true'*) echo "routed: uniqueId $id"; exit 0 ;;
    *) echo "failed: $out"; exit 4 ;;
esac
