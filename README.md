# Smooth Touch Optimizer v3.0.0 (Fluid UI + WebUI)
**Made by `nfc_badal`**

Built for low-end Android devices with clean iOS-like smoothness, safe root-level tuning, and an integrated **KernelSU / APatch / Magisk WebUI**.

## Fixes in v3.0.0
1. **Removed `windowsmgr.max_events_per_sec=60`:** Eliminated the dead/conflicting cap so 90Hz/120Hz+ screens stay unrestricted.
2. **Persistent Module Backup:** Moved rollback backup and status log into `/data/adb/modules/smooth_touch_optimizer/` (`backup.sh` and `status.log`) so cleaners and cache wipes cannot erase it.
3. **Balanced `renice` Priorities:** Changed `surfaceflinger` from `-12` to `-4` and `system_server` from `-4` to `-2` by default (`Balanced` profile) so 3D games are never starved of CPU time.
4. **Added iOS-Inspired WebUI (`webroot/index.html`):** Live customization for **Balanced / Fluid UI / Gaming** profiles, animation scale (`0.25x`–`1.0x`), VM/I/O/Governor toggles, Dark Mode, accent colors, and live log viewer.
