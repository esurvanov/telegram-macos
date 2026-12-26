import subprocess, sys
title, command = sys.argv[1], sys.argv[2:]
done = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
text = done.stdout.decode("utf-8", "replace")
sys.stdout.reconfigure(encoding="utf-8", errors="replace")
print(text[-60000:])
lines = text.splitlines()
errors = [l for l in lines if "error" in l.lower() or "not found" in l.lower() or "missing" in l.lower()][:12] if done.returncode else []
note = "\n".join(l[:300] for l in [f"exit {done.returncode}", *errors, "--", *lines[-12:]])
print(f"::notice title={title}::" + note.replace("%", "%25").replace("\r", "").replace("\n", "%0A"), flush=True)
sys.exit(done.returncode)
