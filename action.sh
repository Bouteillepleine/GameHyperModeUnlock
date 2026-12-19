#!/system/bin/sh
MODDIR=${0%/*}
. "$MODDIR/common.sh"

echo " AI Boost status"
[ -f "$MODDIR/.guard_tripped" ] && echo " [!] boot guard tripped"
service check oplushypermode 2>/dev/null | grep -q ': found' \
  && echo " service: running" || echo " service: NOT running"
echo " switch: $(settings get system oplus_hyper_mode_switch)"
echo " config: $([ -s "$DATA_CFG" ] && echo present || echo missing)"
echo " flags:"; flags_of "$MODDIR" | sed "s/^/   /"
echo
for p in /sys/devices/system/cpu/cpufreq/policy*; do
  echo " ${p##*/} min $(cat $p/scaling_min_freq) cur $(cat $p/scaling_cur_freq)"
done
d=/sys/devices/system/cpu/bus_dcvs/DDR
[ -r $d/cur_freq ] && echo " DDR cur $(cat $d/cur_freq)"
echo
dumpsys oplushypermode 2>/dev/null | grep -i -E 'uahRes|timeout|supportGame|gameHyper|isOpen' | head -20
