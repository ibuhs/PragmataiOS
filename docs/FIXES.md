# What was done for PRAGMATA, and what is open

The changes are in [patches/](../patches), made against [NX 18](https://github.com/kencalx/NX18) commit `2be7b615` (its `x3-preview` branch).

> [!WARNING]
> **Untested and incomplete.** This port has never been seen running on an iPhone. The first build crashed at launch on an iPhone Duo. A fault that probably caused it was found and fixed on a Mac, but the fixed build hasn't been opened on a phone yet. On the Mac, only the title, the menus and the start of the game were played. Expect crashes, missing graphics and pauses.

| | |
| --- | --- |
| Game | PRAGMATA for Switch 2, `0400C76024710000`, update `v196608`, main build `B83EEB94DA35FF07` |
| Engine | Capcom's RE Engine, with NVN2 graphics |
| Starting point | NX 18 has a first profile for the game |

**Contents:** [1 Hang and holes](#1-a-hang-at-the-start-and-rooms-with-holes) · [2 Refused shaders](#2-152-shaders-that-couldnt-be-built) · [3 Pipelines](#3-too-many-pipelines-for-one-file) · [4 Shared patches](#4-the-shared-patches) · [Open](#what-is-open)

All of 1 to 3 are in [0003](../patches/0003-pragmata.patch).

## 1. A hang at the start, and rooms with holes

- **Symptom:** the first build crashed at launch on an iPhone Duo. On the Mac it ran, but floors, ceilings and walls came and went, some light was green and far too bright, and one stretch averaged 14.4 FPS. The log repeated `loop cap hit`.
- **Cause:** the game sorts out what is visible in compute shaders that hand work to each other through shared counters. Some of them pick a memory address in two steps: one value under a condition, another under its opposite. The shader translator took the second step to be the only one and forgot the first. Those shaders then read the wrong memory, and workers waited for work that never came.
- **Fix:** the translator follows both sides of such a choice. That changed 16 of the 10,476 shaders built for the Mac test: 4 compute and 12 pixel shaders.
- **Checked by:** a Mac run from the title into the first corridor: whole rooms, no more hang, 49 to 52 FPS on average with loading. `test_an_address_replaced_under_a_guard_and_its_inverse` fails with the old translator and passes with the new one. **Not checked on an iPhone.**

## 2. 152 shaders that couldn't be built

- **Symptom:** the build refused 152 pixel shaders.
- **Cause:** they ask all threads of a group for a vote, and use another vote as the question. The step that rewrites votes for Metal handled only the outer one.
- **Fix:** votes inside votes are rewritten too. The patch also holds a small fix found in [another port](https://github.com/ibuhs/Wolfenstein2iOS/blob/main/docs/FIXES.md#5-a-shader-apples-compiler-cant-build), for a bit reversal Apple's iPhone compiler can't build.
- **Checked by:** the iPhone build translates 36,649 of 36,649 shaders.

## 3. Too many pipelines for one file

- **Symptom:** the store of pipelines made ahead of time was heading for about 10 GB. One such file can't hold more than 4 GB.
- **Cause:** 47,709 combinations of shaders.
- **Fix:** only the combinations seen while playing on the Mac are built ahead, 11,403 of them, with all 6,872 compute pipelines: 2.3 GB. The list is [data/shader-pairs.tsv](../data/shader-pairs.tsv). The phone doesn't build the rest at the first start, but one by one when they are needed.
- **Checked by:** the store is built without errors and packed. What the pauses are like on a phone isn't known.

## 4. The shared patches

The first two patches are shared by all of these ports. They hold cheats as switches in the game's code, fixes for the muffled voices and white flashes of other games and some smaller corrections. Patches: [0001](../patches/0001-built-in-cheats.patch) and [0002](../patches/0002-shared-engine-fixes.patch).

Patch 0003 also lets a build leave its largest files beside the app package (`DM_PACK_BIG_BESIDE=1`). `tools/build.sh` doesn't use it.

## What is open

- **The iPhone.** The fixed build has not been opened on one. Whether it starts, how fast it is and whether its memory is enough are unknown. The Mac used up to 5.7 GB.
- **The game past the first corridor.** No fight has been played, on any device.
- **A faint green tint** on a wall in one of six pictures from the Mac. The cause isn't known.
- **Pauses** in places the Mac run didn't reach.
- **Cheats.** None were found for this version.
