# Heart 🫀

A fast, lightweight launcher for Windows, written in Blood.

Press **Home** anywhere and start typing — Heart finds and opens your apps
and files instantly, from a liquid-glass panel that floats over your desktop.

![Heart logo](heart-256.png)

## Features

- **Home hotkey** — one keypress opens Heart from anywhere; press it again
  (or `Esc`) to dismiss it.
- **Instant search** — fuzzy matching over installed apps and indexed files,
  ranked by how often and how recently you open them.
- **Liquid glass** — a real-time glass panel rendered with a Direct3D 11
  HLSL shader over a captured desktop backdrop, with refraction, blur, and
  rounded corners. Degrades gracefully to a solid panel on battery saver or
  remote sessions.
- **Built-in extras** — quick maths, web searches, and system commands,
  straight from the search box.
- **Lightweight** — a small native binary, no Electron, no telemetry. The
  only network activity is checking for updates.
- **Keyboard first** — `↑`/`↓` to move, `Enter` to open, `Esc` to close.

## Status

Heart is in active development. It is a Blood reimplementation and rename of
the Heimdall launcher (see Credits); the portable core (search, ranking,
index, calculator) is ported and tested, and the Windows layer (glass
window, global hotkey, file indexer) is being wired up. Expect rough edges
until the first release.

## Usage

1. Launch `heart.exe` (it stays resident in the system tray).
2. Press **Home** to open the launcher.
3. Type to search, use the arrow keys to pick a result, press `Enter`.
4. Press `Esc` or **Home** again to hide it.

Right-click the tray icon for Settings, Start with Windows, and Quit.

## Credits & licenses

- **Heimdall** — Heart is based on
  [Heimdall](https://github.com/Kryzern/Heimdall) by Ethan Dsouza (Kryzern),
  licensed under the MIT License. In particular, the liquid-glass
  Direct3D 11 HLSL shader (`glass.hlsl`) and the launcher design originate
  from Heimdall; its copyright and permission notices are retained as the
  MIT License requires.
- **Logo** — the anatomical-heart artwork is Microsoft's
  [Fluent Emoji](https://github.com/microsoft/fluentui-emoji) "Anatomical
  heart" (3D), © Microsoft Corporation, used under the MIT License. An
  alternative mark from Google's
  [Noto Emoji](https://github.com/googlefonts/noto-emoji) (Apache License
  2.0) is kept alongside it. See `SOURCE.md` in the assets folder for exact
  source files and license texts. No Apple artwork is used.

## License

MIT — see `LICENSE`. Third-party components retain their own licenses as
noted above.
