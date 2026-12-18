#!/bin/sh
# Run from the repository root. No phone or root access required.
set -eu

. ./profile.sh
brand=OnePlus
model=CPH2745
image=PLZ110
build='CPH2745_17.0.2.301(EX01)'
getprop() {
  case "$1" in
    ro.product.brand) echo "$brand" ;;
    ro.product.model) echo "$model" ;;
    ro.product.bootimage.model) echo "$image" ;;
    ro.build.display.id) echo "$build" ;;
    ro.boot.prjname) echo 25821 ;;
    ro.build.version.oplusrom) echo V17.0.0 ;;
    *) exit 1 ;;
  esac
}
identify && known_pair || exit 1
expected=$(snapshot)
[ "${#expected}" -eq 64 ]
for bad in '' CPH2745 'PAB110 ' 'PAB110;id' '***'; do
  image=$bad
  if identify; then exit 1; fi
done
image=PAB110
identify
if known_pair; then exit 1; fi
[ "$(snapshot)" != "$expected" ]
image=PLZ110
brand=other
if identify; then exit 1; fi
brand=OPPO
build='CPH2745_17.0.2.301(CN01)'
if identify; then exit 1; fi
build='CPH2745_17.0.2.302(EX01)'
identify
if known_pair; then exit 1; fi
[ "$(snapshot)" != "$expected" ]
for s in *.sh update-binary; do sh -n "$s"; done
echo "PASS profile selection, rejected inputs, build changes, syntax"
