#!/bin/sh
# Open a command in a floating kitty window of the given size.
#   float-term.sh WIDTH HEIGHT command [args...]
# The window has the class kitty-<command>, by which the bar picks its icon.
# Hyprland's config is Lua, so `hyprctl dispatch` takes a Lua expression.
w=$1 h=$2
shift 2
cmd=$(printf '%s' "kitty --app-id kitty-${1##*/} -e $*" | sed 's/\\/\\\\/g; s/"/\\"/g')
hyprctl dispatch "hl.dsp.exec_cmd(\"$cmd\", { float = true, size = \"$w $h\" })" >/dev/null
