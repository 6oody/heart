# Changelog

## 0.3.3

- **Actions for any result.** Right-click it, or press the menu key, Shift + F10 or Ctrl + Space: open,
  show in Explorer, copy the path or name, run as administrator, properties, remove from recents. Type to
  filter; Esc goes back to where you were.
- **Arabic the way people type it.** أحمد, احمد and إحمد find each other, as do ة/ه and ى/ي; vowel marks and
  tatweel are ignored. For files this needs the new search service, see below.
- **The search service can be updated from Heart.** After an update that brings a newer one, Settings →
  File Search offers it. Windows asks for permission.
- **Update checks no longer use GitHub's API**, which allows 60 requests an hour per address and could
  leave people on a shared connection without updates.

## 0.3.2

- **Setup.** Download `Heart-Setup.exe` and open it: Heart installs for your account, without
  administrator rights, and appears in Windows' list of installed apps with a working uninstall.
  `heart.exe` is the same program for people who prefer to place it themselves.
- **The panel closes at once** when you open something, even if the app needs seconds to start.
- Removing the search service now also removes its index and files.
- Every release is built from source, tested, installed and uninstalled on a clean Windows machine
  before it is published, with SHA-256 checksums and a build attestation.
- The log says what opened the panel (Home, tray, or a second start).

## 0.3.1

- **The Home key works.** The keyboard hook still looked for the window's old name.
- The text cursor fades softly instead of blinking hard.
- Text uses the Inter font and is much smoother.
- App icons are made from their large artwork; square tiles get round corners.
- One click on the tray icon opens the panel once.

## 0.3.0

- Spotlight layout with sections, Top Hit, name completion, a side preview and recent items.
- Heart's own search service: about 15 MB of private memory for 4.3 million files.
- Settings page, paste and editing anywhere in the text, and self-update.

## 0.1.0

- First public build.
