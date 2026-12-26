import subprocess, sys
from pathlib import Path
sys.path.insert(0, str(Path("packages/TelegramHost").resolve()))
import build
folder, skins = build.ROOT / "packages/AppWiring", build.ROOT / "packages/SettingsUI/Sources/SettingsUI/TelegramSkins.swift"
folders = build.variables(Path.home() / "engine")
def test(name):
    command = ["swift", "test", "--manifest-cache", "none", "--jobs", "4", "--filter", "SkinWiringTests", "-Xswiftc", "-use-ld=lld", "-Xlinker", "-z", "-Xlinker", "nostart-stop-gc", "-Xlinker", "-lfreetype", "-Xlinker", "-lfontconfig"]
    import os
    result = subprocess.run(command, cwd=folder, env=os.environ | folders, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, encoding="utf-8", errors="replace")
    lines = [l[:260] for l in result.stdout.splitlines() if any(w in l for w in ("error:", "Executed", "Test Case", "XCTAssert", "fatal"))] or result.stdout.splitlines()[-25:]
    text = "\n".join(lines[-25:])
    print(result.stdout[-6000:], flush=True)
    print(f"::notice title={name} exit {result.returncode}::" + text.replace("%", "%25").replace("\n", "%0A"), flush=True)
    return result.returncode
good = test("with the fix")
if good: sys.exit(1)
source = skins.read_text()
broken = source.replace(" + LoomSkinHost.installChrome(resolver, watcher)", "")
assert broken != source
skins.write_text(broken)
sys.exit(0 if test("fix taken out") else 1)
