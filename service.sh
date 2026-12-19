#!/system/bin/sh
# After boot: check that our files really are in place and show the result
# in the KernelSU module list.
umask 022
MODDIR=${0%/*}

until [ "$(getprop sys.boot_completed)" = "1" ]; do
  sleep 2
done
sleep 3

. "$MODDIR/common.sh"
variant=$(read_variant)
vname=$(style_name "$variant")

if same "$MODDIR/tuning/$variant/dax-default.xml" "$LIVE" && \
   same "$MODDIR/files/audio_module_config_primary.xml" /odm/etc/audio/audio_module_config_primary.xml; then
  state="✅ 已生效：$vname。音游的低延迟通道不经过音效。在 KernelSU 里点「执行」切换 极限压榨 ⇄ 均衡饱满，不用重启。"
elif grep -q '^SKIP' "$MODDIR/mount.log" 2>/dev/null; then
  state="⚠️ 未生效：旧版 MiPadSoundBoostX_Piano 还在启用，请禁用旧模块后重启。"
else
  state="⚠️ 未生效：文件没有挂载上，详见模块目录 mount.log。"
fi

set_desc "基于小米原厂杜比调校重做，保留扬声器保护。$state"
