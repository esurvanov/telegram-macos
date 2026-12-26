#!/usr/bin/env bash
set -uo pipefail
out=$1; mkdir -p "$out" /tmp/sample; app=packages/TelegramHost/.build/debug/Telegram
export TG_OFFLINE_SEED_MESSAGES=1 TG_OFFLINE_SEED_STORIES=1 SWIFT_BACKTRACE=enable=no
shot() { local name=$1; shift; timeout 120 "$app" --root "/tmp/root-$name" --sample /tmp/sample --size 1280,800 "$@" --shot "$out/$name.png" --tree "$out/$name.json" > "$out/$name.log" 2>&1; echo "$name: exit $?"; }
shot main-day --day
shot main-night --night
shot settings --day --open settings.general
shot chat --day --open chat.screen
timeout 5400 python3 -B packages/TelegramHost/pages.py --output "$out/pages.md" > "$out/pages.log" 2>&1; echo "pages: exit $?"
timeout 5400 python3 -B packages/TelegramHost/pages.py --click --output "$out/click.md" > "$out/click.log" 2>&1; echo "click: exit $?"
ls -la "$out"
