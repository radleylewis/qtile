#!/bin/sh
# Exits 0 if an external monitor is connected (any connector except the laptop panel).
# Used to skip suspend while docked: on waking, the monitor drops and reconnects, and
# qtile 0.37.1 then never gives the keyboard back to the lock screen (can't unlock).
for status in /sys/class/drm/card*-*/status; do
	case "$status" in */card*-eDP-*) continue ;; esac
	[ "$(cat "$status" 2>/dev/null)" = connected ] && exit 0
done
exit 1
