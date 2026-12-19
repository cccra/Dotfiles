#!/bin/sh
# ThinkPad fan speed. The hwmon number changes between boots, so glob for it.
rpm=$(cat /sys/devices/platform/thinkpad_hwmon/hwmon/hwmon*/fan1_input 2>/dev/null) || exit 0
printf '{"text":"󰈐 %s","tooltip":"Fan: %s RPM","class":"%s"}\n' "$rpm" "$rpm" \
	"$([ "$rpm" -gt 4500 ] && echo high || echo normal)"
