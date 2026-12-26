import subprocess, sys
from pathlib import Path
sys.path.insert(0, str(Path("packages/TelegramHost").resolve()))
import build
ready = build.LIBRARY / "libloom_gpui.so"
if not ready.is_file():
    build.run("cargo", "rustc", "--locked", "--release", "--lib", "--crate-type", "cdylib", "--features", "capture", "--target-dir", build.LIBRARY.parent, cwd=build.WINDOW)
build.run(sys.executable, "-I", build.OFFICIAL_SKINS.with_name("pack.py"), "--official", cwd=build.ROOT)
print("skins:", sorted(path.name for path in build.OFFICIAL_SKINS.iterdir()))
linked = subprocess.run(["ldd", "packages/TelegramHost/.build/debug/Telegram"], capture_output=True, text=True).stdout
missing = [line.strip() for line in linked.splitlines() if "not found" in line]
sys.exit("missing: " + "; ".join(missing) if missing else 0)
