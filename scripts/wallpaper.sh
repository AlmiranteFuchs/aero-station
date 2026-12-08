#!/usr/bin/env bash
# aero-station · wallpaper.sh - troca wallpaper + lock screen de uma vez
# uso: wallpaper.sh [arquivo]   (sem args = picker via wofi)
set -u

DIR="$HOME/Pictures/wallpapers"
CONF="$HOME/.config/hypr/hyprpaper.conf"

if [ $# -ge 1 ]; then
  PICK="$1"
else
  PICK=$(ls "$DIR" | wofi --dmenu -p "wallpaper") || exit 1
fi
FULL="$DIR/$PICK"
[ -f "$FULL" ] || { echo "nao achei $FULL"; exit 1; }

sed -i -e "s|^preload = .*|preload = $FULL|" \
       -e "s|^wallpaper = .*|wallpaper = ,$FULL|" "$CONF"

# hyprlock usa o mesmo wallpaper
LOCKCONF="$HOME/.config/hypr/hyprlock.conf"
[ -f "$LOCKCONF" ] && sed -i -e "s|path = .*|path = $FULL|" "$LOCKCONF"

killall hyprpaper 2>/dev/null; hyprpaper & disown
echo "ok → $PICK"
