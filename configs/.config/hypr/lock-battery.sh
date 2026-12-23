#!/bin/sh
# Battery icon and level for hyprlock.conf. Prints nothing without a battery.
for bat in /sys/class/power_supply/BAT*; do
	[ -r "$bat/capacity" ] || continue
	level=$(cat "$bat/capacity")
	case $(cat "$bat/status") in
		Charging) icon=󰂄 ;;
		*) if [ "$level" -le 15 ]; then icon=󰂃; else icon=󰁹; fi ;;
	esac
	echo "$icon $level%"
	break
done
