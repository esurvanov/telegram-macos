#!/usr/bin/env bash
set -uo pipefail
out=$1; mkdir -p "$out" /tmp/sample; app=packages/TelegramHost/.build/debug/Telegram
export TG_OFFLINE_SEED_MESSAGES=1 SWIFT_BACKTRACE=enable=no
shot() { local root=$1 name=$2; shift 2; timeout 150 "$app" --root "/tmp/root-$root" --day --sample /tmp/sample --size 1000,1400 "$@" --shot "$out/$root-$name.png" --tree "$out/$root-$name.json" > "$out/$root-$name.log" 2>&1; echo "$root-$name: exit $?"; }
shot desktop choose --open settings.appearance --wait 6 --tap skin.tdesktop --wait 15
for look in builtin desktop; do
  shot "$look" page --open settings.general --wait 6
  shot "$look" window --open settings.logout --wait 6
done
ls -la "$out"; tail -n 5 "$out"/*.log
[ -f "$out/desktop-window.png" ] || exit 1
python3 - "$out" <<'P'
import json, sys, os
out = sys.argv[1]
def lines(name):
    path = os.path.join(out, name + ".json")
    if not os.path.exists(path): return None
    return json.dumps(json.load(open(path)), indent=0, sort_keys=True, ensure_ascii=False).splitlines()
choose = lines("desktop-choose") or []
print("skin ids:", sorted({l.strip() for l in choose if "skin." in l})[:20])
for name in ("page", "window"):
    a, b = lines("builtin-" + name), lines("desktop-" + name)
    if a is None or b is None: print(name, "no tree"); continue
    print(name, "lines", len(a), len(b), "same" if a == b else "different")
P
sha256sum "$out"/*.png
