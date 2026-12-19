#!/bin/sh
# Calendar events from khal (synced from Nextcloud by vdirsyncer).
#   agenda.sh                  Waybar JSON: the next event starting within 12 h (empty hides the module)
#   agenda.sh list START DAYS  for Quickshell: "@YYYY-MM-DD" day lines, each followed by
#                              "start<TAB>end<TAB>title<TAB>location<TAB>calendar" event lines
#   agenda.sh calendars        "name<TAB>#rrggbb<TAB>hidden(0|1)" per calendar that has events
#   agenda.sh toggle NAME      hide or show a calendar, then refresh Waybar
#   agenda.sh sync             run vdirsyncer now, then refresh Waybar
#
# Hidden calendars are listed one per line in ~/.config/khal/hidden-calendars
# and left out of every khal query below.

command -v khal >/dev/null || exit 0

hidden="${XDG_CONFIG_HOME:-$HOME/.config}/khal/hidden-calendars"
calendars="${XDG_DATA_HOME:-$HOME/.local/share}/calendars"

mode=$1 arg1=$2 arg2=$3

# Positional parameters become khal's "-d NAME" exclusions.
set --
if [ -f "$hidden" ]; then
	while IFS= read -r name; do
		[ -n "$name" ] && set -- "$@" -d "$name"
	done < "$hidden"
fi

case $mode in
	list)
		khal list "$@" "$arg1" "${arg2}d" \
			--day-format '@{date}' \
			--format '{start-time}	{end-time}	{title}	{location}	{calendar}' 2>/dev/null ;;
	calendars)
		for d in "$calendars"/*/; do
			ls "$d" | grep -q '\.ics$' || continue
			[ -f "$d/displayname" ] || continue
			name=$(cat "$d/displayname")
			grep -qxF "$name" "$hidden" 2>/dev/null && h=1 || h=0
			printf '%s\t%s\t%s\n' "$name" "$(cut -c1-7 "$d/color" 2>/dev/null)" "$h"
		done
		exit 0 ;;
	toggle)
		[ -n "$arg1" ] || exit 1
		if grep -qxF "$arg1" "$hidden" 2>/dev/null; then
			grep -vxF "$arg1" "$hidden" > "$hidden.tmp"; mv "$hidden.tmp" "$hidden"
		else
			printf '%s\n' "$arg1" >> "$hidden"
		fi
		pkill -RTMIN+13 waybar ;;
	sync)
		vdirsyncer sync >/dev/null 2>&1
		pkill -RTMIN+13 waybar ;;
	*)
		next=$(khal list "$@" now 12h --notstarted --day-format '' \
			--format '{start-time}	{title}' 2>/dev/null | grep -v '^	' | head -n1)
		[ -z "$next" ] && { echo '{"text":""}'; exit 0; }
		time=${next%%	*} title=${next#*	}
		tooltip=$(khal list "$@" today 2d --day-format '<b>{name}</b>' \
			--format '{start-time} {title}' 2>/dev/null | sed 's/&/\&amp;/g; s/"/\\"/g' | awk '{printf "%s\\n", $0}')
		title=$(printf '%s' "$title" | cut -c1-28 | sed 's/&/\&amp;/g; s/"/\\"/g')
		printf '{"text":"󰃭 %s %s","tooltip":"%s"}\n' "$time" "$title" "${tooltip%\\n}" ;;
esac
