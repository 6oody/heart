# Heart — Handoff (29 Dec 2026)

Heart is a Blood reimplementation + rename of Heimdall launcher
(github.com/Kryzern/Heimdall, MIT). Owner wants: exact macOS Spotlight
search look, exact original Heimdall liquid-glass technique, lighter/faster
than original, Home hotkey forever, name Heart everywhere, anatomical-heart
logo (Fluent Emoji MIT, NOT Apple artwork).

## Current state (verified on owner's PC, 29 Dec 22:29 EET)
- Installed: `H:\launcher-swap\heart\heart.exe`, single instance, session 1,
  Home hotkey works, previous build backed up (`heart-prev-good.exe` on PC).
- Spotlight UI: panel 680px, search row 64px / font 26, result row 56px,
  icon 32px, title 17, description 13, corner radius 24, blue selection.
- Open time: 63–78 ms warm (was 641 ms). Frame render ~0 ms GPU.
- RAM: idle working set 4.25 MB after hide, ~41.7 MB open.
  Private committed still ~61 MB idle (index + GPU resources) — NOT fixed.
- Color fix: R/B channels were swapped in blur (blue backdrop rendered
  orange). Fixed; regression test asserts blue stays blue / orange stays
  orange. Screenshots: live-heart-blue.png, live-heart-orange.png,
  spotlight-compare.png, live-heart-final.png.
- GPU path was silently falling back to CPU (wrong adapter LUID); fixed.
  Window type now matches original Heimdall. Caret blink fixed >=530 ms,
  caret-only repaint. Saturation double-boost removed, chromatic
  aberration 3.0 -> 1.1.
- Tests: 28/28, selftest + glass-test pass on PC.
- Rename: tray "Open Heart", tooltip, Settings, Quit, autostart value
  `Heart` -> `H:\launcher-swap\heart\heart.exe --background`, scheduled
  task `HeartLaunch`, logs/config/data dir Heart, update check 6oody/heart.

## What's missing / known gaps
UI vs Spotlight:
- No section headers (Applications / Files / etc.).
- Description line shows file path; Spotlight shows kind/location summary.
- Font is Segoe UI, not SF Pro (Apple font not licensed for Windows
  redistribution — use licensed metric-compatible alternative or user-local).
- Panel still takes backdrop tint strongly; verify over varied backgrounds.
- Side preview pane missing.

Performance:
- Private memory ~61 MB idle (index + GPU). Trim index, release GPU
  resources on hide, measure vs original Heimdall (~26 MB WS, indexer 256 MB).
- Cold open not measured separately; measure cold vs warm.

Indexer:
- Running indexer service still original service under old name in Windows
  Services; internal pipe name kept for compatibility (renaming broke open,
  reverted). Migrate service + pipe to Heart names safely.

Features not yet ported:
- History / frecency / pins / Recent section
- Settings UI (full config), right-click menu, drag-out
- Paste / text editing in search box, path browsing + Tab completion
- Live Control Panel applets, Flow Launcher import
- Self-update (update check URL set, updater not implemented)
- Packaging / installer / signing

Release:
- GitHub repo 6oody/heart, release with heart.exe (this handoff).
- darbashranek-ui/heart exists but account is flagged/hidden (404 public) —
  do not use it.

## Build / install / test
Source: `app/*.blood` (main, launcher, search, index, query, sources,
calc, win_apps, win_index, win_sys, win_window, proto, b64, package).
Original reference: `~/workspace/heimdall-src` (Kryzern/Heimdall).
Toolchain: Blood 0.0.25 in `~/workspace/heimdall-blood/toolchain/`,
xwin libs in `~/workspace/heimdall-blood/build-win/xwin/`.
PC CPU i5-3570, no AVX2: always `BLOOD_CPU=generic`.

Build:
```bash
bash build-heart.sh   # outputs heart-new.exe
```
Install: copy exe to PC `H:\launcher-swap\heart\heart.exe` via SSH
(`ssh -F /home/hatch/.ssh/config pc`), keep backup of previous exe,
single instance, verify Home hotkey + tray name + screenshot over
colorful background before claiming done. Never install on C: or D:
(D: failing). Scripts: install-heart-pc.ps1, install-colorfix-pc.ps1,
test-new-pc.ps1, check-one-pc.ps1, glass-spot-pc.ps1.

## Rules
- Home hotkey fixed forever. All file extensions searchable, scrollable.
- Screenshot-verify whole surface; HTML/log alone is not proof.
- No Apple proprietary artwork/fonts in repo or exe.
- Logo: Fluent Emoji anatomical heart (MIT), see NOTICE-fluent-emoji.txt;
  Noto Emoji alternative (Apache-2.0).
