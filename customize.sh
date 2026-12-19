SKIPMOUNT=false
POSTFSDATA=true
LATESTARTSERVICE=true

. "$MODPATH/common.sh"

ui_print " "
ui_print "  Game HyperMode Unlock for OnePlus"
ui_print " "

grep -qF 'OplusHyperModeService' /system/framework/oplus-services.jar 2>/dev/null \
  || ui_print "  ! oplus-services.jar has no OplusHyperModeService, this ROM may lack it"
service list 2>/dev/null | grep -q 'vendor.oplus.hardware.urcc' \
  || ui_print "  ! no URCC HAL, the CPU/DDR floors will not apply"

cp -f /data/adb/modules/ai_boost/sliders "$MODPATH/" 2>/dev/null
write_config "$MODPATH/sys_hypermode_config.xml"
grep -q CPU_FREQ_SCALING_MIN_GOLD "$MODPATH/sys_hypermode_config.xml" \
  && ui_print "  CPU floor steps: $(sed -n 's/.*MIN_GOLD.*values="\([^"]*\)".*/\1/p' "$MODPATH/sys_hypermode_config.xml")"
grep -q MEM_DCVS_DRAM_OPP_MIN "$MODPATH/sys_hypermode_config.xml" \
  && ui_print "  DDR floor steps: $(sed -n 's/.*OPP_MIN.*values="\([^"]*\)".*/\1/p' "$MODPATH/sys_hypermode_config.xml")" \
  || ui_print "  no DDR frequency table, DDR slider stays empty"
ui_print "  games for in-game floors: $(grep -c game_wl_pkg "$MODPATH/sys_hypermode_config.xml")"
install_config "$MODPATH/sys_hypermode_config.xml" || ui_print "  ! could not write $DATA_CFG"

OLD=/data/adb/modules/ai_boost
if [ -s "$OLD/flags.conf" ]; then
  merge_conf "$MODPATH/flags.conf" "$OLD/flags.conf" > "$MODPATH/flags.conf.new" \
    && grep -q . "$MODPATH/flags.conf.new" \
    && mv -f "$MODPATH/flags.conf.new" "$MODPATH/flags.conf" \
    && ui_print "  kept your flag choices"
  rm -f "$MODPATH/flags.conf.new"
fi
[ -d "$OLD/orig" ] && cp -rf "$OLD/orig" "$MODPATH/"
staged=$(stage_flags "$MODPATH" "$MODPATH")
echo "$staged" | grep -q permissions || ui_print "  ! no OPlus permissions file found to carry $FEATURE"
for f in $(flags_of "$MODPATH"); do ui_print "  + ${f#*:}"; done
grep -q "^coldstart:" "$MODPATH/flags.conf" && ui_print "  + cold-start intro speedup (shim)"
for r in $staged; do ui_print "    -> $r"; done

set_perm_recursive "$MODPATH" 0 0 0755 0644
for s in post-fs-data.sh service.sh action.sh uninstall.sh coldstart.sh sliders.sh; do
  [ -f "$MODPATH/$s" ] && chmod 0755 "$MODPATH/$s"
done
rm -f "$MODPATH/.bootcount" "$MODPATH/.guard_tripped" "$MODPATH/skip_mount"
ui_print " "
ui_print "  Reboot, then: Settings > Accessibility & convenience"
ui_print "  > System management > AI Boost (FR: Optimisation par IA)"
ui_print " "
