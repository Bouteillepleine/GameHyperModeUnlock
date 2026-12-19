#!/system/bin/sh
# Stands in for the Games app's export-gated cold-start feature: Atlas plays
# the game's MediaPlayer at $speed for $ms when this setting names its pid.
MODDIR=${0%/*}
KEY=cold_start_speedup_info
PIDF="$MODDIR/.coldstart.pid"

old=$(cat "$PIDF" 2>/dev/null)
[ -n "$old" ] && [ "$old" != $$ ] && kill -TERM -- "-$old" 2>/dev/null

cfg=$(tr -d '\r ' < "$MODDIR/flags.conf" 2>/dev/null | grep -E '^coldstart:[0-9]+(\.[0-9]+)?:[0-9]+$' | tail -1)
[ -n "$cfg" ] || { rm -f "$PIDF"; exit 0; }
speed=$(echo "$cfg" | cut -d: -f2)
ms=$(echo "$cfg" | cut -d: -f3)
echo $$ > "$PIDF"

while :; do
  logcat -v raw -T "$(date '+%m-%d %H:%M:%S.000')" 'GameManagerServiceExt-GameManagerServiceExt:I' '*:S' 2>/dev/null |
  while read -r line; do
    case "$line" in *'"is_cold_start":true'*) ;; *) continue ;; esac
    pid=${line#*\"pid\":}
    pid=${pid%%[!0-9]*}
    [ -n "$pid" ] || continue
    [ "$(settings get system cold_start_speedup_state)" = 0 ] && continue
    settings put global $KEY "$pid,$speed,$ms"
    ( sleep $(( ms / 1000 + 2 )); settings put global $KEY "$pid,1.0,0" ) &
  done
  sleep 5
done
