FEATURE=oplus.software.gamehyper
DATA_CFG=/data/system/sys_hypermode_config.xml
CFG_VERSION=2100000002
RES_CPU_MIN_GOLD=1010020
# Qualcomm MEM_DCVS_DDR_BOOST_FREQ; Settings finds the slider by the MEM_DCVS_DRAM_OPP_MIN name
RES_DDR_OPP_MIN=1030fc0
# ms; bounds floor requests the service never releases; sliders.sh re-sends in games
UAH_TIMEOUT=60000
MY_PARTS="my_product my_stock my_region my_bigball my_carrier my_heytap my_preload"

nomount_active() {
  _meta=/data/adb/modules/meta-nomount
  [ -f "${MODDIR:-$MODPATH}/force_bind" ] && return 1
  [ -d "$_meta" ] || return 1
  [ -e /data/adb/nomount/disabled ] && return 1
  [ -f "$_meta/disable" ] && return 1
  [ -f "$_meta/remove" ] && return 1
  [ -f "$_meta/skip_mount" ] && return 1
  if [ -L /data/adb/metamodule ]; then
    _act=$(readlink -f /data/adb/metamodule 2>/dev/null)
    [ -n "$_act" ] || _act=$(readlink /data/adb/metamodule 2>/dev/null)
    case "${_act%/}" in
      */meta-nomount) return 0 ;;
      *)              return 1 ;;
    esac
  fi
  return 0
}

# URCC applies GOLD to the big cluster on 2-cluster SoCs (OP15: policy6),
# and to the second cluster when there are 3 or more.
gold_policy() {
  _ps=$(ls -d /sys/devices/system/cpu/cpufreq/policy* 2>/dev/null | sed 's/.*policy//' | sort -n)
  _n=$(echo "$_ps" | grep -c .)
  if [ "$_n" -ge 3 ]; then echo "$_ps" | sed -n 2p; else echo "$_ps" | tail -n 1; fi
}

# 0 plus four steps at ~35/50/65/80% of the list's top, snapped to real entries
pick_steps() {
  tr ' ' '\n' | grep -E '^[0-9]+$' | sort -n | awk '
    { f[n++] = $1 }
    END {
      if (n < 2) exit
      max = f[n-1]; out = "0"; last = 0
      split("0.35 0.50 0.65 0.80", r, " ")
      for (k = 1; k <= 4; k++) {
        t = max * r[k]
        for (i = 0; i < n; i++) if (f[i] >= t) break
        if (i == n) i = n - 1
        if (f[i] > last) { out = out "," f[i]; last = f[i] }
      }
      print out
    }'
}

cpu_steps() {
  _p=$(gold_policy)
  [ -n "$_p" ] || return
  pick_steps < /sys/devices/system/cpu/cpufreq/policy$_p/scaling_available_frequencies
}

ddr_steps() {
  _f=/sys/devices/system/cpu/bus_dcvs/DDR/available_frequencies
  [ -r "$_f" ] || return
  pick_steps < "$_f"
}

# Installed apps that declare the game category; the floors apply only in these.
game_pkgs() {
  for _g in $(pm list packages -3 2>/dev/null | sed 's/^package://'); do
    cmd game list-modes "$_g" 2>/dev/null | grep -q 'current mode' && echo "$_g"
  done
}

# Saved slider value for $1 if it is one of the steps in $2, else 0.
saved_step() {
  _v=$(sed -n "s/^$1=\([0-9]*\)$/\1/p" "${MODDIR:-$MODPATH}/sliders" 2>/dev/null | tail -1)
  case ",$2," in *",$_v,"*) [ -n "$_v" ] && echo "$_v" && return ;; esac
  echo 0
}

write_config() {
  _out="$1"
  _cpu=$(cpu_steps); _ddr=$(ddr_steps); _games=$(game_pkgs)
  {
    echo '<?xml version="1.0" encoding="utf-8"?>'
    echo '<filter-conf>'
    echo "    <version>$CFG_VERSION</version>"
    echo '    <isOpen>1</isOpen>'
    echo '    <debug>0</debug>'
    echo '    <uah-feature>1</uah-feature>'
    [ -n "$_cpu" ] && echo "    <uahresconfig name=\"CPU_FREQ_SCALING_MIN_GOLD\" resid=\"$RES_CPU_MIN_GOLD\" values=\"$_cpu\" default=\"$(saved_step CPU_FREQ_SCALING_MIN_GOLD "$_cpu")\" timeout=\"$UAH_TIMEOUT\"/>"
    [ -n "$_ddr" ] && echo "    <uahresconfig name=\"MEM_DCVS_DRAM_OPP_MIN\" resid=\"$RES_DDR_OPP_MIN\" values=\"$_ddr\" default=\"$(saved_step MEM_DCVS_DRAM_OPP_MIN "$_ddr")\" timeout=\"$UAH_TIMEOUT\"/>"
    for _g in $_games; do echo "    <game_wl_pkg pkgName=\"$_g\"/>"; done
    echo '</filter-conf>'
  } > "$_out"
}

install_config() {
  _src="$1"
  [ -s "$_src" ] || return 1
  cmp -s "$_src" "$DATA_CFG" 2>/dev/null && return 0
  cp -f "$_src" "$DATA_CFG.tmp" || return 1
  chown 1000:1000 "$DATA_CFG.tmp"
  chmod 0600 "$DATA_CFG.tmp"
  chcon u:object_r:system_data_file:s0 "$DATA_CFG.tmp" 2>/dev/null
  mv -f "$DATA_CFG.tmp" "$DATA_CFG"
}

# Flags ride in existing files so no new path appears.
oplus_host() {
  for _p in $MY_PARTS; do
    for _f in /$_p/etc/permissions/oplus.product.features_gameeco_unique.xml \
              /$_p/etc/permissions/oplus.product.features_gameeco_common.xml \
              /$_p/etc/permissions/oplus.feature.android.xml; do
      [ -f "$_f" ] && grep -q '</oplus-config>' "$_f" 2>/dev/null && { echo "$_f"; return; }
    done
  done
}

app_host() {
  for _p in $MY_PARTS; do
    _f=/$_p/etc/extension/com.oplus.app-features.xml
    [ -f "$_f" ] && grep -q '</extend_features>' "$_f" 2>/dev/null && { echo "$_f"; return; }
  done
}

# kind:name[=type:value] lines from flags.conf, gamehyper always first
flags_of() {
  echo "oplus:$FEATURE"
  grep -v '^[[:space:]]*#' "$1/flags.conf" 2>/dev/null | tr -d '\r ' \
    | grep -E '^(oplus:[A-Za-z0-9._]+|app:[A-Za-z0-9._]+(=(int|boolean|string):[A-Za-z0-9._-]+)?)$' \
    | grep -v ":$FEATURE\$"
}

# Template order and comments from the new file, on/off from the old one,
# old coldstart line as is, old flags the template lacks appended.
merge_conf() {
  awk -v newf="$1" '
    function key(l) {
      sub(/\r$/, "", l); sub(/^#[ \t]*/, "", l)
      if (l ~ /^coldstart:/) return "coldstart"
      if (l !~ /^(oplus|app):[A-Za-z0-9._]+(=[^ \t]*)?$/) return ""
      sub(/=.*/, "", l); return l
    }
    FILENAME != newf { k = key($0); if (k != "") { if (!(k in old)) ord[n++] = k; old[k] = $0 } next }
    {
      k = key($0)
      if (k == "" || !(k in old)) { print; used[k] = 1; next }
      used[k] = 1
      if (k == "coldstart") { print old[k]; next }
      l = $0; sub(/^#[ \t]*/, "", l)
      print ((old[k] ~ /^#/) ? "#" : "") l
    }
    END { for (i = 0; i < n; i++) if (!(ord[i] in used)) { if (!x++) print "# from your old flags.conf"; print old[ord[i]] } }
  ' "$2" "$1"
}

TAG='<!-- aib -->'

# The original is the live file minus our tagged lines. Copies from versions
# before tagging carry untagged lines, so then the saved original is kept.
pristine() {
  _real="$1"; _orig="$2"; _pn="$3"
  mkdir -p "${_orig%/*}" || return 1
  if [ -f "$_orig" ] && ! grep -qF "$TAG" "$_real"; then
    for _n in $_pn; do
      grep -q "name=\"$_n\"/>\$" "$_real" && ! grep -q "name=\"$_n\"" "$_orig" && return 0
    done
  fi
  grep -vF "$TAG" "$_real" > "$_orig.new"
  grep -q '</' "$_orig.new" || { rm -f "$_orig.new"; return 1; }
  mv -f "$_orig.new" "$_orig"
}

build_file() {
  _src="$1"; _out="$2"; _kind="$3"; _names="$4"
  case "$_kind" in
    oplus) _end='</oplus-config>';   _fmt='    <oplus-feature name="%s"%s/>'"$TAG" ;;
    app)   _end='</extend_features>'; _fmt='	<app_feature name="%s"%s/>'"$TAG" ;;
  esac
  _add=""
  for _e in $_names; do
    grep -q "name=\"${_e%%=*}\"" "$_src" 2>/dev/null || _add="$_add $_e"
  done
  awk -v add="$_add" -v end="$_end" -v fmt="$_fmt" '
    index($0, end) && !d {
      n = split(add, a, " ")
      for (i = 1; i <= n; i++) {
        nm = a[i]; ar = ""
        if ((p = index(nm, "=")) > 0) { ar = " args=\"" substr(nm, p + 1) "\""; nm = substr(nm, 1, p - 1) }
        printf fmt "\n", nm, ar
      }
      d = 1
    }
    { print }' "$_src" > "$_out.new" || return 1
  grep -q "$_end" "$_out.new" || { rm -f "$_out.new"; return 1; }
  for _e in $_names; do grep -q "name=\"${_e%%=*}\"" "$_out.new" || { rm -f "$_out.new"; return 1; }; done
  chmod 0644 "$_out.new"
  mv -f "$_out.new" "$_out"
}

# stage_flags <stage dir> <module dir holding flags.conf and orig/>
# prints each real path it staged
stage_flags() {
  _stage="$1"; _mod="$2"
  _fl=$(flags_of "$_mod")
  for _kind in oplus app; do
    _names=$(echo "$_fl" | sed -n "s/^$_kind://p" | tr '\n' ' ')
    [ "$_kind" = oplus ] && _real=$(oplus_host) || _real=$(app_host)
    [ -n "$_real" ] || continue
    _out="$_stage$_real"
    if [ -z "$(echo $_names)" ]; then
      rm -f "$_out"
      continue
    fi
    pristine "$_real" "$_mod/orig$_real" "$(echo "$_names" | sed 's/=[^ ]*//g')" || continue
    mkdir -p "${_out%/*}" || continue
    build_file "$_mod/orig$_real" "$_out" "$_kind" "$_names" && echo "$_real"
  done
}
