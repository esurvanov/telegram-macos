#!/usr/bin/env bash
set -euo pipefail
sudo rm -f /var/lib/man-db/auto-update
sudo apt-get update -qq
sudo apt-get install -yqq --no-install-recommends libasound2t64 libpulse0 libpipewire-0.3-0t64 libglib2.0-0t64 libgbm1 libdrm2 libegl1 libgl1 \
  libx11-6 libxcomposite1 libxdamage1 libxext6 libxfixes3 libxrandr2 libxtst6 libfontconfig1 libfreetype6 libxkbcommon0 libxkbcommon-x11-0 \
  libxcb1 libwayland-client0 libx11-xcb1 libxcb-randr0 libxcb-xfixes0 mesa-vulkan-drivers fonts-dejavu-core fonts-noto-core fonts-noto-color-emoji python3-pil > /dev/null
missing=$(LD_LIBRARY_PATH="$HOME/swift-run" ldd packages/TelegramHost/.build/debug/Telegram | grep "not found" || true)
[ -z "$missing" ] || { echo "missing: $missing"; exit 1; }
sudo mkdir -p /usr/local/lib/swift/linux
sudo cp -a "$HOME"/swift-run/. /usr/local/lib/swift/linux/
