#!/usr/bin/env bash
set -euo pipefail
git config --global core.longpaths true
git config --global url."https://github.com/".insteadOf "git@github.com:"
git submodule update -q --init --depth 1 -- packages/Loom third-party/widget-sandbox submodules/tlottie submodules/libprisma submodules/tinyasr submodules/tg_owt submodules/tgcalls
[ "${1:-}" != calls ] || git -C submodules/tg_owt submodule update -q --init --recursive --depth 1
rm -rf submodules/telegram-ios
git clone -q --filter=blob:none --single-branch --branch loom-macos-pin https://github.com/TelegramMessenger/Telegram-iOS.git submodules/telegram-ios
git -C submodules/telegram-ios submodule update -q --init -- third-party/mtproto-engine third-party/td/td
