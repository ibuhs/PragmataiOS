<div align="center">

<img src="assets/banner.svg" alt="PragmataiOS: PRAGMATA, an untested and incomplete iPhone port" width="100%">

<br>

[![Discord](https://img.shields.io/badge/Discord-join%20us-5865F2?logo=discord&logoColor=white)](https://discord.gg/Y5zKSrMETU)
![Platform](https://img.shields.io/badge/platform-iOS%2027.2-black?logo=apple)
![CPU](https://img.shields.io/badge/CPU-native%20ARM64-blue)
![Graphics](https://img.shields.io/badge/graphics-Metal%204-orange)
![Status](https://img.shields.io/badge/status-untested%20and%20incomplete-orange)
![Version](https://img.shields.io/badge/game-update%203-5b6b8c)

**The Nintendo Switch 2 version of PRAGMATA, as a native iPhone app.**<br>
⚠️ An untested, incomplete port. It starts and plays on a Mac; on an iPhone it is not known to work.

[Build it](docs/BUILDING.md) · [What was fixed and what is open](docs/FIXES.md) · [Discord](https://discord.gg/Y5zKSrMETU) · [Mario Kart World](https://github.com/ibuhs/MarioKartWorldiOS) · [Pokémon Pokopia](https://github.com/ibuhs/PokopiaiOS) · [DOOM Eternal](https://github.com/ibuhs/DoomEternaliOS) · [More native iOS ports](https://github.com/ibuhs/NativeiOSPorts)

</div>

---

The Switch 2 and the iPhone both run ARM64. [NX 18](https://github.com/kencalx/NX18) uses that: it rewrites the few instructions iOS refuses, stands in for the console's system, and draws the game with Metal. This repository holds the work done so far on PRAGMATA: the shader faults that hung the game and tore holes in its rooms are fixed on a Mac.

> [!WARNING]
> **Untested and incomplete.** This port has never been seen running on an iPhone. The first build crashed at launch on an iPhone Duo. A fault that probably caused it was found and fixed on a Mac, but the fixed build hasn't been opened on a phone yet. On the Mac, only the title, the menus and the start of the game were played. Expect crashes, missing graphics and pauses.

> [!IMPORTANT]
> **Bring your own copy of the game.** There is no game code, art, sound or key in this repository. You build the app on your Mac from the game you dumped from your own console. Don't share the app you build: it contains your copy of the game.

## At a glance

| | |
| --- | --- |
| ⚠️ **Status** | Untested on iPhone, incomplete |
| 💻 **On a Mac** | Title, menus, a new game, the first corridor, and Continue after a restart |
| ✨ **Shaders** | All 36,649 are translated on your Mac, not on the phone |
| 💾 **Memory** | 5.7 GB at most on the Mac |
| 📦 **App size** | About 18 GB |
| 🧪 **Cheats** | None |

## Performance

**There are no iPhone figures**, because the fixed build hasn't been played on one.

On a Mac with an M5 Max, a new game ran at **49 to 52 FPS** on average from the title into the first corridor, loading included. An iPhone is slower than that Mac, so expect less.

## What was fixed

Each problem is written up in **[docs/FIXES.md](docs/FIXES.md)**. All of this was checked on a Mac only.

| | Problem | Cause |
| --- | --- | --- |
| 1 | A hang at the start, floors and walls that vanished, light far too bright | A shader lost track of which memory it should read |
| 2 | 152 shaders couldn't be built | One vote among threads inside another |
| 3 | The store of ready-made pipelines grew too large | 47,709 of them, where one file holds 4 GB |

All three are in [patch 0003](patches/0003-pragmata.patch).

## What is missing

- **Any successful run on an iPhone.** Speed, memory, heat and touch controls there are unknown.
- **Everything after the first corridor.** No fight has been played.
- **A faint green tint** was left on a wall in one of six pictures taken on the Mac. Its cause isn't known.
- **Pauses in new places.** Only pipelines seen on the Mac are built ahead. The phone has to make the others when it first needs them.

## Getting started

**You need**

- an Apple silicon Mac on macOS 27.2 or later, with Xcode 27.2 or 27.3, [Homebrew](https://brew.sh) and Python 3.12 or later
- an iPhone 18 or later or an iPhone Duo, on iOS 27.2 or later (untested)
- your own dump of the game, update **3** (`v196608`), and your console's `prod.keys`
- about 70 GB free on the Mac besides the game files, and 22 GB on the phone

```sh
brew install xcodegen zstd
git clone https://github.com/ibuhs/PragmataiOS.git
cd PragmataiOS

# get NX 18 and apply the patches
tools/setup.sh

# build local/Pragmata.ipa
tools/build.sh ~/Games/Pragmata ~/Games/prod.keys
```

Then sign and install it with your own Apple account. **[The build guide](docs/BUILDING.md)** has every step, the two entitlements the app needs, and what to do when something goes wrong.

## How it works

```mermaid
flowchart LR
  subgraph Mac["On your Mac"]
    A["Your game"] --> B["Rewriter<br/>replaces what iOS refuses"]
    A --> C["Shader translator<br/>36,649 shaders to Metal"]
    B --> D["Signed app"]
    C --> D
  end
  subgraph Phone["On your iPhone"]
    D --> E["The game's own ARM64 code"]
    E --> F["System stand-in<br/>files, users, sound, input"]
    E --> G["NVN2 graphics on Metal 4"]
  end
```

| Part | Approach |
| --- | --- |
| **CPU** | The game's own machine code, run directly. Nothing is emulated and no JIT is needed |
| **GPU** | The Switch 2's NVN2 graphics calls are carried out with Metal; shaders are translated ahead of time |
| **System** | Reimplemented by NX 18: files, accounts, sound, input, fonts |

## In this repository

| Path | What it is |
| --- | --- |
| [patches/](patches) | Three patches for NX 18, applied in order |
| [data/](data) | The list of pipelines to build ahead |
| [tools/](tools) | `setup.sh`, `build.sh`, `sign.sh` and `test.sh` |
| [docs/BUILDING.md](docs/BUILDING.md) | From a new Mac to the app |
| [docs/FIXES.md](docs/FIXES.md) | What was fixed, how it was checked, and what is open |
| `nx18/`, `local/` | The engine and your private builds. Ignored by git |

## Community

Questions, builds and other ports: **[join the Discord](https://discord.gg/Y5zKSrMETU)**. Found a bug? Open an issue with your device, what you did, and the log from the in-game menu › **Share log**.

## Credits

- **[NX 18](https://github.com/kencalx/NX18)** by kencalx and contributors: the engine this port runs on, and its first profile for this game.
- **[NXNative](https://github.com/seedds/nxnative)** by seedds and contributors: the project NX 18 is built on.
- **[Ryujinx](https://github.com/kencalx/NX18/tree/x3-preview/dm/third_party/ryujinx)** contributors: the shader translator inside NX 18.

## License

The patches change NX 18, which is under the MIT License. They are offered under the same terms, and its [notice](third-party/NX18-LICENSE) is included.

PRAGMATA belongs to Capcom. This is an unofficial fan project. It is not affiliated with or endorsed by Capcom, Nintendo or Apple.
