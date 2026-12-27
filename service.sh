#!/system/bin/sh
# Smooth Touch Optimizer — Made by nfc_badal
# Runs in late_start service mode after Android finishes booting.

MODDIR=${0%/*}
BACKUP="/data/local/tmp/smooth_touch_backup.prop"
LOGFILE="/data/local/tmp/smooth_touch_optimizer.log"

until [ "$(getprop sys.boot_completed)" = "1" ]; do
  sleep 2
done

# Save original animation scales once so uninstall.sh can restore them
if [ ! -f "$BACKUP" ]; then
  {
    echo "window=$(settings get global window_animation_scale)"
    echo "transition=$(settings get global transition_animation_scale)"
    echo "animator=$(settings get global animator_duration_scale)"
  } > "$BACKUP"
fi

# Set snappy 0.5x animation scales (lighter GPU load on low-end devices)
settings put global window_animation_scale 0.5
settings put global transition_animation_scale 0.5
settings put global animator_duration_scale 0.5

# Log applied state (read-only check; never writes blind kernel sysfs nodes)
{
  echo "=== Smooth Touch Optimizer (by nfc_badal) ==="
  echo "Applied: $(date)"
  echo "Device: $(getprop ro.product.model) (Android $(getprop ro.build.version.release))"
  echo "windowsmgr.max_events_per_sec=$(getprop windowsmgr.max_events_per_sec)"
  echo "debug.sf.latch_unsignaled=$(getprop debug.sf.latch_unsignaled)"
  echo "window_animation_scale=$(settings get global window_animation_scale)"
  echo "transition_animation_scale=$(settings get global transition_animation_scale)"
  echo "animator_duration_scale=$(settings get global animator_duration_scale)"
} > "$LOGFILE"

chmod 0644 "$LOGFILE"
