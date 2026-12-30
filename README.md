# Heart 🫀

A fast, light launcher for Windows with the look of macOS Spotlight, written in Blood.

Press **Home** anywhere and start typing. Heart finds and opens your apps and files from a
liquid-glass panel that floats over your desktop.

![Heart logo](heart-256.png)

## What it does

| Type | |
|---|---|
| `chr`, `vsc` | Apps by name or initials |
| `report ext:pdf`, `holiday type:image` | Files on every drive, with `in:`, `-in:`, `size:>100mb`, `mod:week` |
| `bluetooth` | Windows settings |
| `2^10 * 3`, `b64 hello` | Calculator and Base64, Enter copies |
| `10 km in miles`, `72f to c`, `80 kg` | Units, also in Arabic |
| `>` | Switch between open windows |
| `g rust lifetimes` | Web search (`g`, `ddg`, `yt`, `gh`, `wiki`) |
| `note call the dentist` | Add a line to a Markdown notes file |
| `settings` | Heart Settings: appearance, login, recent items, updates, file search |
| `?` | Every filter and prefix |

| Key | |
|---|---|
| Home | Open or close Heart |
| Down on an empty bar | Recent items and all apps |
| Tab or Right | Take the suggested rest of the name |
| Shift + Space | Preview beside the list |
| Right click, menu key or Ctrl + Space | Actions for the result |
| Ctrl (held) | Show full paths |
| Enter, Ctrl + Enter, Ctrl + Shift + Enter | Open, show in Explorer, run as administrator |
| Ctrl + C | Copy the selected text, or the result's path |

## Install

1. Download `Heart-Setup.exe` from the [latest release](https://github.com/6oody/heart/releases/latest)
   and open it. It installs for your account only and needs no administrator rights. Windows may warn
   that the file is unsigned; the release page lists its SHA-256 checksum, and
   `gh attestation verify Heart-Setup.exe -R 6oody/heart` proves it was built from this repository.
2. For file search, press Home, type `settings`, choose **File Search** and press Enter. Windows asks once
   for permission to install the Heart search service.

Uninstall from Windows' list of installed apps. Your settings and recent items stay in `%APPDATA%\Heart`.

Heart checks GitHub for a new version once a day (turn it off in settings). An update is installed
only when you choose it, and only if its size and SHA-256 match the release and it passes its own
self-test on your PC.

## Light

Measured on an i5-3570 with 4.3 million files:

- Opens in about 15 to 80 ms, also after a long break.
- Memory: about 12 MB private while hidden, 26 MB while open, and no CPU use while nothing moves.
- Search service: about 15 MB of private memory. The index is a memory-mapped file
  (about 100 MB on disk), so Windows can take its pages back at any time.
- A search over all files takes roughly 20 to 45 ms for most queries.

## Accessible

Narrator, NVDA and other screen readers read the search field, the best match and every result, and voice
control can type and choose. Heart follows Windows' high contrast, animation and transparency settings.

## Privacy and safety

No telemetry. The search service runs as SYSTEM because reading the NTFS file table needs it, so its
program and index live in Program Files, where only administrators can change them.

Setting up file search also adds the scheduled task "Heart Home key". Windows hides the keyboard from
ordinary programs while an administrator program is in front, so a small helper with your administrator
rights asks Windows for the Home key, and only that key, during that time. It cannot see other keys.

## Build

Needs Blood 0.0.25, Clang and the Windows SDK. `bash build-pc.sh` builds and `bash build-pc.sh test`
tests on the owner's PC (adjust the paths at its top); `build-heart.sh` cross-builds from Linux.
After changing `app/glass.hlsl`, run `python tools/compile_shader.py`. See `HANDOFF.md` for the design.

## Credits & licenses

- **Heimdall**: Heart began as a port of [Heimdall](https://github.com/Kryzern/Heimdall) by Ethan
  Dsouza (Kryzern), MIT License. The liquid-glass shader (`glass.hlsl`) and the launcher design come
  from it; its copyright and permission notices are kept.
- **Inter** by The Inter Project Authors, SIL Open Font License 1.1 (`OFL-Inter.txt`). Heart carries
  three cuts of it.
- **Logo**: drawn by the owner of this repository. Version 0.1.0 used the anatomical heart from
  Microsoft's Fluent Emoji (MIT, see `NOTICE-fluent-emoji.txt`).

MIT, see `LICENSE`.
