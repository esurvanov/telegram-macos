import os, subprocess, sys
from pathlib import Path
sys.path.insert(0, str(Path("packages/TelegramHost").resolve()))
import build
folder = build.ROOT / "packages/ChatListUI"
rows = folder / "Sources/ChatListUI/ChatListLoomRowsCache.swift"
folders = build.variables(Path.home() / "engine")
def test(name):
    command = ["swift", "test", "--manifest-cache", "none", "--jobs", "4", "--filter", "ChatListLoomRowsTests", "-Xswiftc", "-use-ld=lld", "-Xlinker", "-z", "-Xlinker", "nostart-stop-gc", "-Xlinker", "-lfreetype", "-Xlinker", "-lfontconfig"]
    result = subprocess.run(command, cwd=folder, env=os.environ | folders, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, encoding="utf-8", errors="replace")
    lines = [l[:260] for l in result.stdout.splitlines() if any(w in l for w in ("error:", "Executed", "XCTAssert", "fatal"))] or result.stdout.splitlines()[-25:]
    print(result.stdout[-9000:], flush=True)
    print(f"::notice title={name} exit {result.returncode}::" + "\n".join(lines[-25:]).replace("%", "%25").replace("\n", "%0A"), flush=True)
    return result.returncode
if test("with the fix"): sys.exit(1)
source = rows.read_text()
broken = source.replace("order.dropFirst(start).prefix(preloadLimit)", "order.prefix(preloadLimit)")
assert broken != source
rows.write_text(broken)
sys.exit(0 if test("fix taken out") else 1)
