#!/system/bin/sh
# Smooth Touch Optimizer v3.0.0 — Made by nfc_badal
MODDIR=${0%/*}
BACKUP="$MODDIR/backup.sh"

if [ -f "$BACKUP" ]; then
  sh "$BACKUP" 2>/dev/null
fi
# Fallback if backup was missing
rm -f "$MODDIR/backup.sh" "$MODDIR/status.log"
