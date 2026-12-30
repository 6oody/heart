# Benchmarks and gaps

Measured 30 December 2026 on an i5-3570, 12 GB RAM, GT 1030, Windows 10, with 4.3 million files on five
drives and other programs running. Scripts are in `tools/`.

## Opening

| | 0.3.3 | 0.4.0 |
|---|---:|---:|
| After Windows took all its memory back, median of 5 (`cold.ps1`) | 219 ms | 15 ms |
| After a real 40-minute break (`idle.ps1`, once) | 281 ms | 78 ms |
| Longest seen in daily use of 0.3.1, after hours | 1,953 ms | not known yet |

The clock behind these numbers moves in steps of about 16 ms.

## Memory and processor

| | 0.3.3 | 0.4.0 |
|---|---:|---:|
| Private memory, hidden | 14 MB | 12 MB |
| Private memory, panel open | 80 MB | 26 MB |
| Private memory, long result list with icons | 94 MB | 42 MB |
| Processor, hidden or panel open and still | 0 to 0.8 % of a core | 0 % |
| Processor time for 40 steps down a long list | 1.7 to 2.0 s | 3.2 to 3.8 s |
| One frame while scrolling, 100 % / 200 % scale | not measured | 3.5 ms / 14 ms |

The last-but-one line is worse on purpose: the processor now draws what the graphics driver did. It only
counts while the list moves.

| Other programs | Private MB |
|---|---:|
| Raycast 2.18, 20 seconds after starting | 259 |
| goz's service | 594 to 946 |

Heart's first search service grew from 15 to 82 MB in 12 hours, because deleted temporary files stayed in
memory. 0.4.0 reuses their places; a test covers it, but the long run has not been repeated yet.

## Search: a fresh command each time, median of 7 (`bench.py`)

| Query | Heart 0.4.0 | goz 0.9.0 |
|---|---:|---:|
| `r` | 99 ms | 72 ms |
| `report` | 68 ms | 72 ms |
| `index.js` | 41 ms | 66 ms |
| `steam` | 63 ms | 66 ms |
| `vsc` | 54 ms | 65 ms |
| `zzqx` | 35 ms | 65 ms |
| `محمد` | 35 ms | 65 ms |
| `ext:mp4` | 89 ms | 66 ms |
| `config` | 57 ms | 72 ms |
| Median | **57 ms** | 66 ms |

Starting the command is part of every number. Inside Heart most searches take 5 to 80 ms. goz wins on
one-letter and extension-only searches.

With every hard link listed (0.5.0; two drives, 4.36 million names, `index-bench.ps1`) searches inside the
service take 3 to 62 ms and it holds 5 MB of private memory.

Everything's index was not loaded, and Flow Launcher, Listary and PowerToys were not installed, so there are
no numbers for them. Spotlight and Alfred do not run on Windows. Downloads: Heart 2.0 MB, Flow Launcher
2.1.4 97 MB, PowerToys 0.103 301 MB.

## Situations tested on every build (GitHub, Windows Server 2025)

| | |
|---|---|
| Home over a full-screen, always-on-top program | works |
| Home over a program running as administrator | works with the helper; without it Windows withholds the key from hooks and hotkeys alike |
| Home after the wake-up message, and after Heart was frozen | works |
| Number-pad Home and Ctrl + Home | stay with the program in front |
| Five screens at 100, 125, 150, 175 and 100 % | opens centred on the right one |
| Screen unplugged while Heart is open on it | opens on a remaining one |
| NVDA 2025.3.2 | reads field, best match, results and positions |

Not tested: a real sleep, games in exclusive full screen or with anti-cheat, and Narrator by ear.

## Where others are still better

Each has an issue labelled `roadmap`: currency conversion, clipboard
history and custom web searches (Raycast, Flow Launcher), and a signed exe.
