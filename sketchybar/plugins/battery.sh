#!/usr/bin/env sh
# macOS-style battery: outline, fill to the charge level, percentage cut out of the fill.
# Drawn with ImageMagick at 2x (68x30 px); sketchybar shows it at half scale.

BATT=$(pmset -g batt)
PCT=$(echo "$BATT" | grep -Eo '[0-9]+%' | tr -d '%')
[ -z "$PCT" ] && exit 0   # no battery (desktop Mac)

# "; charging;" not "charging": "discharging" contains it.
case "$BATT" in
  *"; charging;"*|*"; charged;"*|*"AC Power"*) STATE=charging; FILL='#30d158' ;;   # green
  *) if [ "$PCT" -lt 20 ]; then STATE=low; FILL='#ff453a'; else STATE=normal; FILL=white; fi ;;
esac

# One file per level and state: sketchybar caches images by path, and this skips redrawing.
IMG="${TMPDIR:-/tmp}/sketchybar-battery-$PCT-$STATE.png"
if [ ! -f "$IMG" ]; then
  FONT=/Library/Fonts/SF-Pro-Text-Bold.otf
  [ -f "$FONT" ] || FONT=Helvetica-Bold
  FX=$((4 + 54 * PCT / 100))   # fill right edge; the inner area is x 4..58
  magick -size 68x30 xc:none \
    -fill none -stroke '#ffffff80' -strokewidth 2 -draw 'roundrectangle 1,1 61,28 9,9' \
    -stroke none -fill '#ffffff80' -draw 'roundrectangle 63,10 66,19 1,1' \
    \( -size 68x30 xc:none -fill "$FILL" -draw "roundrectangle 4,4 $FX,25 5,5" \) \
    \( -size 62x30 xc:none -font "$FONT" -pointsize 21 -fill white -gravity center -annotate +0+0 "$PCT" \
       -background none -gravity west -extent 68x30 \) \
    \( -clone 1 -clone 2 -compose DstOut -composite \) \
    \( -clone 2 -clone 1 -compose DstOut -composite \) \
    -delete 1,2 -background none -compose Over -flatten "$IMG"
fi

sketchybar --set "$NAME" icon.background.image="$IMG"
