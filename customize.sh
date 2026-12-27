#!/system/bin/sh

ui_print "=========================================="
ui_print " Smooth Touch Optimizer v2.0.0 (ROOT)"
ui_print " Made by: nfc_badal"
ui_print "=========================================="
ui_print "- Device: $(getprop ro.product.model) (API $API)"
ui_print "- Arch: $ARCH"
ui_print "- Root-only modules enabled:"
ui_print "  [1] SurfaceFlinger process priority boost"
ui_print "  [2] Kernel VM & dirty-page stutter tuning"
ui_print "  [3] Block I/O scheduler & read-ahead tune"
ui_print "  [4] Dynamic CPU governor check (schedutil)"
ui_print "  [5] Systemless resetprop input/SF tuning"
ui_print "  [6] Full backup & restore on uninstall"

set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755

ui_print "- Ready! Reboot to run the root optimizer."
