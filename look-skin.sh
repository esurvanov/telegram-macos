#!/usr/bin/env bash
set -uo pipefail
out=$1; mkdir -p "$out" /tmp/sample; app=packages/TelegramHost/.build/debug/Telegram
export TG_OFFLINE_SEED_MESSAGES=1 SWIFT_BACKTRACE=enable=no
shot() { local root=$1 name=$2; shift 2; HOME="/tmp/home-$root" timeout 170 "$app" --root "/tmp/root-$root" --day --sample /tmp/sample --size 1000,1400 "$@" --shot "$out/$root-$name.png" --tree "$out/$root-$name.json" > "$out/$root-$name.log" 2>&1; echo "$root-$name: exit $?"; }
mkdir -p /tmp/home-builtin /tmp/home-desktop
shot desktop choose --open settings.appearance --wait 6 --tap skin.tdesktop --wait 90
echo "saved choice:"; grep -rlaE "tdesktop" /tmp/home-desktop /tmp/root-desktop 2>/dev/null | head; grep -rhaoE ".{0,40}\.selected.{0,60}" /tmp/home-desktop 2>/dev/null | tr -cd '[:print:]\n' | head -5
for look in builtin desktop; do
  ( shot "$look" appearance --open settings.appearance --wait 20
    shot "$look" page --open settings.general --wait 20
    shot "$look" window --open settings.logout --wait 20 ) &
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
