#!/system/bin/sh
# Only read hardware hints from this device. Never accept a user-supplied identity.
identify() {
  boot_model=$(getprop ro.product.bootimage.model)
  system_model=$(getprop ro.product.model)
  build_id=$(getprop ro.build.display.id)
  project=$(getprop ro.boot.prjname)
  case "$(getprop ro.product.brand | tr '[:upper:]' '[:lower:]')" in
    oppo|oneplus) ;;
    *) return 1 ;;
  esac
  case "$boot_model" in P[A-Z][A-Z][0-9][0-9]0) ;; *) return 1 ;; esac
  case "$system_model" in CPH[0-9][0-9][0-9][0-9]) ;; *) return 1 ;; esac
  case "$build_id" in "${system_model}_"*"(EX01)") ;; *) return 1 ;; esac
  [ -n "$project" ] && [ -n "$(getprop ro.build.version.oplusrom)" ]
}

known_pair() {
  [ "$project" = 25821 ] && [ "$boot_model" = PLZ110 ] &&
    [ "$build_id" = 'CPH2745_17.0.2.301(EX01)' ]
}

snapshot() {
  printf '%s\n' "$project" "$boot_model" "$system_model" "$build_id" |
    sha256sum | cut -d ' ' -f1
}
