#!/usr/bin/env bash
# Re-run seeded_200156, the oddest Figure 7 run: the seed survived (3,994 close copies at epoch 128)
# but stayed far below the usual ~30k tapes and below the takeover cutoff (final H = 0.482339).
#
# Usage:  CUBFF=/path/to/cubff bash reproduce_seeded_200156.sh
# cubff must be at commit f212e849027c98fcf4b242eccfb5fed435223e23 and built (see ../README.md).
# Takes about 20 seconds on one core. Output goes to ./out_seeded_200156/.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
CUBFF="${CUBFF:-$HERE/../cubff}"
PIN=f212e849027c98fcf4b242eccfb5fed435223e23
[ -x "$CUBFF/bin/main" ] || { echo "cubff not built at $CUBFF; set CUBFF=/path/to/cubff"; exit 1; }
HAVE=$(cd "$CUBFF" && git rev-parse HEAD 2>/dev/null || echo unknown)
[ "$HAVE" = "$PIN" ] || echo "WARNING: cubff is at $HAVE, expected $PIN; results may differ"

# Figure 4 replicator, 16 bytes: the 9th byte is 0x01 (written as \xc4\x81, i.e. "ā", in cubff's notation),
# then 47 zero bytes (written '0' in cubff's notation) to fill the 64-byte tape. Same bytes as run_fig7.sh.
SEED=$'[[{.>]-]\xc4\x81]-]>.{[['"$(printf '0%.0s' $(seq 47))"

OUT="${OUT:-$PWD/out_seeded_200156}"
rm -rf "$OUT"; mkdir -p "$OUT"
OMP_NUM_THREADS=1 "$CUBFF/bin/main" --lang bff_noheads --seed 200156 --max_epochs 128 \
  --print_interval 16 --save_interval 128 --clear_interval 128 \
  --checkpoint_dir "$OUT/ckpt" --disable_output --log "$OUT/log.csv" --initial_program "$SEED" > "$OUT/stdout.txt" 2>&1

echo "log: $OUT/log.csv"
EXPECT="$HERE/fig7_runs/seeded_200156/log.csv"
if [ -f "$EXPECT" ]; then
  if cmp -s "$OUT/log.csv" "$EXPECT"; then echo "MATCH: identical to the committed log.csv"
  else echo "DIFFERENT from the committed log.csv:"; diff "$EXPECT" "$OUT/log.csv" || true; fi
else
  tail -1 "$OUT/log.csv"; echo "(expected last line: 129,7821231,131072,0.482339)"
fi
# Optional: count live seed copies in the epoch-128 checkpoint (prints ckpt_epoch,exact,near1,near2,distinct,top).
if [ -f "$HERE/count_seed.c" ]; then
  [ -x "$HERE/count_seed" ] || cc -O2 -o "$HERE/count_seed" "$HERE/count_seed.c"
  echo "seed counts: $("$HERE/count_seed" "$(ls "$OUT"/ckpt/*.dat | sort | tail -1)")  (expected 129,772,3768,3994,128060,168)"
fi
