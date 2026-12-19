#!/bin/sh
# Quick toggles shared by Waybar and Quickshell.
#   toggle.sh <nightlight|dnd|bluetooth>          print Waybar JSON for the current state
#   toggle.sh <nightlight|dnd|bluetooth> toggle   flip it, then signal Waybar to redraw
#   toggle.sh <name> state                        print just "on" or "off"
# Waybar signals: nightlight 9, dnd 10, bluetooth 11.

name=$1 action=${2:-show}

state() {
	case $name in
		nightlight) pidof -q hyprsunset && echo on || echo off ;;
		dnd) [ "$(dunstctl is-paused)" = true ] && echo on || echo off ;;
		bluetooth) bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' && echo on || echo off ;;
	esac
}

flip() {
	case $name in
		nightlight)
			if pidof -q hyprsunset; then killall hyprsunset
			else setsid -f hyprsunset >/dev/null 2>&1; sleep 0.2; fi
			pkill -RTMIN+9 waybar ;;
		dnd)
			dunstctl set-paused toggle
			pkill -RTMIN+10 waybar ;;
		bluetooth)
			# The ThinkPad soft-blocks the radio via rfkill; the adapter only
			# exists once unblocked, so unblock and wait for it before powering on.
			if [ "$(state)" = on ]; then
				bluetoothctl power off >/dev/null; rfkill block bluetooth
			else
				rfkill unblock bluetooth
				for _ in 1 2 3 4 5 6 7 8 9 10; do bluetoothctl show >/dev/null 2>&1 && break; sleep 0.3; done
				bluetoothctl power on >/dev/null
			fi
			pkill -RTMIN+11 waybar ;;
	esac
}

case $action in
	toggle) flip ;;
	state) state ;;
	show)
		s=$(state)
		case $name in
			nightlight) on="󰖔" off="󰖙" label="Night light (hyprsunset)" ;;
			dnd) on="󰂛" off="󰂚" label="Do not disturb" ;;
			bluetooth) on="󰂯" off="󰂲" label="Bluetooth"
				n=0; [ "$s" = on ] && n=$(bluetoothctl devices Connected 2>/dev/null | grep -c "^Device")
				[ "$n" -gt 0 ] && on="󰂱 $n" && s=connected ;;
		esac
		[ "$s" != off ] && icon=$on || icon=$off
		printf '{"text":"%s","class":"%s","tooltip":"%s: %s"}\n' "$icon" "$s" "$label" "$s" ;;
esac
