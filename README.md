# Comet Courier

An original arcade game for **TempleOS 5.03**, written in HolyC. Switch between three lanes, recover nine crystals, and dodge asteroids. A collision costs one of your three hull bars. Finish the route with any hull left to win.

![TempleOS 5.03](https://img.shields.io/badge/TempleOS-5.03-blue)
![HolyC](https://img.shields.io/badge/language-HolyC-cyan)
![License](https://img.shields.io/badge/license-MIT-green)
![QEMU](https://img.shields.io/badge/tested-QEMU-lightgrey)

![Comet Courier gameplay screenshot](demo/Screenshot.png)

## Demo video

19 seconds of actual TempleOS VM gameplay, from the title screen to a 9/9 finish:

![](https://github.com/user-attachments/assets/ff0215de-2726-48d6-a67f-5874e5d47147)

> Playable embed hosted in [#1](https://github.com/evangit2/CometCourier/issues/1). Backup copy: [`demo/gameplay.mp4`](demo/gameplay.mp4).

## What's here

- `CometCourier.HC` — complete game source: drawing, input, collision, scoring, and replay logic. No external sprites or game libraries.
- `tools/boot.py` — Python 3 helper that builds a disposable live CD and can launch it in QEMU.
- `demo/gameplay.mp4` — VM capture, title screen to route complete.
- `demo/Screenshot.png` — a frame from the recording.

## How it plays

| | |
|---|---|
| Lanes | 3, switch with **Left / Right** |
| Cargo | 9 crystals, one per wave |
| Hazards | 1 asteroid per wave, costs 1 hull on hit |
| Hull | 3 bars, lose all = `HULL LOST` |
| Win | Reach end of route with any hull left = `ROUTE COMPLETE` |
| Keys | **Enter** launch / replay, **Q** quit |

HUD is the right-side Flight Computer: hull bars, `CARGO RECOVERED xx / 09`, route progress bar, and a legend (`ROCK = DAMAGE`, `GEM = CARGO`).

## Play in QEMU

Requirements: Python 3 and QEMU with `qemu-system-x86_64` on your `PATH`. From this directory:

```sh
python3 tools/boot.py
```

On Windows, use `py -3 tools/boot.py` if `python3` is not recognized.

The helper fetches the archived TempleOS 5.03 ISO, verifies its SHA-256, and starts the VM without networking or a writable guest hard drive. To use an already-downloaded original ISO:

```sh
python3 tools/boot.py --iso /path/to/TempleOS.ISO
```

To only build the game disc without booting:

```sh
python3 tools/boot.py --build-only
```

At the TempleOS prompt, answer **N** to the install and tour prompts, then:

```c
#include "T:/Comet.HC"
CCPlay;
```

Use **Enter** to launch or replay, **Left / Right** to switch lanes, **Q** to quit.

Notes:

- The helper never edits the original ISO.
- The generated copy reuses the space occupied by the stock BomberGolf demo, so that demo should not be opened from the game disc.
- If you've already generated the game disc, boot it again directly in QEMU or use a new `--output` path to rebuild. Default output is `build/CometCourier.iso`.

## Play on an existing TempleOS installation

Copy `CometCourier.HC` into the current guest directory and run:

```c
#include "CometCourier.HC"
CCPlay;
```

TempleOS compiles the source when included.

## Project structure

```text
.
├── CometCourier.HC   # game source (HolyC)
├── tools/
│   └── boot.py       # ISO builder + QEMU launcher
├── demo/
│   ├── gameplay.mp4  # VM capture
│   └── Screenshot.png
└── build/            # generated ISO goes here (git-ignored)
```

## Tested with

- TempleOS 5.03 (Dec 15, 2017 ISO, SHA-256 `5d0fc9…ba26`)
- QEMU `qemu-system-x86_64`, machine `pc`, 512 MB RAM, no network
- Python 3 for `tools/boot.py` only — the game itself is pure HolyC

## License

MIT — see [LICENSE](LICENSE).
