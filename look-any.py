import json, os, subprocess, sys
from pathlib import Path
program, out = Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve()
work = out.parent / "work"
for folder in (out, work / "sample"): folder.mkdir(parents=True, exist_ok=True)
def shot(root, name, *more, limit=240):
    home = work / f"home-{root}"; home.mkdir(exist_ok=True)
    env = os.environ | {"TG_OFFLINE_SEED_MESSAGES": "1", "SWIFT_BACKTRACE": "enable=no"} | ({} if os.name == "nt" else {"HOME": str(home), "CFFIXED_USER_HOME": str(home)})
    command = [program, "--root", work / f"root-{root}", "--day", "--sample", work / "sample", "--size", "1000,1400", *more, "--shot", out / f"{root}-{name}.png", "--tree", out / f"{root}-{name}.json"]
    with open(out / f"{root}-{name}.log", "wb") as log:
        try: code = subprocess.run([str(c) for c in command], env=env, stdout=log, stderr=log, timeout=limit).returncode
        except subprocess.TimeoutExpired: code = "too long"
    return f"{root}-{name}: exit {code}"
def note(title, text): print(f"::notice title={title}::" + text[:3500].replace("%", "%25").replace("\r", "").replace("\n", "%0A"), flush=True)
done = []
pages = (("window", "settings.logout"), ("page", "settings.general"))
for name, page in pages: done.append(shot("builtin", name, "--open", page, "--wait", "10"))
done.append(shot("desktop", "warm", "--open", "settings.appearance", "--wait", "120"))
done.append(shot("desktop", "choose", "--open", "settings.appearance", "--wait", "45", "--tap", "skin.tdesktop", "--wait", "45"))
for name, page in pages: done.append(shot("desktop", name, "--open", page, "--wait", "15"))
note("exits", "\n".join(done))
for look in ("builtin", "desktop"):
    for name in ("window", "page"):
        file = out / f"{look}-{name}.json"
        parts = [str((x["id"], x["frame"], x.get("label", ""))) for x in json.loads(file.read_text(encoding="utf-8")) if str(x.get("id", "")).startswith("modal.")] if file.is_file() else ["no tree"]
        note(f"{look}-{name}", "\n".join(parts))
cards = out / "desktop-choose.json"
note("cards", str(sorted({str(x["id"]) for x in json.loads(cards.read_text(encoding="utf-8")) if str(x.get("id", "")).startswith("skin")})) if cards.is_file() else "none")
note("log", "\n".join(l[:250] for l in (out / "desktop-window.log").read_text(encoding="utf-8", errors="replace").splitlines()[-12:]))
sys.exit(0 if (out / "desktop-window.png").is_file() else 1)
