#!/bin/sh
# Low-battery warnings, started from autostart.sh (stops with the session).
# Uses the combined charge of all batteries: the T480 drains them one at a time,
# so a single battery at 5% doesn't mean the laptop is nearly flat.
#
#   15%  notification
#    5%  critical notification (stays until dismissed)
#    3%  lock and suspend
#
# Testing: POWER_SUPPLY_DIR=<fake dir> BATTERY_WATCH_DRYRUN=1 BATTERY_WATCH_INTERVAL=0.2 sh battery-watch.sh

PS="${POWER_SUPPLY_DIR:-/sys/class/power_supply}"
WARN=15
CRITICAL=5
SUSPEND=3
INTERVAL="${BATTERY_WATCH_INTERVAL:-60}"

notify() { notify-send --hint=string:x-canonical-private-synchronous:battery "$@"; }

act() {
	if [ -n "$BATTERY_WATCH_DRYRUN" ]; then
		echo "would run: $*"
	else
		"$@"
	fi
}

percent() {
	now=0
	full=0
	for b in "$PS"/BAT*; do
		[ -r "$b/charge_now" ] && n=$(cat "$b/charge_now") && f=$(cat "$b/charge_full") ||
			{ [ -r "$b/energy_now" ] && n=$(cat "$b/energy_now") && f=$(cat "$b/energy_full"); } || continue
		now=$((now + n))
		full=$((full + f))
	done
	[ "$full" -gt 0 ] && echo $((now * 100 / full))
}

on_ac() { cat "$PS"/A*/online 2>/dev/null | grep -q 1; }

level=none # highest alert already sent this discharge
while :; do
	p=$(percent)
	if [ -z "$p" ] || on_ac; then
		level=none # charging, or no battery: re-arm the alerts
	elif [ "$p" -le "$SUSPEND" ] && [ "$level" != suspend ]; then
		level=suspend
		act notify -u critical "Battery" "󰂃 ${p}% left: suspending now"
		act sh -c 'pgrep -x swaylock >/dev/null || swaylock -f; loginctl suspend'
	elif [ "$p" -le "$CRITICAL" ] && [ "$level" = none -o "$level" = warn ]; then
		level=critical
		act notify -u critical "Battery" "󰂃 ${p}% left: plug in now (suspends at ${SUSPEND}%)"
	elif [ "$p" -le "$WARN" ] && [ "$level" = none ]; then
		level=warn
		act notify -u normal "Battery" "󰁻 ${p}% left"
	fi
	[ -n "$BATTERY_WATCH_ONCE" ] && break
	sleep "$INTERVAL"
done
