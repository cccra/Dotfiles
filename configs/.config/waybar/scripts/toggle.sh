#!/bin/sh
# Quick toggles shared by Waybar and Quickshell.
#   toggle.sh <nightlight|dnd|bluetooth>          print Waybar JSON for the current state
#   toggle.sh <nightlight|dnd|bluetooth> toggle   flip it, then signal Waybar to redraw
#   toggle.sh <name> state                        print just "on" or "off"
# Waybar signals: nightlight 9, dnd 10, bluetooth 11.

name=$1 action=${2:-show}

# Night light is "on" when the screen is warm, whichever way it got there: the
# button or hyprsunset's 21:00 profile. The button sets the same temperature and
# gamma as that profile (~/.config/hypr/hyprsunset.conf), and the next profile
# change (7:30 or 21:00) takes over again.
night_temp=4500 night_gamma=80

warm() {
	t=$(hyprctl hyprsunset temperature 2>/dev/null) || return 1
	g=$(hyprctl hyprsunset gamma 2>/dev/null)
	[ "$t" != 6000 ] || [ "$g" != 100 ]
}

# Without the service, which runs only while there is an adapter, bluetoothctl
# waits for it forever.
bt() { systemctl -q is-active bluetooth && timeout 3 bluetoothctl "$@" 2>/dev/null; }

state() {
	case $name in
		nightlight) warm && echo on || echo off ;;
		dnd) [ "$(dunstctl is-paused)" = true ] && echo on || echo off ;;
		bluetooth) bt show | grep -q 'Powered: yes' && echo on || echo off ;;
	esac
}

flip() {
	case $name in
		nightlight)
			if ! pidof -q hyprsunset; then
				setsid -f hyprsunset >/dev/null 2>&1
				for _ in 1 2 3 4 5 6 7 8 9 10; do hyprctl hyprsunset temperature >/dev/null 2>&1 && break; sleep 0.1; done
			fi
			if warm; then
				# identity keeps the stored values; reset them so warm() reads off.
				hyprctl hyprsunset temperature 6000 >/dev/null
				hyprctl hyprsunset gamma 100 >/dev/null
				hyprctl hyprsunset identity >/dev/null
			else
				hyprctl hyprsunset temperature "$night_temp" >/dev/null
				hyprctl hyprsunset gamma "$night_gamma" >/dev/null
			fi
			pkill -RTMIN+9 waybar ;;
		dnd)
			dunstctl set-paused toggle
			pkill -RTMIN+10 waybar ;;
		bluetooth)
			# The ThinkPad soft-blocks the radio via rfkill; the adapter only
			# exists once unblocked, so unblock and wait for it before powering on.
			if [ "$(state)" = on ]; then
				bt power off >/dev/null; rfkill block bluetooth
			else
				rfkill unblock bluetooth
				for _ in 1 2 3 4 5 6 7 8 9 10; do bt show >/dev/null && break; sleep 0.3; done
				bt power on >/dev/null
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
				n=0; [ "$s" = on ] && n=$(bt devices Connected | grep -c "^Device")
				[ "$n" -gt 0 ] && on="󰂱 $n" && s=connected ;;
		esac
		[ "$s" != off ] && icon=$on || icon=$off
		printf '{"text":"%s","class":"%s","tooltip":"%s: %s"}\n' "$icon" "$s" "$label" "$s" ;;
esac
