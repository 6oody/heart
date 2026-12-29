"""Benchmark Heart against other tools on this PC: bench.py [heart.exe] [--raycast]
Same searches, fresh process each time, runs interleaved. Prints a Markdown table."""
import ctypes, statistics as st, subprocess as sp, sys, time, os
HEART = next((a for a in sys.argv[1:] if a.endswith(".exe")), r"H:\launcher-swap\heart\heart.exe")
GOZ = r"C:\Program Files\goz\goz.exe"
NOWIN = 0x08000000
def timed(cmd):
    t = time.perf_counter(); r = sp.run(cmd, capture_output=True, creationflags=NOWIN); return (time.perf_counter() - t) * 1000, r.stdout
Q = ["r", "report", "index.js", "steam", "vsc", "zzqx", "محمد", "ext:mp4", "config"]
print(f"| query | Heart ms | goz ms |\n|---|---:|---:|")
tot = {"h": [], "g": []}
for q in Q:
    h, g = [], []
    for _ in range(7):
        h.append(timed([HEART, "pipe-test", q])[0])
        if os.path.exists(GOZ): g.append(timed([GOZ, "-n", "500", q])[0])
    tot["h"].append(st.median(h)); tot["g"].append(st.median(g) if g else 0)
    print(f"| `{q}` | {st.median(h):.0f} | {st.median(g):.0f} |")
print(f"| **median of all** | **{st.median(tot['h']):.0f}** | **{st.median(tot['g']):.0f}** |\n")
def mem(rx):
    ps = f"(Get-Process | ? ProcessName -match '{rx}' | % {{ '{{0}} {{1:n1}} {{2:n1}}' -f $_.ProcessName,($_.PrivateMemorySize64/1MB),($_.WorkingSet64/1MB) }})"
    return sp.run(["powershell", "-NoProfile", "-Command", ps], capture_output=True, text=True, creationflags=NOWIN).stdout.split("\n")
print("| process | private MB | working set MB |\n|---|---:|---:|")
def rows(rx, label=""):
    t = [0.0, 0.0, 0]
    for l in mem(rx):
        p = l.split()
        if len(p) >= 3:
            a, b = float(p[-2].replace(",", "")), float(p[-1].replace(",", "")); t[0] += a; t[1] += b; t[2] += 1
            if not label: print(f"| {p[0]} | {a} | {b} |")
    if label: print(f"| {label} ({t[2]} processes) | {t[0]:.0f} | {t[1]:.0f} |")
rows("^(heart|heart-indexer|gozd|Everything)$")
if "--raycast" in sys.argv:
    before = {p for p in sp.run(["powershell", "-NoProfile", "-Command", "(Get-Process | ? Path -match 'Raycast').Id"], capture_output=True, text=True).stdout.split()}
    sp.run(["explorer.exe", r"shell:AppsFolder\Raycast.Raycast_qypenmj9wpt2a!Raycast"]); time.sleep(20)
    ps = "$p=Get-Process | ? Path -match 'Raycast'; '{0} {1:n1} {2:n1}' -f $p.Count,(($p|measure PrivateMemorySize64 -Sum).Sum/1MB),(($p|measure WorkingSet64 -Sum).Sum/1MB)"
    n, a, b = sp.run(["powershell", "-NoProfile", "-Command", ps], capture_output=True, text=True).stdout.split(); print(f"| Raycast after start ({n} processes) | {a} | {b} |")
    now = sp.run(["powershell", "-NoProfile", "-Command", "(Get-Process | ? Path -match 'Raycast').Id"], capture_output=True, text=True).stdout.split()
    for i in now:
        if i not in before: sp.run(["taskkill", "/PID", i, "/F", "/T"], capture_output=True)
