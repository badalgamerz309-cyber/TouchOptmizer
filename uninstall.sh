#!/system/bin/sh
# Smooth Touch Optimizer v2.0.0 — Made by nfc_badal
# Restores every backed-up kernel, I/O, VM, and animation value.

BACKUP="/data/local/tmp/smooth_touch_v2_backup.sh"
if [ -f "$BACKUP" ]; then
  sh "$BACKUP" 2>/dev/null
  rm -f "$BACKUP"
fi
rm -f /data/local/tmp/smooth_touch_optimizer.log
