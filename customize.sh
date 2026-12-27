#!/system/bin/sh

ui_print "=========================================="
ui_print " Smooth Touch Optimizer v3.0.0 (WebUI)"
ui_print " Made by: nfc_badal"
ui_print "=========================================="
ui_print "- Device: $(getprop ro.product.model) (API $API)"
ui_print "- Fixed: Removed conflicting event-cap prop"
ui_print "- Fixed: Persistent backup in module folder"
ui_print "- Fixed: Balanced renice (-4 / -2) for games"
ui_print "- Added: iOS-inspired WebUI (webroot/index.html)"

set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/apply.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755
set_perm_recursive "$MODPATH/webroot" 0 0 0755 0644

ui_print "- Done! Reboot to activate. Open WebUI in"
ui_print "  KernelSU / APatch / Magisk WebUI Manager."
