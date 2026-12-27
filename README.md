# Smooth Touch Optimizer (Low-End)
**Made by `nfc_badal`**

A safe, systemless Magisk module tuned to reduce touch-event CPU pressure and improve UI scrolling smoothness on low-end Android devices.

## What It Actually Does
- Caps queued input events per second (`windowsmgr.max_events_per_sec=60`) so weaker CPUs aren't overloaded during fast swipes.
- Applies conservative SurfaceFlinger & fling tuning via `system.prop` (automatically reverted if disabled/uninstalled).
- Sets `0.5x` system animation scales after boot (`service.sh`) and backs up your original values so `uninstall.sh` restores them cleanly.
- Writes a status log to `/data/local/tmp/smooth_touch_optimizer.log`.

## Important Note
True hardware **touch sampling rate (Hz)** is locked in the kernel/touchscreen firmware and differs by chip (Goodix, FocalTech, Novatek, etc.). This module avoids blindly writing unknown `/sys` nodes that could freeze your touchscreen and focuses on safe, universal input & frame-pacing tweaks.
