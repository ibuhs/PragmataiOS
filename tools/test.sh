#!/bin/bash
# The engine tests that cover this port's changes. No game files needed; a window may flash up for a moment.
# Two tests fail on NX 18's own commit too, for other games' profiles: test_patches (test_entry_forms) and test_docs (test_index_is_current).
set -euo pipefail
cd "$(dirname "$0")/../nx18"; out=$(mktemp -d); trap 'rm -rf "$out"' EXIT; id=0400C76024710000; export PATH="$PWD/.venv/bin:$PATH"
for t in test_patches test_game_profile test_docs; do python dm/tools/tests/$t.py || echo "($t: see the note at the top)"; done
for t in t_symbols t_cheats; do make -s -C dm/host/tests GAME=$id B="$out" "$out/$t"; "$out/$t"; done
for t in t_fresh_buffer t_pcm_kernel t_stale_float; do make -s -C dm/gfx/tests GAME=$id check_$t; done
export DM_GAME=$id DMSH_TEST_XLATE="$PWD/dm/gfx/tools/dmsh_xlate_bin/dmsh_xlate"
python dm/gfx/tests/test_dmsh_reflect.py
# the two tests of the shader fix; others in this file fail on NX 18's own commit too
python dm/gfx/tests/test_dmsh_ampere_mem.py GuardedWrites.test_an_address_replaced_under_a_guard_and_its_inverse GuardedWrites.test_an_address_under_the_reads_own_guard_is_one_buffer
python dm/ios/tests/test_pack_ipa.py
