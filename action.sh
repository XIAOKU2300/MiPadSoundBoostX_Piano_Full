#!/system/bin/sh
# KernelSU「执行」：切换 极限压榨 ⇄ 均衡饱满，不用重启平板。
# 列表里只放常用的两档；其余三档的文件还在，可以指定：sh action.sh full|rich|punch|bass|max
# 重启杜比服务时系统会自动重启音频服务；2026-12-12 实测播放中约 1 秒恢复，杜比自动挂回。
umask 022
MODDIR=${0%/*}
. "$MODDIR/common.sh"

cur=$(read_variant)
case "$1" in
  full|rich|punch|bass|max) new=$1 ;;
  *) case "$cur" in max) new=full ;; *) new=max ;; esac ;;
esac
name=$(style_name "$new")

# wait until process $1 is running with a pid other than $2
wait_new() {
  i=0
  while [ $i -lt 50 ]; do
    p=$(pidof "$1")
    [ -n "$p" ] && [ "$p" != "$2" ] && return 0
    sleep 0.2
    i=$((i + 1))
  done
  return 1
}

# init starts the service again by itself after the process ends
restart_proc() {
  pid=$(pidof "$1")
  [ -n "$pid" ] || { echo "没有找到进程：$1"; return 1; }
  kill $pid
  wait_new "$1" "$pid"
}

if ! same "$ACTIVE" "$LIVE"; then
  echo "$new" > "$MODDIR/variant"
  echo "模块的调音文件现在没有挂载，无法热切换。"
  echo "已选好「$name」，重启平板后生效。"
  set_desc "已选择「$name」，重启后生效。"
  exit 0
fi

echo "正在切换：$(style_name "$cur") → $name"
if ! load_style "$new" || ! same "$ACTIVE" "$LIVE"; then
  load_style "$cur"
  echo "切换失败，已恢复为「$(style_name "$cur")」。"
  exit 1
fi
echo "$new" > "$MODDIR/variant"

ok=1
restart_proc "$DMS" || ok=0
# audioserver goes down with it while audio is playing: wait until it is back
sleep 1
i=0
while ! service check media.audio_flinger 2>/dev/null | grep -q ': found'; do
  i=$((i + 1))
  [ $i -ge 50 ] && { ok=0; break; }
  sleep 0.2
done

if [ $ok = 1 ]; then
  echo "已切换为「$name」。"
  set_desc "✅ 当前风格：$name。点「执行」切换 极限压榨 ⇄ 均衡饱满，不用重启。音游的低延迟通道不经过音效。"
else
  echo "已选好「$name」，但音效服务没有正常重启，请重启平板。"
  set_desc "⚠️ 已选择「$name」，音效服务没有正常重启，请重启平板。"
  exit 1
fi
