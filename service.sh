#!/system/bin/sh
# Smooth Touch Optimizer v2.0.0 (Root Engine) — Made by nfc_badal
# Every tweak below requires root and checks node existence before writing.

MODDIR=${0%/*}
BACKUP="/data/local/tmp/smooth_touch_v2_backup.sh"
LOGFILE="/data/local/tmp/smooth_touch_optimizer.log"

until [ "$(getprop sys.boot_completed)" = "1" ]; do
  sleep 2
done
sleep 5

# Helper: safely write a sysctl/sysfs node and record backup once
FIRST_RUN=0
if [ ! -f "$BACKUP" ]; then
  FIRST_RUN=1
  echo "#!/system/bin/sh" > "$BACKUP"
fi

safe_write() {
  NODE="$1"
  VAL="$2"
  if [ -w "$NODE" ]; then
    OLD=$(cat "$NODE" 2>/dev/null)
    if [ "$FIRST_RUN" = "1" ] && [ -n "$OLD" ]; then
      echo "[ -w '$NODE' ] && echo '$OLD' > '$NODE' 2>/dev/null" >> "$BACKUP"
    fi
    echo "$VAL" > "$NODE" 2>/dev/null
    echo "  [OK] $NODE: $OLD -> $(cat "$NODE" 2>/dev/null)"
  fi
}

{
  echo "=== Smooth Touch Optimizer v2.0.0 (by nfc_badal) ==="
  echo "Applied: $(date)"
  echo "Device: $(getprop ro.product.model) | Android $(getprop ro.build.version.release)"
  echo ""

  # -----------------------------------------------------------------
  # 1. SurfaceFlinger & Compositor Priority (ROOT ONLY)
  # Raises UI compositor scheduling priority to reduce dropped frames
  # -----------------------------------------------------------------
  echo "[1] Compositor Priority"
  SF_PID=$(pidof surfaceflinger)
  if [ -n "$SF_PID" ]; then
    renice -n -12 -p "$SF_PID" 2>/dev/null && echo "  [OK] renice surfaceflinger ($SF_PID) -> -12"
  fi
  SYS_PID=$(pidof system_server)
  if [ -n "$SYS_PID" ]; then
    renice -n -4 -p "$SYS_PID" 2>/dev/null && echo "  [OK] renice system_server ($SYS_PID) -> -4"
  fi

  # -----------------------------------------------------------------
  # 2. Kernel Virtual Memory & Low-RAM Stutter Tuning (ROOT ONLY)
  # Flushes smaller dirty batches so apps don't freeze during I/O
  # -----------------------------------------------------------------
  echo "[2] Kernel VM Tuning"
  safe_write /proc/sys/vm/swappiness 60
  safe_write /proc/sys/vm/vfs_cache_pressure 80
  safe_write /proc/sys/vm/dirty_background_ratio 5
  safe_write /proc/sys/vm/dirty_ratio 15
  safe_write /proc/sys/vm/dirty_writeback_centisecs 300
  safe_write /proc/sys/vm/dirty_expire_centisecs 1000

  # -----------------------------------------------------------------
  # 3. Block I/O Scheduler & Read-Ahead Tuning (ROOT ONLY)
  # Cuts storage queue lag on low-end eMMC / UFS chips
  # -----------------------------------------------------------------
  echo "[3] Block I/O Tuning"
  for BLK in mmcblk0 sda; do
    Q="/sys/block/$BLK/queue"
    if [ -d "$Q" ]; then
      safe_write "$Q/read_ahead_kb" 256
      safe_write "$Q/iostats" 0
      safe_write "$Q/add_random" 0
      if [ -r "$Q/scheduler" ] && [ -w "$Q/scheduler" ]; then
        AVAIL=$(cat "$Q/scheduler")
        for PREF in mq-deadline deadline noop none; do
          if echo "$AVAIL" | grep -qw "$PREF"; then
            safe_write "$Q/scheduler" "$PREF"
            break
          fi
        done
      fi
    fi
  done

  # -----------------------------------------------------------------
  # 4. Dynamic CPU Governor Check (ROOT ONLY)
  # Prefers schedutil (or interactive) for fast touch-to-ramp latency
  # -----------------------------------------------------------------
  echo "[4] CPU Governor Check"
  for GOV_DIR in /sys/devices/system/cpu/cpu*/cpufreq; do
    if [ -r "$GOV_DIR/scaling_available_governors" ] && [ -w "$GOV_DIR/scaling_governor" ]; then
      AVAIL_G=$(cat "$GOV_DIR/scaling_available_governors")
      if echo "$AVAIL_G" | grep -qw "schedutil"; then
        safe_write "$GOV_DIR/scaling_governor" "schedutil"
      elif echo "$AVAIL_G" | grep -qw "interactive"; then
        safe_write "$GOV_DIR/scaling_governor" "interactive"
      fi
    fi
  done

  # -----------------------------------------------------------------
  # 5. Touch Driver Inspection (Read-Only Safety Check)
  # Detects known touch vendor nodes without risky blind writes
  # -----------------------------------------------------------------
  echo "[5] Touch Controller Detection"
  FOUND=0
  for NODE in /sys/touchpanel/* /proc/touchpanel/* /sys/devices/platform/*touch*; do
    if [ -e "$NODE" ]; then
      echo "  [INFO] Found: $NODE"
      FOUND=1
    fi
  done
  [ "$FOUND" = "0" ] && echo "  [INFO] Standard HID/input stack (no vendor sysfs exposed)"

  # -----------------------------------------------------------------
  # 6. Snappy Animation Scales (paired with backup)
  # -----------------------------------------------------------------
  if [ "$FIRST_RUN" = "1" ]; then
    echo "settings put global window_animation_scale $(settings get global window_animation_scale)" >> "$BACKUP"
    echo "settings put global transition_animation_scale $(settings get global transition_animation_scale)" >> "$BACKUP"
    echo "settings put global animator_duration_scale $(settings get global animator_duration_scale)" >> "$BACKUP"
  fi
  settings put global window_animation_scale 0.5
  settings put global transition_animation_scale 0.5
  settings put global animator_duration_scale 0.5
  echo ""
  echo "Status: Complete"
} > "$LOGFILE"

[ -f "$BACKUP" ] && chmod 0755 "$BACKUP"
chmod 0644 "$LOGFILE"
