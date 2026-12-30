# Heart: handoff

Heart is a Spotlight-style launcher for Windows in Blood, begun as a port of Heimdall
(github.com/Kryzern/Heimdall, MIT). The owner wants the exact macOS Spotlight look, the original
liquid-glass technique, the lightest and fastest build, and **Home as the hotkey, always**.

## Rules

- Home stays the hotkey. All file types stay searchable and the list scrolls.
- No Apple artwork or fonts in the repo or exe. SF Pro is used only if the owner installed it.
- Check UI changes on the real screen (tools below), not only from logs.
- The PC has no AVX2: always build with `BLOOD_CPU=generic`. C: and H: are nearly full, so build caches
  go to `I:\heart-build`. D: is failing: never use it.
- The installed hook ignores simulated keys on purpose. `tools/home.ps1` tests the same hook in a trial
  instance that accepts them. Run it after any change to the window, its class name or the main loop.

## Layout

| File | |
|---|---|
| `app/launcher.blood` | State, ranking, sections, keys, drawing, settings page, main loop |
| `app/work.blood` | Background threads: file search; icons and previews; app list and updates |
| `app/setup.blood` | Setup and uninstall for the current user |
| `app/prefs.blood` | Settings, recent items, version compare, release parsing, text field (pure) |
| `app/store.blood` | The file index: image format, search, overlay of changes |
| `app/mft.blood` | Decodes raw NTFS file-table records (pure) |
| `app/win_index.blood` | Index building, USN journal, search service, pipe, service installer |
| `app/win_window.blood` | Window, GDI drawing, D3D11 glass, text and caret |
| `app/win_apps.blood`, `win_sys.blood` | Shell items, icons, clipboard, processes; registry, HTTPS, files |
| `app/sources.blood`, `query.blood`, `calc.blood`, `b64.blood` | Settings and web rows, filters, calculator |
| `app/glass.hlsl` → `app/shader.blood` | Shader, compiled by `tools/compile_shader.py` |

## Build and check (owner's PC)

    bash build-pc.sh test            # unit tests
    bash build-pc.sh [out.exe]       # default I:\heart-build\out\heart-new.exe

- `tools/try.ps1 <exe> <query> <out> [index folder]`: opens the real panel three times, saves pictures,
  prints timings. A `+` before the query opens the preview.
- `tools/trial.ps1 <exe> <out> [index folder]`: runs the real event loop beside the installed Heart and
  drives it with keys. Both open a panel over whatever is on screen.
- `tools/index-bench.ps1 <exe> <folder> [-Import]`: index build and search times at full size.
- `heart.exe selftest`, `glass-test*` (off-screen pictures), `pipe-test`, `pipe-bench`.

Install: rename the running `H:\launcher-swap\heart\heart.exe` to a backup, copy the new one in, restart
it with `schtasks /run /tn HeartLaunch`. After a change to the service, also run
`heart.exe --install-service` as administrator.

## Design notes

- **Index.** Each distinct name is stored once and entries are grouped by name. A 32-bit letter mask
  skips most names. The file is mapped, so its pages are file cache and not private memory. Changes from
  the USN journal sit in an overlay; past 25 000 changes the file is rewritten while nobody searches.
- **Hard links.** Each name is an entry; `by_rec` has a record's first entry and the sorted `link` table the
  others. When a link changes, the journal names only one, so `file_names` reads the record again
  (`FSCTL_GET_NTFS_FILE_RECORD`). `USN_REASON_HARD_LINK_CHANGE` is 0x10000; 0x400 is EA_CHANGE.
- **Indexing.** The file table is read raw in 1 MB blocks: H: (1.6 million files, hard disk) took about
  25 s, against 15 minutes through FSCTL_ENUM_USN_DATA, which stays as the fallback. Timings are in
  `C:\Program Files\Heart\indexer.log`. An existing USN journal is never resized.
- **Service.** `HeartIndexer` runs `C:\Program Files\Heart\heart-indexer.exe --service` with its index in
  `...\Heart\index` (SYSTEM and administrators only) and only the privileges it needs. Windows restarts it
  after a crash. Every pipe call has
  a timeout. The launcher accepts answers only from a session 0 server. This replaces the old setup, where
  the service pointed at an exe any user could overwrite.
- **Hotkey.** The keyboard hook has its own thread and finds the window by class name. Up to 0.3.0 it still
  looked for the class from before the rename, so Home did nothing; a test now keeps the names equal.
- **Text.** Drawn 4 times larger with GDI and averaged down, cached per string. Heart carries three cuts of
  Inter (`tools/make_fonts.py` writes `app/fonts.blood`; licence in `OFL-Inter.txt`). Arabic and other
  scripts fall back to Windows fonts.
- **Caret.** Drawn by the shader, so its fades need no redrawing.
- **Icons.** Large artwork scaled down with a Lanczos filter, but only when it is the same picture as the
  shell's small version. Square tiles get round corners. `heart.exe icon <item> <file>` shows the scores.
- **Service build.** Raise `prefs.SERVICE_BUILD` whenever `store`, `mft`, `query`, `proto` or the service part
  of `win_index` changes: Heart then offers to update an older installed service.
- **Comparing names.** `query.fold` is the one form names and queries are compared in (ASCII lower case plus
  Arabic letter forms). The index stores names as written; other scripts are folded during the search.
- **Threads.** Workers get jobs as posted messages with a heap block and answer with `Event.Work`. Whoever
  unpacks a block frees it. A newer search replaces a waiting one.
- **Glass.** Text and icons are drawn on a flat average colour; the shader recovers their alpha and puts
  them over the real glass. The selected row is drawn on flat accent and rounded in the shader.
- **Memory.** Surfaces are freed on hide. `stay_ready` sets a floor for resident pages, so a long break does
  not page Heart out.
- **Renderer.** Up to 200 % scale the shaders run on WARP, Windows' software renderer: ready in 30 ms and
  55 MB lighter than a graphics driver. Larger panels use the card (and give it back after 5 minutes).
  Order of work: capture, `blur` once per open into a small picture, `ps` once per panel shape into the kept
  glass, `over` for each frame; while it fades in, `ps` draws everything. Only changed rows are uploaded and
  drawn. `redraw-test` compares every partial frame with a full one, `scale-test` moves between scales.
- **Accessibility.** `uia.blood` (UI Automation) and `access.blood` (Active Accessibility) answer from one
  "scene" that `launcher.put_scene` writes, only after something asked. `read_out` decides what is spoken.
- **Home, three ways in.** The hook; the same key as a system hotkey for what the hook misses; and
  `key.blood`, a helper with administrator rights that the scheduled task "Heart Home key" starts from
  Program Files. Heart lends it the hotkey while an administrator program is in front. The log says which.
- **Updates.** `latest.txt` of the newest release gives version, size and SHA-256 (0.3.2 and earlier read the
  API instead, so releases keep the asset name `heart.exe`). The download must match, come from this
  repository's releases and pass `selftest`; then the running exe is renamed and the new one started. A
  release therefore needs a version above `prefs.VERSION`.
- **Setup.** `Heart-Setup.exe` is `heart.exe` under another name. It installs to
  `%LOCALAPPDATA%\Programs\Heart`. A running or just starting Heart is found by window and by mutex.
- **Launching.** Programs start on a worker thread after the panel gave up the foreground on purpose
  (`tools/launch.ps1` checks that they come to the front).
- **Releases.** Raise `prefs.VERSION` and `package.blood`, add a CHANGELOG section, push, wait for a green
  run on `main`, then push the tag `vX.Y.Z`. GitHub builds, tests, installs, uses and uninstalls it
  (`tools/e2e.ps1`) and publishes only if all of that passes. `docs/roadmap.json` creates the issues.
- **Testing inside packaged apps.** A shell inside an MSIX app (such as Claude) sees a private copy of
  `%APPDATA%`; Heart started from there does not touch the real one.

## State (30 Dec 2026, evening)

- Published: 0.5.0. 60 unit tests; on GitHub also install, service, Home, screens, NVDA and uninstall.
- The owner's PC still runs 0.3.1 with the first service build. Settings, Software Update installs the new
  one; then Settings, File Search updates the service and adds the helper (Windows asks).
- The owner has not confirmed a Home press yet. The log of the installed copy (`heart.log`) shows opens.
- `tools/aside.ps1` runs a test on a hidden desktop, `away.ps1` waits until nobody uses the PC. Use them:
  tests must not interrupt the owner.
- Pushes to `next` run everything without touching `main`; pictures and logs land on branch `ci-results`.
- H: on the owner's PC is almost full (a write failed there). Work in `I:\heart-build\src`, copy back when done.

## Open

- See the GitHub issues labelled `roadmap`; most important first in `docs/roadmap.json`.
- `prefs.VERSION` and the version in `package.blood` are raised by hand for each release.
- A self-update replaces the launcher only; the service exe is updated by running File Search setup again.
