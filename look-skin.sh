#!/usr/bin/env bash
set -uo pipefail
out=$1; mkdir -p "$out" /tmp/sample; app=packages/TelegramHost/.build/debug/Telegram
export TG_OFFLINE_SEED_MESSAGES=1 SWIFT_BACKTRACE=enable=no
python3 -B - <<'R'
import sys
from pathlib import Path
sys.path.insert(0, "packages/TelegramHost")
import build
output = Path("packages/TelegramHost/.build/debug").resolve()
for file in build.files(Path("/none")): build.place(file, output)
build.copy_plane(output)
print("skins:", sorted(path.name for path in (output / "OfficialSkins").iterdir()))
R
note() { echo "::notice title=$1::$(printf '%s' "$2" | head -c 3000 | sed 's/%/%25/g' | awk 'NR>1{printf "%%0A"}{printf "%s",$0}')"; }
shot() {
  local root=$1 name=$2 home="/tmp/home-$1"; shift 2; mkdir -p "$home"
  HOME=$home XDG_CONFIG_HOME=$home XDG_DATA_HOME=$home XDG_CACHE_HOME=$home timeout 150 "$app" --root "/tmp/root-$root" --day --sample /tmp/sample --size 1000,1400 "$@" \
    --shot "$out/$root-$name.png" --tree "$out/$root-$name.json" > "$out/$root-$name.log" 2>&1
  echo "$root-$name: exit $?" | tee -a "$out/exits.txt"
}
shot desktop warm --open settings.appearance --wait 100
shot desktop choose --open settings.appearance --wait 45 --tap skin.tdesktop --wait 45
shot builtin choose --open settings.appearance --wait 10
note "helpers" "$(sysctl kernel.apparmor_restrict_unprivileged_userns 2>&1; for f in LoomCompileService LoomAssetService; do p=packages/TelegramHost/.build/debug/$f; ls -ld "$p" 2>&1; readelf -d "$p" | grep -iE 'runpath|rpath'; env -u LD_LIBRARY_PATH ldd "$p" | grep 'not found'; done; sudo dmesg | grep -iE 'loom|telegram|apparmor|seccomp' | tail -6)"
note "log" "$(grep -v 'no such table' "$out/desktop-choose.log" | tail -n 15 | cut -c1-300)"
note "cards" "$(python3 -c 'import json,sys
for f in sys.argv[1:]: print(f.split("/")[-1], sorted({e["id"] for e in json.load(open(f)) if str(e.get("id","")).startswith(("skin","createSkin"))}))' "$out"/*-warm.json "$out"/*-choose.json 2>&1)"
note "choice" "$(find /tmp/home-desktop -type f -size -500k \( -iname '*.plist' -o -iname '*.conf' \) | while read -r f; do echo "$f"; strings -n 4 "$f" | grep -iE -A1 'skin' | head -8; done)"
for look in builtin desktop; do
  ( shot "$look" page --open settings.general --wait 10; shot "$look" window --open settings.logout --wait 10 ) &
done; wait
note "exits" "$(cat "$out/exits.txt")"
python3 - "$out" > "$out/report.txt" 2>&1 <<'P'
import json, os, sys
from collections import Counter
from PIL import Image, ImageChops
out = sys.argv[1]
for name in ("choose", "page", "window"):
    try:
        p, q = (Image.open(os.path.join(out, f"{look}-{name}.png")).convert("RGB") for look in ("builtin", "desktop"))
        diff = ImageChops.difference(p, q)
        share = sum(1 for v in diff.convert("L").resize((250, 350)).getdata() if v > 2) / 87500
        print(f"{name}: picture changed {share:.1%}, box {diff.getbbox()} of {p.size}")
        for look, picture in (("builtin", p), ("desktop", q)):
            print(" ", look, " ".join("%02x%02x%02x:%d" % (*c, n) for c, n in Counter(picture.resize((250, 350), 0).getdata()).most_common(6)))
        a, b = (json.load(open(os.path.join(out, f"{look}-{name}.json"))) for look in ("builtin", "desktop"))
        key = lambda e: json.dumps({k: v for k, v in e.items() if k not in ("id", "parent")}, sort_keys=True, ensure_ascii=False)
        x, y = Counter(map(key, a)), Counter(map(key, b))
        print("  elements", len(a), len(b), "only builtin", sum((x - y).values()), "only desktop", sum((y - x).values()))
    except Exception as error: print(name, repr(error))
P
cat "$out/report.txt"; note "report" "$(cat "$out/report.txt")"
[ -f "$out/desktop-window.png" ]
