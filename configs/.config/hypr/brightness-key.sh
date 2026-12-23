#!/bin/bash
# One press of a brightness key: brightness-key.sh + | -
#
# The laptop's firmware sends a held brightness key as separate taps, the second
# after about 520 ms and the rest 260 ms apart, too slow to cross the range in 5%
# steps. Taps arriving at that pace count as a hold, and the step grows to 15%.
# Taps closer together or further apart move 5% each.

dir=$1
[[ $dir == [+-] ]] || { echo "usage: ${0##*/} + | -" >&2; exit 2; }

state=${XDG_RUNTIME_DIR:-/tmp}/brightness-key
now=$(( ${EPOCHREALTIME//[.,]/} / 1000 ))
last=0 last_dir= step=5
[[ -r $state ]] && read -r last last_dir step < "$state"

gap=$(( now - last ))
if [[ $dir == "$last_dir" ]] && (( gap >= 200 && gap <= 350 )); then
	step=$(( step < 15 ? step + 5 : 15 ))
else
	step=5
fi
echo "$now $dir $step" > "$state"

exec brightnessctl -q -n2 set "$step%$dir"
