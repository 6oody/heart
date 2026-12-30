# Changelog

## 0.5.0

- **Units.** `10 km in miles`, `72f to c`, `1.5 gb in mb`, `80 kg` alone, and in Arabic `٥ كم إلى ميل`:
  length, weight, volume, speed, time, data, area and temperature. Enter copies. No network needed.
- **Every copy of a hard-linked file is found**, and none is shown after it is gone. Package folders and
  Windows itself use such links; before, each file was listed once, sometimes under a path that no longer
  existed. This needs the new search service: Settings, File Search.
- Uninstalling no longer leaves the Start menu shortcut behind when Windows is reading it at that moment.

## 0.4.0

- **Opens at once, also after a long break.** Heart now draws its glass itself instead of waking the
  graphics driver. First open after a break on the test PC: 15 ms instead of 219 ms (five rounds each,
  memory taken away before every open). After a real 40-minute break: 78 ms instead of 281 ms.
- **A third of the memory.** 26 MB instead of 80 MB while open. The look is the same.
- **Screen readers.** Narrator, NVDA and other tools can read the search field, the best match, every
  result and its position, and voice control can type and choose. Tested with NVDA on every build.
- **Fixed: Heart crashed when it opened on a screen with another scale**, or hid itself again at once.
  Now tested on five screens at 100, 125, 150 and 175 %, and with one unplugged while Heart is open.
- **Home works over administrator programs.** Windows hides keys from ordinary programs there. Updating
  the search service (Settings, File Search) adds a small helper that hands Home, and only Home, to Heart.
- **Home repairs itself** if Windows drops Heart's keyboard hook, and after sleep. Home from remote
  desktops and other simulated keyboards works too. Number-pad Home still belongs to the program in front.
- Heart follows Windows' settings for high contrast, animations and transparency.
- The search service no longer grows as programs create and delete temporary files.
- Moving quickly through a long list takes more processor time than before while it moves (about twice);
  a still panel takes none.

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
