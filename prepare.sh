#!/usr/bin/env bash
set -euo pipefail
sudo rm -rf /usr/share/dotnet /usr/local/lib/android /opt/ghc /opt/hostedtoolcache/CodeQL
sudo apt-get update -qq
sudo apt-get install -yqq clang-18 lld-18 llvm-18 cmake ninja-build meson nasm gperf make perl pkg-config gcc \
  libasound2-dev libpulse-dev libpipewire-0.3-dev libglib2.0-dev libgbm-dev libdrm-dev libegl-dev libgl-dev zlib1g-dev \
  libx11-dev libxcomposite-dev libxdamage-dev libxext-dev libxfixes-dev libxrandr-dev libxtst-dev \
  libfontconfig-dev libfreetype-dev libxkbcommon-dev libxkbcommon-x11-dev libxcb1-dev libwayland-dev libx11-xcb-dev libxcb-randr0-dev libxcb-xfixes0-dev \
  mesa-vulkan-drivers fonts-dejavu-core fonts-noto-core fonts-noto-color-emoji python3-pil tesseract-ocr tesseract-ocr-eng libcurl4-openssl-dev libxml2-dev libncurses-dev libwebkit2gtk-4.1-dev > /dev/null
git config --global url."https://github.com/".insteadOf "git@github.com:"
if [ "${1:-}" = swift ]; then
  curl -fsSL --retry 5 https://download.swift.org/swift-6.4.4-release/ubuntu2404/swift-6.4.4-RELEASE/swift-6.4.4-RELEASE-ubuntu24.04.tar.gz | sudo tar -xz --strip-components=2 -C /usr/local
  hash -r; /usr/local/bin/swift --version
fi
git submodule update -q --init --depth 1 -- packages/Loom third-party/widget-sandbox submodules/tlottie submodules/libprisma submodules/tinyasr submodules/tg_owt submodules/tgcalls
git -C submodules/tg_owt submodule update -q --init --recursive --depth 1
rm -rf submodules/telegram-ios
git clone -q --filter=blob:none --single-branch --branch loom-macos-pin https://github.com/TelegramMessenger/Telegram-iOS.git submodules/telegram-ios
git -C submodules/telegram-ios submodule update -q --init -- third-party/mtproto-engine third-party/td/td
df -h / | tail -1
