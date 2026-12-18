#!/system/bin/sh
cd "${0%/*}" || exit 1
stop_trial() {
  touch disable
  exit 0
}
[ -r profile.sh ] && [ -s build.sha256 ] || stop_trial
. ./profile.sh
identify || stop_trial
[ "$(cat build.sha256)" = "$(snapshot)" ] || stop_trial
if [ ! -f skip_mount ]; then
  known_pair || stop_trial
  [ -f system/product/priv-app/KeKeUserCenter/.replace ] || stop_trial
  [ -s system/product/priv-app/KeKeUserCenter/KeKeUserCenter.apk ] || stop_trial
  [ -s system/product/priv-app/KeKeUserCenterAccount/KeKeUserCenterAccount.apk ] || stop_trial
fi
resetprop -n ro.product.model "$boot_model" || stop_trial
