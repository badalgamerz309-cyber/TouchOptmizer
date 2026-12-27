#!/system/bin/sh
# Smooth Touch Optimizer v3.0.0 — Shared applier (boot & WebUI)
# Made by nfc_badal

MODDIR="/data/adb/modules/smooth_touch_optimizer"
[ -d "$MODDIR" ] || MODDIR=${0%/*}

CONFIG="$MODDIR/config.prop"
BACKUP="$MODDIR/backup.sh"
LOGFILE="$MODDIR/status.log"

# Defaults
PROFILE=balanced
ANIM_SCALE=0.75
VM_TUNE=1
IO_TUNE=1
CPU_GOV=1
SF_PRIO=balanced

[ -f "$CONFIG" ] && . "$CONFIG"

# Persistent backup inside module folder (safe from /data/local/tmp cleaners)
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
  echo "=== Smooth Touch Optimizer v3.0.0 (by nfc_badal) ==="
  echo "Applied: $(date)"
  echo "Profile: $PROFILE | Anim: ${ANIM_SCALE}x | SF Priority: $SF_PRIO"
  echo "Device: $(getprop ro.product.model) | Android $(getprop ro.build.version.release)"
  echo ""

  # 1. Balanced Compositor Priority (never starves 3D game threads)
  echo "[1] Compositor Priority"
  SF_NICE=-4
  SYS_NICE=-2
  if [ "$SF_PRIO" = "smooth" ]; then
    SF_NICE=-6; SYS_NICE=-3
  elif [ "$SF_PRIO" = "gaming" ]; then
    SF_NICE=-2; SYS_NICE=0
  fi
  SF_PID=$(pidof surfaceflinger)
  [ -n "$SF_PID" ] && renice -n "$SF_NICE" -p "$SF_PID" 2>/dev/null && echo "  [OK] surfaceflinger ($SF_PID) -> nice $SF_NICE"
  SYS_PID=$(pidof system_server)
  [ -n "$SYS_PID" ] && renice -n "$SYS_NICE" -p "$SYS_PID" 2>/dev/null && echo "  [OK] system_server ($SYS_PID) -> nice $SYS_NICE"

  # 2. Kernel VM Tuning
  if [ "$VM_TUNE" = "1" ]; then
    echo "[2] Kernel VM Tuning"
    if [ "$PROFILE" = "gaming" ]; then
      safe_write /proc/sys/vm/swappiness 40
      safe_write /proc/sys/vm/vfs_cache_pressure 60
    else
      safe_write /proc/sys/vm/swappiness 60
      safe_write /proc/sys/vm/vfs_cache_pressure 80
    fi
    safe_write /proc/sys/vm/dirty_background_ratio 5
    safe_write /proc/sys/vm/dirty_ratio 15
    safe_write /proc/sys/vm/dirty_writeback_centisecs 300
    safe_write /proc/sys/vm/dirty_expire_centisecs 1000
  fi

  # 3. Block I/O Scheduler & Read-Ahead
  if [ "$IO_TUNE" = "1" ]; then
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
  fi

  # 4. CPU Governor Check
  if [ "$CPU_GOV" = "1" ]; then
    echo "[4] CPU Governor"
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
  fi

  # 5. Fluid Animation Scales (iOS-like feel = 0.75x default)
  if [ "$FIRST_RUN" = "1" ]; then
    echo "settings put global window_animation_scale $(settings get global window_animation_scale)" >> "$BACKUP"
    echo "settings put global transition_animation_scale $(settings get global transition_animation_scale)" >> "$BACKUP"
    echo "settings put global animator_duration_scale $(settings get global animator_duration_scale)" >> "$BACKUP"
  fi
  settings put global window_animation_scale "$ANIM_SCALE"
  settings put global transition_animation_scale "$ANIM_SCALE"
  settings put global animator_duration_scale "$ANIM_SCALE"
  echo "[5] Animation Scale -> ${ANIM_SCALE}x"
  echo "Status: Complete"
} > "$LOGFILE"

[ -f "$BACKUP" ] && chmod 0755 "$BACKUP"
chmod 0644 "$LOGFILE"
