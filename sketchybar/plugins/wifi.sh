#!/usr/bin/env sh
# WiFi icon: on or off. macOS redacts the network name, so only the state shows.

DEV=$(networksetup -listallhardwareports | awk '/Wi-Fi/{getline; print $2}')
if ifconfig "$DEV" 2>/dev/null | grep -q 'status: active'; then
  sketchybar --set "$NAME" icon=􀙇 icon.color=0xffffffff
else
  sketchybar --set "$NAME" icon=􀙈 icon.color=0x80ffffff
fi
