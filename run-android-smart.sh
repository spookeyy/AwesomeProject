#!/bin/bash
set -e

# List connected devices
DEVICES=$(adb devices | grep -w "device" | awk '{print $1}')

# Prefer Wi-Fi device if found
WIFI_DEVICE=$(echo "$DEVICES" | grep -E "^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+:[0-9]+$" || true)

if [ -n "$WIFI_DEVICE" ]; then
  echo "📡 Using Wi-Fi device: $WIFI_DEVICE"
  adb -s "$WIFI_DEVICE" reverse tcp:8081 tcp:8081 || true
  yarn react-native run-android --deviceId "$WIFI_DEVICE"
else
  # Fallback to USB
  USB_DEVICE=$(echo "$DEVICES" | head -n 1)
  if [ -n "$USB_DEVICE" ]; then
    echo "🔌 Using USB device: $USB_DEVICE"
    adb -s "$USB_DEVICE" reverse tcp:8081 tcp:8081 || true
    yarn react-native run-android --deviceId "$USB_DEVICE"
  else
    echo "❌ No devices found!"
    exit 1
  fi
fi

