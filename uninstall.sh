#!/system/bin/sh
# Smooth Touch Optimizer — Made by nfc_badal
# Restores backed-up animation scales and removes temp files.

BACKUP="/data/local/tmp/smooth_touch_backup.prop"
if [ -f "$BACKUP" ]; then
  W=$(grep '^window=' "$BACKUP" | cut -d= -f2)
  T=$(grep '^transition=' "$BACKUP" | cut -d= -f2)
  A=$(grep '^animator=' "$BACKUP" | cut -d= -f2)
  [ -n "$W" ] && [ "$W" != "null" ] && settings put global window_animation_scale "$W" || settings put global window_animation_scale 1.0
  [ -n "$T" ] && [ "$T" != "null" ] && settings put global transition_animation_scale "$T" || settings put global transition_animation_scale 1.0
  [ -n "$A" ] && [ "$A" != "null" ] && settings put global animator_duration_scale "$A" || settings put global animator_duration_scale 1.0
  rm -f "$BACKUP"
fi

rm -f /data/local/tmp/smooth_touch_optimizer.log
