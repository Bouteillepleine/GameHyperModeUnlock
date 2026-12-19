#!/system/bin/sh
MODDIR=${0%/*}

i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$i" -lt 120 ]; do
  sleep 2; i=$((i + 1))
done
[ "$(getprop sys.boot_completed)" = "1" ] || exit 0
rm -f "$MODDIR/.bootcount"

sleep 5
setsid sh "$MODDIR/coldstart.sh" </dev/null >/dev/null 2>&1 &
setsid sh "$MODDIR/sliders.sh" </dev/null >/dev/null 2>&1 &
. "$MODDIR/common.sh"
# Game list for the next boot, the service reads its config only at startup.
write_config "$MODDIR/sys_hypermode_config.xml.new"
if grep -q '</filter-conf>' "$MODDIR/sys_hypermode_config.xml.new" \
   && ! cmp -s "$MODDIR/sys_hypermode_config.xml.new" "$MODDIR/sys_hypermode_config.xml"; then
  mv -f "$MODDIR/sys_hypermode_config.xml.new" "$MODDIR/sys_hypermode_config.xml"
  install_config "$MODDIR/sys_hypermode_config.xml"
fi
rm -f "$MODDIR/sys_hypermode_config.xml.new"
# The service registers its game listener before reading isOpen at boot; a switch flip registers it.
if [ "$(settings get system oplus_hyper_mode_switch)" = 1 ]; then
  settings put system oplus_hyper_mode_switch 0; sleep 1
  settings put system oplus_hyper_mode_switch 1
fi
if [ -f "$MODDIR/.guard_tripped" ]; then
  DESC="⛔ boot guard tripped, flag skipped · rm skip_mount .guard_tripped to re-arm"
elif service check oplushypermode 2>/dev/null | grep -q ': found'; then
  DESC="✅ AI Boost running · boosts games while you play · Settings > Accessibility and convenience > System management"
else
  DESC="⚠ oplushypermode service not running, flag not picked up"
fi
sed -i "s|^description=.*|description=$DESC|" "$MODDIR/module.prop"
