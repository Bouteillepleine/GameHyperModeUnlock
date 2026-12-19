#!/system/bin/sh
MODDIR=${0%/*}
. "$MODDIR/common.sh"

COUNT=$(cat "$MODDIR/.bootcount" 2>/dev/null || echo 0)
case "$COUNT" in ''|*[!0-9]*) COUNT=0 ;; esac
COUNT=$((COUNT + 1))
echo "$COUNT" > "$MODDIR/.bootcount"
if [ "$COUNT" -ge 3 ]; then
  : > "$MODDIR/skip_mount"
  : > "$MODDIR/.guard_tripped"
  rm -f "$DATA_CFG"
  echo "ai_boost: boot guard tripped (count=$COUNT), flag skipped" > /dev/kmsg 2>/dev/null
  exit 0
fi

install_config "$MODDIR/sys_hypermode_config.xml"

if nomount_active; then
  mkdir -p /data/adb/nomount 2>/dev/null
  touch /data/adb/nomount/my_hookless 2>/dev/null
  rm -rf "$MODDIR/tmp"
  stage_flags "$MODDIR" "$MODDIR" >/dev/null
  exit 0
fi

for b in $MY_PARTS; do rm -rf "$MODDIR/$b"; done
for real in $(stage_flags "$MODDIR/tmp" "$MODDIR"); do
  src="$MODDIR/tmp$real"
  ksu_susfs add_sus_kstat "$real" 2>/dev/null
  mount -o ro,bind "$src" "$real" 2>/dev/null || continue
  ksu_susfs add_sus_mount "$real" 2>/dev/null
  ksu_susfs add_try_umount "$real" 1 2>/dev/null
  ksud kernel umount add "$real" --flags 2 2>/dev/null
  ksu_susfs update_sus_kstat "$real" 2>/dev/null
done
