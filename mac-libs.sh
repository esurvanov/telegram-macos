#!/usr/bin/env bash
set -euo pipefail
export CMAKE_POLICY_VERSION_MINIMUM=3.5 HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK=1
brew install -q cmake ninja meson nasm yasm autoconf automake libtool pkg-config
if [ "$(uname -m)" = arm64 ]; then arch -x86_64 /usr/bin/true 2>/dev/null || sudo softwareupdate --install-rosetta --agree-to-license; fi
git -C submodules/tg_owt submodule update -q --init --recursive --depth 1
git -C submodules/telegram-ios submodule update -q --init -- third-party/libvpx/libvpx third-party/dav1d/dav1d
python3 - <<'P'
from pathlib import Path
p = Path("scripts/configure_frameworks.sh"); s = p.read_text()
for old, new in {"arraylength=${#libs[@]}": "arraylength=10"}.items():
    assert s.count(old) == 1, old
    s = s.replace(old, new)
kept = [l for l in s.splitlines() if not any(w in l for w in ("telegram-api python3", "flat-serialization python3", "lean-sync-core python3", " tlottie sh", " tinyasr sh", " litehtml-parser sh"))]
assert len(s.splitlines()) - len(kept) == 6
p.write_text("\n".join(kept) + "\n")
P
bash scripts/configure_frameworks.sh
git checkout -q scripts/configure_frameworks.sh
ls submodules/tgcalls/SharedHeaders; du -sh core-xprojects/*/build
