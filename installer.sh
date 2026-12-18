#!/bin/sh
# Installer dry run. Stub all device operations. No APKs or device required.
set -eu

MODPATH=.
MAGISK_VER_CODE=31100
BOOTMODE=true
build='CPH2745_17.0.2.301(EX01)'
getprop() {
  case "$1" in
    ro.product.brand) echo OnePlus ;;
    ro.product.model) echo CPH2745 ;;
    ro.product.bootimage.model) echo PLZ110 ;;
    ro.build.display.id) echo "$build" ;;
    ro.boot.prjname) echo 25821 ;;
    ro.build.version.oplusrom) echo V17.0.0 ;;
    *) exit 1 ;;
  esac
}
pm() {
  case "$*" in
    'list features') printf '%s\n' feature:android.hardware.nfc feature:android.hardware.nfc.ese ;;
    'path com.finshell.wallet') echo package:/data/app/wallet.apk ;;
    'path com.oplus.account') [ "$native" = yes ] && echo package:/product/priv-app/Account/Account.apk ;;
  esac
}
abort() { echo "$*"; exit 21; }
ui_print() { echo "$*"; }
touch() { echo "touch $*"; }
mkdir() { exit 90; }
cp() { exit 91; }
# Redirect only the build snapshot to the null device.
run_install() (
  set +e
  script=$(sed 's|> "$MODPATH/build.sha256"|> /dev/null|' customize.sh)
  eval "$script"
)
native=yes
result=$(run_install)
case "$result" in *"touch ./skip_mount"*) ;; *) exit 1 ;; esac
native=no
if result=$(run_install); then exit 1; fi
case "$result" in *"Unexpected account component"*) ;; *) exit 1 ;; esac
build='CPH2745_17.0.2.302(EX01)'
if result=$(run_install); then exit 1; fi
case "$result" in *"No supported system account component"*) ;; *) exit 1 ;; esac
echo "PASS native install, missing component, unsupported firmware"
