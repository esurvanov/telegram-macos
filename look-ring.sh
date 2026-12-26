#!/usr/bin/env bash
set -uo pipefail
out=$1; mkdir -p "$out" /tmp/sample /tmp/home; app=$PWD/packages/TelegramHost/.build/debug/Telegram
sudo apt-get install -yqq xvfb openbox xterm xdotool imagemagick x11-utils > /dev/null
python3 -B - <<'R'
import sys
from pathlib import Path
sys.path.insert(0, "packages/TelegramHost")
import build
output = Path("packages/TelegramHost/.build/debug").resolve()
for file in build.files(Path("/none")): build.place(file, output)
build.copy_plane(output)
R
note() { echo "::notice title=$1::$(printf '%s' "$2" | head -c 3000 | sed 's/%/%25/g' | awk 'NR>1{printf "%%0A"}{printf "%s",$0}')"; }
sed 's#<focusNew>yes</focusNew>#<focusNew>no</focusNew>#' /etc/xdg/openbox/rc.xml > /tmp/rc.xml
export DISPLAY=:77 TG_OFFLINE_SEED_MESSAGES=1 SWIFT_BACKTRACE=enable=no HOME=/tmp/home XDG_CONFIG_HOME=/tmp/home XDG_DATA_HOME=/tmp/home XDG_CACHE_HOME=/tmp/home
unset WAYLAND_DISPLAY
Xvfb :77 -screen 0 1500x900x24 > /dev/null 2>&1 & sleep 2
openbox --config-file /tmp/rc.xml > "$out/openbox.log" 2>&1 & sleep 1
xterm -T other -geometry 40x10+1080+40 > /dev/null 2>&1 & sleep 2
other=$(xdotool search --name '^other$' | head -1); xdotool windowfocus --sync "$other"
"$app" --root /tmp/root --day --sample /tmp/sample --size 1000,800 > "$out/app.log" 2>&1 & pid=$!
for i in $(seq 1 90); do window=$(xdotool search --onlyvisible --name Telegram | head -1); [ -n "$window" ] && break; sleep 1; done
state() { echo "$1 window=$window other=$other focus=$(xdotool getwindowfocus) alive=$(kill -0 $pid 2>/dev/null && echo yes)" | tee -a "$out/state.txt"; import -window root "$out/$1.png"; }
sleep 40; state behind-1; sleep 5; state behind-2
xdotool windowactivate --sync "$window"; sleep 2; state front-1; sleep 1; state front-2
xdotool windowactivate --sync "$other"; sleep 3; state again-1; sleep 3; state again-2
note state "$(cat "$out/state.txt"; tail -5 "$out/app.log" | cut -c1-300)"
kill $pid; [ -f "$out/again-2.png" ]
