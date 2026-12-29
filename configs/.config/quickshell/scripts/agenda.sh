#!/bin/sh
# Calendar events from khal (synced from Nextcloud by vdirsyncer).
#   agenda.sh soon [STAMP]     for the bar: "@YYYY-MM-DD" lines for today and tomorrow, each followed by
#                              "start date<TAB>start<TAB>uid<TAB>calendar<TAB>title" event lines, then "#STAMP". Prints nothing
#                              while the calendars and the day are the same as at STAMP, without running khal.
#   agenda.sh list START DAYS  "@YYYY-MM-DD" for each day with events, followed by those events, with all of
#                              their details. Descriptions can have lines and tabs of their own, so each day
#                              and event ends with the character RS, and US is between the fields: uid, start,
#                              end, first date, last date, duration, title, location, calendar, status, how it
#                              repeats (an RRULE), organizer, attendees, address of a page, description
#   agenda.sh calendars        "name<TAB>#rrggbb<TAB>hidden(0|1)" per calendar that has events
#   agenda.sh toggle NAME      hide or show a calendar
#   agenda.sh sync             run vdirsyncer now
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
		us=$(printf '\037') rs=$(printf '\036')
		fields=
		for field in uid start-time end-time start-date-long end-date-long duration title location calendar \
			status repeat-pattern organizer attendees url description; do
			fields="$fields${fields:+$us}{$field}"
		done
		khal list "$@" "$arg1" "${arg2}d" --day-format "@{date}$rs" --format "$fields$rs" 2>/dev/null ;;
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
		fi ;;
	sync)
		vdirsyncer sync >/dev/null 2>&1 ;;
	soon)
		# Every change to an event replaces a file, which shows on its folder.
		stamp="$(date +%F)$(stat --printf=' %.9Y' "$calendars" "$calendars"/*/ "$hidden" 2>/dev/null)"
		[ "$stamp" = "$arg1" ] && exit 0
		khal list "$@" today 2d --day-format '@{date}' \
			--format '{start-date-long}	{start-time}	{uid}	{calendar}	{title}' 2>/dev/null && printf '#%s\n' "$stamp" ;;
esac
