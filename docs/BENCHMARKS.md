# Benchmarks and gaps

Measured 30 December 2026 on an i5-3570, 12 GB RAM, GT 1030, Windows 10, with 4.3 million files on five
drives and other programs running. `tools/bench.py` repeats the search and memory tables.

## Search: a fresh command each time, median of 7

| Query | Heart 0.3.1 | goz 0.9.0 |
|---|---:|---:|
| `r` | 100 ms | 77 ms |
| `report` | 69 ms | 68 ms |
| `index.js` | 42 ms | 68 ms |
| `steam` | 66 ms | 69 ms |
| `vsc` | 55 ms | 68 ms |
| `zzqx` | 37 ms | 67 ms |
| `محمد` | 38 ms | 68 ms |
| `ext:mp4` | 91 ms | 69 ms |
| `config` | 63 ms | 74 ms |
| Median | **63 ms** | 68 ms |

Starting the command is part of every number. Inside Heart most searches take 5 to 80 ms.

## Private memory

| | MB |
|---|---:|
| Heart, hidden for a while | 26 |
| Heart's search service | 17 |
| Raycast 2.18, 20 seconds after starting | 259 |
| goz's service | 946 |

Raycast was measured once and only just after it started. Everything's index was not loaded, and Flow
Launcher, Listary and PowerToys were not installed, so there are no numbers for them.

## Opening and starting

| | 0.3.1 | 0.3.3 |
|---|---:|---:|
| Open, used in the last 5 minutes | 50 to 125 ms | same |
| Open after a longer break | about 360 ms | same, see the issue |
| Panel closes after Enter | when the app had started | 16 to 36 ms |
| Download | none that worked | 1.9 MB |

Flow Launcher 2.1.4's setup is 97 MB and PowerToys 0.103's is 301 MB.

## Where others are still better

Each has an issue labelled `roadmap`: hard-linked files (Heimdall), the first open after a break, screen
reader support, unit and currency conversion, clipboard history and custom web searches (Raycast, Flow
Launcher), and a signed exe.
