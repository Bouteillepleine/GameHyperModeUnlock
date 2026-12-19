#!/system/bin/sh
# The service forgets slider values at reboot; save them as the config default.
# In a game, re-send them so the floor outlives the UAH timeout and the launch boost.
MODDIR=${0%/*}
PIDF="$MODDIR/.sliders.pid"
old=$(cat "$PIDF" 2>/dev/null)
[ -n "$old" ] && [ "$old" != $$ ] && kill "$old" 2>/dev/null
echo $$ > "$PIDF"
. "$MODDIR/common.sh"

# The service keeps isGameScene after the screen locks; check for ourselves.
in_game() {
  dumpsys power 2>/dev/null | grep -q 'mWakefulness=Awake' || return 1
  _top=$(dumpsys activity activities 2>/dev/null | sed -n 's/.*topResumedActivity=[^ ]* [^ ]* \([^/ ]*\)\/.*/\1/p' | head -1)
  [ -n "$_top" ] && grep -q "pkgName=\"$_top\"" "$MODDIR/sys_hypermode_config.xml"
}

resend() {
  in_game || return
  for kv in $cur; do
    [ "${kv#*=}" -gt 0 ] 2>/dev/null && service call oplushypermode 13 s16 "${kv%%=*}" s16 "${kv#*=}" >/dev/null 2>&1
  done
}

# Re-send 3 s after a game starts (the launch boost resets the DDR floor), then every 40 s.
n=0; was=0
while sleep 5; do
  dump=$(dumpsys oplushypermode dump 2>/dev/null | tr -d '\r')
  cur=$(echo "$dump" | awk -F: '
    /^ *name:/ { n = $2 } /^ *curValue:/ && n { print n "=" $2; n = "" }')
  [ -n "$cur" ] || continue
  if echo "$dump" | grep -q 'isGameScene:true'; then
    n=$((n + 1))
    if [ "$was" = 0 ]; then sleep 3; n=0; resend
    elif [ $((n % 8)) = 0 ]; then resend
    fi
    was=1
  else
    was=0
  fi
  [ "$cur" = "$(cat "$MODDIR/sliders" 2>/dev/null)" ] && continue
  echo "$cur" > "$MODDIR/sliders"
  write_config "$MODDIR/sys_hypermode_config.xml.new"
  if grep -q '</filter-conf>' "$MODDIR/sys_hypermode_config.xml.new"; then
    mv -f "$MODDIR/sys_hypermode_config.xml.new" "$MODDIR/sys_hypermode_config.xml"
    install_config "$MODDIR/sys_hypermode_config.xml"
  fi
  rm -f "$MODDIR/sys_hypermode_config.xml.new"
done
