#!/system/bin/sh
# MiPadSoundBoostX_Piano 饱满重调版
# Bind-mount our files onto /odm before audioserver / the Dolby service start.
# Nothing on /odm is modified; disabling the module and rebooting brings back
# the stock files.
#   active/dax-default.xml (copy of tuning/<variant>) -> re-tuned Dolby (speaker/headphone)
#   files/audio_lowpower_app_list.xml  -> no low-power volume cut for video/game apps
#   files/audio_module_config_primary.xml
#       -> stock + 16-bit support on the RAW (effect-free, low-latency) output,
#          so 16-bit low-latency games such as Phigros stay on the RAW path
#          and never go through Dolby.
umask 022
MODDIR=${0%/*}
LOG="$MODDIR/mount.log"
. "$MODDIR/common.sh"
variant=$(read_variant)

bind_file() {
  src="$1"
  dst="$2"
  if [ ! -f "$src" ]; then echo "missing source: $src"; return 1; fi
  if [ ! -f "$dst" ]; then echo "missing target: $dst"; return 1; fi
  # give our copy the same SELinux label as the file it replaces
  label=$(ls -Z "$dst" 2>/dev/null | awk '{print $1}')
  case "$label" in
    u:object_r:*) ;;
    *) label=u:object_r:vendor_configs_file:s0 ;;
  esac
  chmod 0644 "$src"
  chcon "$label" "$src" 2>/dev/null
  if mount -o bind "$src" "$dst"; then
    echo "ok: $dst ($label)"
  else
    echo "FAIL: $dst"
    return 1
  fi
}

{
  echo "time=$(date '+%F %T') variant=$variant"
  if [ -d "$OLD" ] && [ ! -f "$OLD/disable" ] && [ ! -f "$OLD/remove" ]; then
    echo "SKIP: old module MiPadSoundBoostXTEXT is still enabled"
  else
    # active/ is a copy of the chosen style; action.sh rewrites it for hot switching
    load_style "$variant" || echo "FAIL: load $variant"
    bind_file "$ACTIVE" /odm/etc/dolby/dax-default.xml
    bind_file "$MODDIR/files/audio_lowpower_app_list.xml" /odm/etc/audio/audio_lowpower_app_list.xml
    bind_file "$MODDIR/files/audio_module_config_primary.xml" /odm/etc/audio/audio_module_config_primary.xml
  fi
} > "$LOG" 2>&1
