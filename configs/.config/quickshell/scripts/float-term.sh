#!/bin/sh
# Open a command in a floating kitty window of the given size.
#   float-term.sh WIDTH HEIGHT command [args...]
# Hyprland's config is Lua, so `hyprctl dispatch` takes a Lua expression.
w=$1 h=$2
shift 2
cmd=$(printf '%s' "kitty -e $*" | sed 's/\\/\\\\/g; s/"/\\"/g')
hyprctl dispatch "hl.dsp.exec_cmd(\"$cmd\", { float = true, size = \"$w $h\" })" >/dev/null
