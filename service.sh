#!/system/bin/sh
# Smooth Touch Optimizer v3.0.0 — Made by nfc_badal
MODDIR=${0%/*}

until [ "$(getprop sys.boot_completed)" = "1" ]; do
  sleep 2
done
sleep 5

sh "$MODDIR/apply.sh"
