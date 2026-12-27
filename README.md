# Smooth Touch Optimizer v2.0.0 (Root Engine)
**Made by `nfc_badal`**

Upgraded from a basic settings tweak into a true **root-only** system optimizer built for low-end Android devices—every core optimization below requires root and cannot be replicated via ADB or Developer Options.

## Root-Only Features
1. **Compositor Priority Boost:** Raises `surfaceflinger` (`-12`) and `system_server` (`-4`) scheduling priority via `renice` to reduce frame drops under heavy load.
2. **Kernel VM & Dirty-Page Tuning:** Tunes `/proc/sys/vm/*` (`swappiness`, `vfs_cache_pressure`, `dirty_ratio`, `dirty_background_ratio`, writeback timers) to cut low-RAM stutter.
3. **Block I/O Scheduler & Read-Ahead:** Dynamically checks `mmcblk0` / `sda`, sets `read_ahead_kb=256`, disables `iostats`/`add_random` overhead, and selects low-latency schedulers (`mq-deadline` / `deadline` / `noop` / `none`) only if supported by your kernel.
4. **CPU Governor Selection:** Checks available governors per CPU cluster and selects `schedutil` (or `interactive`) for faster frequency ramp on touch.
5. **Systemless `resetprop` (`system.prop`):** Caps input event queue pressure (`windowsmgr.max_events_per_sec=60`), enables SurfaceFlinger HW latch hints, and disables unnecessary debug/profiler tracing.
6. **Full Automatic Rollback:** Records original kernel & animation values on first run into `/data/local/tmp/smooth_touch_v2_backup.sh` and restores them cleanly on uninstall.

## Verify After Reboot
```sh
cat /data/local/tmp/smooth_touch_optimizer.log
```

## Safety Note
True hardware **touch sampling rate (Hz)** is controlled inside the vendor kernel/firmware driver. Rather than blindly writing unknown `/sys` nodes (which can freeze touchscreens or cause bootloops), this module safely inspects and logs detected touch nodes while focusing on universal, proven root-level smoothness tweaks.
