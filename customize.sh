#!/system/bin/sh

ui_print "======================================"
ui_print " Smooth Touch Optimizer v1.0.0"
ui_print " Made by: nfc_badal"
ui_print "======================================"
ui_print "- Device: $(getprop ro.product.model) (API $API)"
ui_print "- Applying safe event-rate cap & UI smoothness tweaks."
ui_print "- Note: Hardware touch Hz is kernel-controlled; this module"
ui_print "  reduces CPU event pressure instead of hacking vendor drivers."

set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755

ui_print "- Done! Reboot to apply changes."
