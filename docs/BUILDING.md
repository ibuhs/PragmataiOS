# Building PragmataiOS

From your own game files to an app on your iPhone.

> [!WARNING]
> **Untested and incomplete.** This port has never been seen running on an iPhone. The first build crashed at launch on an iPhone Duo. A fault that probably caused it was found and fixed on a Mac, but the fixed build hasn't been opened on a phone yet. On the Mac, only the title, the menus and the start of the game were played. Expect crashes, missing graphics and pauses.

## What you need

| | |
| --- | --- |
| **Mac** | Apple silicon, macOS 27.2 or later, about 70 GB free besides the game files |
| **Xcode** | 27.2 or 27.3, with its iOS platform (Xcode › Settings › Components) |
| **Tools** | [Homebrew](https://brew.sh), Python 3.12 or later |
| **iPhone** | iPhone 18 or later or iPhone Duo, iOS 27.2 or later, about 22 GB free, Developer Mode on |
| **Game** | PRAGMATA for Switch 2, title ID `0400C76024710000`, from your own console |
| **Version** | Update `v196608`. The profile is for this version |
| **Keys** | `prod.keys` from your own console |

This port was built from one file with the update already in it. Put it in a folder with nothing else in it.

## 1. Get the tools

```sh
sudo xcode-select -s /Applications/Xcode.app
xcodebuild -downloadComponent MetalToolchain
brew install xcodegen zstd

git clone https://github.com/ibuhs/PragmataiOS.git
cd PragmataiOS
tools/setup.sh
```

`setup.sh` downloads NX 18 into `nx18/` at commit `2be7b615`, applies the three patches, and makes a Python environment inside that folder. If your `python3` is older than 3.12, name a newer one: `PYTHON=/opt/homebrew/bin/python3 tools/setup.sh`.

`tools/test.sh` runs the engine tests for this port's changes. It needs no game files. Two of them fail on NX 18's own commit too, for other games' profiles (`test_entry_forms` and `test_index_is_current`); the script says so and goes on. It also runs the two tests of this port's shader fix.

## 2. Build

```sh
tools/build.sh ~/Games/Pragmata ~/Games/prod.keys
```

The result is `local/Pragmata.ipa`, about 18 GB and not signed, named **PRAGMATA** on the home screen. The shaders take the longest: 52 minutes on an M5 Max.

For an iPad with an M3 or later, add `ipad` at the end. Neither has been played.

## 3. Sign and install

The app needs two entitlements, because the game uses more memory and address space than iOS gives an app by default:

- **Increased Memory Limit**
- **Extended Virtual Addressing**

With a paid Apple Developer account, make an App ID with both, then a development profile for it and your phone:

```sh
IDENTITY="Apple Development: Your Name" \
PROFILE=~/Downloads/my.mobileprovision \
BUNDLE_ID=com.example.pragmata \
DEVICE=<id from: xcrun devicectl list devices> \
tools/sign.sh
```

Leave `DEVICE` out to sign without installing. Use a cable if you can, and keep the phone unlocked until it is done: a large install over Wi-Fi to a locked phone can stop halfway. Delete `local/signed` afterwards to get the space back.

With AltStore, SideStore or another sideloading tool, use the IPA as it is and see NX 18's notes on the [Increased Memory Limit](https://github.com/kencalx/NX18#increased-memory-limit).

## 4. Play

This is the untested part. If it starts, the game has only been driven by a scripted game controller, on a Mac. The first visit to a new place can pause while the phone builds its pipelines.

If it crashes or looks wrong, please open an issue with your device, what you did, and the log from the in-game menu › **Share log**. A log of a run that works is just as useful.

## Testing on a Mac

```sh
tools/build.sh ~/Games/Pragmata ~/Games/prod.keys mac
```

It prints the command that starts the game in a window. Don't run the Mac version while an iPhone build of the game is going.

## When something goes wrong

| What you see | What to do |
| --- | --- |
| `setup.sh` stops at a patch | Delete the `nx18` folder and run it again. The patches fit commit `2be7b615` only |
| The build stops and names the Metal compiler | Select Xcode 27.2 or 27.3 with `xcode-select`, and install the Metal toolchain (step 1) |
| iOS closes the game | An entitlement is missing. Check the profile for both from step 3 |
| The game crashes on the iPhone | Nobody has got it running there yet. Please share the log |
| Long pauses in new places | Expected: see [what is open](FIXES.md#what-is-open) |
| `No space left on device` while signing | The app is unpacked beside the IPA. Delete `local/signed` from an earlier try |

Still stuck? **[Ask on Discord](https://discord.gg/Y5zKSrMETU)**.
