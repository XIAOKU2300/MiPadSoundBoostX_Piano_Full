# Shared helpers. Sourced by post-fs-data.sh, service.sh and action.sh (MODDIR must be set).
OLD=${OLD:-/data/adb/modules/MiPadSoundBoostXTEXT}
# init's view of /odm, so the check is right whatever mount namespace we run in
LIVE=${LIVE:-/proc/1/root/odm/etc/dolby/dax-default.xml}
ACTIVE="$MODDIR/active/dax-default.xml"
DMS=vendor.dolby.dms.service

read_variant() {
  v=$(tr -d '\r\n ' < "$MODDIR/variant" 2>/dev/null)
  case "$v" in full|rich|punch|bass|max) echo "$v" ;; *) echo full ;; esac
}

style_name() {
  case "$1" in rich) echo "浓郁饱满" ;; punch) echo "震撼" ;; bass) echo "极限低音" ;; max) echo "极限压榨" ;; *) echo "均衡饱满" ;; esac
}

same() {
  a=$(sha256sum < "$1" 2>/dev/null)
  b=$(sha256sum < "$2" 2>/dev/null)
  [ -n "$a" ] && [ "$a" = "$b" ]
}

# Rewrites the contents but keeps the inode, so the bind mount on /odm shows the new file at once.
load_style() {
  src="$MODDIR/tuning/$1/dax-default.xml"
  [ -s "$src" ] || return 1
  mkdir -p "$MODDIR/active" && cat "$src" > "$ACTIVE" && same "$src" "$ACTIVE"
}

set_desc() {
  tmp="$MODDIR/module.prop.tmp"
  if grep -v '^description=' "$MODDIR/module.prop" > "$tmp"; then
    echo "description=$1" >> "$tmp"
    chmod 0644 "$tmp"
    mv -f "$tmp" "$MODDIR/module.prop"
  fi
}
