#!/bin/sh
# Region screenshot: saved to ~/pix/screenshots and copied to the clipboard.
#   screenshot.sh          select a region
#   screenshot.sh full     whole focused monitor

dir="$HOME/pix/screenshots"
mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d_%H%M%S).png"

if [ "$1" = full ]; then
	mon=$(hyprctl activeworkspace -j | jq -r .monitor)
	grim -o "$mon" "$file" || exit 1
else
	geom=$(slurp) || exit 1
	grim -g "$geom" "$file" || exit 1
fi

wl-copy < "$file"
notify-send -i "$file" "Screenshot" "Saved to ${file#"$HOME"/} and copied"
