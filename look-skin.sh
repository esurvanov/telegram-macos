#!/usr/bin/env bash
set -uo pipefail
out=$1; mkdir -p "$out" /tmp/sample; app=packages/TelegramHost/.build/debug/Telegram
export TG_OFFLINE_SEED_MESSAGES=1 SWIFT_BACKTRACE=enable=no
shot() { local root=$1 name=$2; shift 2; HOME="/tmp/home-$root" timeout 170 "$app" --root "/tmp/root-$root" --day --sample /tmp/sample --size 1000,1400 "$@" --shot "$out/$root-$name.png" --tree "$out/$root-$name.json" > "$out/$root-$name.log" 2>&1; echo "$root-$name: exit $?"; }
mkdir -p /tmp/home-builtin /tmp/home-desktop /tmp/home-longer
( shot desktop choose --open settings.appearance --wait 6 --tap skin.tdesktop --wait 15 ) &
( shot longer choose --open settings.appearance --wait 6 --tap skin.tdesktop --wait 45 ) &
wait
for look in desktop longer; do
  echo "== $look log"; grep -v "no such table" "$out/$look-choose.log" | tail -n 25 | cut -c1-400
  echo "== $look files"; find "/tmp/home-$look" "/tmp/root-$look" -type f -size -3000k \( -iname "*.plist" -o -ipath "*skin*" -o -iname "*setting*" -o -iname "*default*" \) | head -20
  echo "== $look choice"; grep -rlaE "Skins\.default\.selected" "/tmp/home-$look" "/tmp/root-$look" ~/.config 2>/dev/null | head -5
done
for look in builtin desktop; do
  ( shot "$look" appearance --open settings.appearance --wait 8
    shot "$look" page --open settings.general --wait 8
    shot "$look" window --open settings.logout --wait 8 ) &
done; wait
[ -f "$out/desktop-window.png" ] || { tail -n 5 "$out"/*.log; exit 1; }
python3 - "$out" <<'P'
import difflib, json, os, sys
from collections import Counter
from PIL import Image, ImageChops
out = sys.argv[1]
lines = lambda name: json.dumps(json.load(open(os.path.join(out, name + ".json"))), indent=0, sort_keys=True, ensure_ascii=False).splitlines()
for name in ("appearance", "page", "window"):
    a, b = lines("builtin-" + name), lines("desktop-" + name)
    changed = [l for l in difflib.unified_diff(a, b, n=0, lineterm="") if l[:1] in "+-" and l[:3] not in ("+++", "---")] if len(a) < 40000 else []
    p, q = (Image.open(os.path.join(out, f"{look}-{name}.png")).convert("RGB") for look in ("builtin", "desktop"))
    diff = ImageChops.difference(p, q)
    share = sum(1 for v in diff.convert("L").resize((250, 350)).getdata() if v > 2) / 87500
    print(f"== {name}: tree lines changed {len(changed)}, picture changed {share:.1%}, box {diff.getbbox()} of {p.size}")
    print(" | ".join(changed[:14])[:900])
    for look, picture in (("builtin", p), ("desktop", q)):
        print(look, [("%02x%02x%02x" % c, n) for c, n in Counter(picture.resize((250, 350), 0).getdata()).most_common(6)])
P
