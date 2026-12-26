import os, subprocess, sys
from pathlib import Path
sys.path.insert(0, str(Path("packages/TelegramHost").resolve()))
import build
if build.SYSTEM == "Darwin":
    import mac
    os.environ |= {"MACOSX_DEPLOYMENT_TARGET": mac.DEPLOYMENT, "LOOM_PORTABLE": "1"}
sys.stdout.reconfigure(encoding="utf-8", errors="replace")
engine = Path(sys.argv[1]).resolve()
package, skins = build.ROOT / "packages/AppWiring", build.ROOT / "packages/SettingsUI/Sources/SettingsUI/TelegramSkins.swift"
folders = build.variables(engine)
flags = [*mac.FLAGS, "-Xlinker", "-rpath", "-Xlinker", build.LIBRARY] if build.SYSTEM == "Darwin" else build.VISUAL_STUDIO
def test(name, tries=3):
    with build.short_folder(package / ".build") as short:
        done = subprocess.run([str(c) for c in ("swift", "test", "--manifest-cache", "none", "--filter", "SkinWiringTests", *short, *flags)], cwd=package, env=os.environ | folders, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if b"being used by another process" in done.stdout and tries: return test(name, tries - 1)
    text = done.stdout.decode("utf-8", "replace"); print(text[-8000:], flush=True)
    lines = [l[:260] for l in text.splitlines() if any(w in l for w in ("error:", "Executed", "Test Case", "fatal")) and "Command line" not in l and "(error:" not in l][-22:] or text.splitlines()[-22:]
    print(f"::notice title={name} exit {done.returncode}::" + "\n".join(lines).replace("%", "%25").replace("\r", "").replace("\n", "%0A"), flush=True)
    return done.returncode
if test("with the fix"): sys.exit(1)
source = skins.read_text(encoding="utf-8"); broken = source.replace(" + LoomSkinHost.installChrome(resolver, watcher)", ""); assert broken != source
skins.write_text(broken, encoding="utf-8", newline="\n")
sys.exit(0 if test("fix taken out") else 1)
