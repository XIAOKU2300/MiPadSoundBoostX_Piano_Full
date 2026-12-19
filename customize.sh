#!/system/bin/sh
# Installer: MiPadSoundBoostX_Piano 饱满重调版
SKIPUNZIP=0

device=$(getprop ro.product.device)
if [ "$device" != "piano" ]; then
  abort "! 本模块只适用于小米平板 8 Pro (piano)，当前设备：$device"
fi

[ -n "$MODID" ] || MODID=$(grep_prop id "$MODPATH/module.prop")

ui_print "- MiPadSoundBoostX_Piano 饱满重调版"
ui_print "- 基于本机原厂配置重做，只替换 3 个文件："
ui_print "    /odm/etc/dolby/dax-default.xml（杜比调音）"
ui_print "    /odm/etc/audio/audio_lowpower_app_list.xml"
ui_print "    /odm/etc/audio/audio_module_config_primary.xml（原厂 + 2 行格式，让低延迟游戏走无音效直通）"
ui_print "- USB 解码器保持不加系统音效（和旧版一样）"

# keep the chosen style when updating the module
if [ -f "/data/adb/modules/$MODID/variant" ]; then
  cp -f "/data/adb/modules/$MODID/variant" "$MODPATH/variant"
fi
[ -f "$MODPATH/variant" ] || echo full > "$MODPATH/variant"
case "$(tr -d '\r\n ' < "$MODPATH/variant")" in
  max) ui_print "- 当前风格：极限压榨" ;;
  bass) ui_print "- 当前风格：极限低音" ;;
  punch) ui_print "- 当前风格：震撼" ;;
  rich) ui_print "- 当前风格：浓郁饱满" ;;
  *) ui_print "- 当前风格：均衡饱满" ;;
esac

OLD=/data/adb/modules/MiPadSoundBoostXTEXT
if [ -d "$OLD" ] && [ ! -f "$OLD/disable" ] && [ ! -f "$OLD/remove" ]; then
  ui_print "! 旧版 MiPadSoundBoostX_Piano 仍在启用"
  ui_print "! 请在 KernelSU 里禁用它，否则本模块不会生效"
fi

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm_recursive "$MODPATH/tuning" 0 0 0755 0644 u:object_r:vendor_configs_file:s0
set_perm_recursive "$MODPATH/files" 0 0 0755 0644 u:object_r:vendor_configs_file:s0
ui_print "- 安装完成，重启一次后生效；之后在 KernelSU 里点「执行」切换风格，不用重启"
