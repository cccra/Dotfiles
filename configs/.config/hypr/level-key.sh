#!/bin/bash
# One press of a volume or brightness key: level-key.sh volume | brightness + | - [step] [held]
#
# The step is in percent, and 5 without one. The bar shows a level when it changes. A press
# at the end of the range changes nothing, so this tells the bar about it, and whether it is a
# new press or one that is still held.
#
# The laptop's firmware sends a held brightness key as separate taps, the second
# after about 520 ms and the rest 260 ms apart, too slow to cross the range in 5%
# steps. Taps arriving at that pace count as a hold, and the step grows to 15%.
# Taps closer together or further apart move by the step that was asked for.

kind=$1 dir=$2 step=${3:-5} held=${4:+true}
[[ $kind == @(volume|brightness) && $dir == [+-] ]] || {
	echo "usage: ${0##*/} volume | brightness + | - [step] [held]" >&2
	exit 2
}

if [[ $kind == volume ]]; then
	sink=@DEFAULT_AUDIO_SINK@
	read -r _ level _ < <(wpctl get-volume "$sink") || exit 1
	level=$(( 10#${level//[.,]/} )) lowest=0 highest=100        # it has two decimals
	limit=()
	[[ $dir == + ]] && limit=(-l 1)
	wpctl set-volume "${limit[@]}" "$sink" "$step%$dir"
else
	state=${XDG_RUNTIME_DIR:-/tmp}/brightness-key
	now=$(( ${EPOCHREALTIME//[.,]/} / 1000 ))
	last=0 last_dir= last_step=$step last_held=
	[[ -r $state ]] && read -r last last_dir last_step last_held < "$state"

	gap=$(( now - last ))
	if [[ $dir == "$last_dir" ]] && (( gap >= 200 && gap <= 350 )); then
		step=$(( last_step < 15 ? last_step + 5 : 15 )) held=true
	elif [[ $dir == "$last_dir" && -z $last_held ]] && (( gap >= 490 && gap <= 550 )); then
		held=true
	fi
	echo "$now $dir $step $held" > "$state"

	lowest=2                       # at 0 the screen would be black
	IFS=, read -r _ _ level _ highest < <(brightnessctl -m) || exit 1
	brightnessctl -q -n$lowest set "$step%$dir"
fi

if [[ $dir == + ]] && (( level >= highest )); then
	qs ipc call levels push "$kind" 1 "${held:-false}"
elif [[ $dir == - ]] && (( level <= lowest )); then
	qs ipc call levels push "$kind" -1 "${held:-false}"
fi >/dev/null 2>&1
