# Magisk runs this in its installer environment.
[ "$BOOTMODE" = true ] || abort "Install from the Magisk app"
[ "$MAGISK_VER_CODE" -ge 27000 ] || abort "Magisk 27+ required"
. "$MODPATH/profile.sh"
identify || abort "Unsupported brand, firmware, or boot image model"
pm path com.finshell.wallet | grep -q '^package:' || abort "Install the official mainland OPPO Wallet first"
pm list features | grep -qx 'feature:android.hardware.nfc' || abort "NFC not detected"
pm list features | grep -qx 'feature:android.hardware.nfc.ese' || abort "Embedded secure element not detected"
for old in plz110_cn_account_301 plz110_model_once_301; do
  [ ! -d "/data/adb/modules/$old" ] || abort "Remove the previous private module and reboot first"
done

check_hash() {
  [ -f "$1" ] && [ ! -L "$1" ] && [ "$(sha256sum "$1" | cut -d ' ' -f1)" = "$2" ]
}

if pm path com.oplus.account | grep -Eq '^package:/(system|product|system_ext)/'; then
  ui_print "System account component detected. Model-only trial."
  touch "$MODPATH/skip_mount" || abort "Cannot set mode"
else
  known_pair || abort "No supported system account component for this build"
  root=/product/priv-app/KeKeUserCenter
  check_hash "$root/KeKeUserCenter.apk" ada46e15ae02c51ef955749b29a6a9e93541b183726ed2b5f1f072b24dcbde13 || abort "Unexpected account component"
  src=/sdcard/Download/ColorOS-Wallet-Bridge
  for app in KeKeUserCenter KeKeUserCenterAccount; do
    case "$app" in
      KeKeUserCenter) digest=4a3aeb28836e91ed1f5cde698dade7f51c334348a7a528859c9283a624e362d0 ;;
      KeKeUserCenterAccount) digest=4c1d6e735eadb752efc9a1190d61808ff37b1d6b6a147551955fecacce0dc914 ;;
    esac
    dest="$MODPATH/system/product/priv-app/$app"
    check_hash "$src/$app.apk" "$digest" || abort "Missing or incompatible $app.apk in $src"
    mkdir -p "$dest" || abort "Cannot create module directory"
    cp "$src/$app.apk" "$dest/$app.apk" || abort "Copy failed"
    check_hash "$dest/$app.apk" "$digest" || abort "Copy verification failed"
  done
  set_perm_recursive "$MODPATH/system" 0 0 0755 0644
  REPLACE="/system/product/priv-app/KeKeUserCenter"
  ui_print "Local account overlay enabled for one boot. Account sync may be interrupted."
fi
snapshot > "$MODPATH/build.sha256" || abort "Cannot record build"
ui_print "Reboot once to test. Reboot again to return to normal."
