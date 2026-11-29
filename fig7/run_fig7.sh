#!/usr/bin/env bash
# Reproduce Figure 7 ("short" vs "seeded") of Agüera y Arcas et al. 2024, "Computational Life" (arXiv 2406.19108):
# BFF (cubff --lang bff_noheads) at default settings, 128 epochs per run, N_RANDOM unseeded + N_SEEDED runs seeded
# with one copy of the Figure 4 replicator. Paper: 3/1000 unseeded and ~22% seeded runs reach a state transition.
#
# Run (one core, keeps the Mac awake, safe to Ctrl-C and re-run; finished runs are skipped):
#   caffeinate -i bash run_fig7.sh
# Options (env vars): CUBFF=path/to/cubff  N_RANDOM=500  N_SEEDED=500  OUT=fig7_runs  KEEP_CKPT=0  JOBS=1
#
# Layout: $OUT/<run_id>/ has params.txt, reproduce.sh (exact command, pinned commit), log.csv (entropy every 16 epochs),
# result.csv (one row), and ckpt/ only if KEEP_CKPT=1. $OUT/summary.csv gathers all finished runs.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
CUBFF="$(cd "${CUBFF:-$HERE/../cubff}" && pwd)"
PIN=f212e849027c98fcf4b242eccfb5fed435223e23
N_RANDOM=${N_RANDOM:-500}; N_SEEDED=${N_SEEDED:-500}
OUT="${OUT:-$HERE/fig7_runs}"; KEEP_CKPT=${KEEP_CKPT:-0}; JOBS=${JOBS:-1}
EPOCHS=128
TAKEOVER_H=1.0   # paper gives no explicit Fig. 7 threshold; H>=1 is the Fig. 6 criterion (see README)
# Figure 4 replicator. The paper prints the non-coding byte as a space; we use byte 0x01 (a non-zero no-op, written ā
# in cubff's notation), followed by 47 zero bytes to fill the 64-byte tape, matching Figure 4's zero-filled layout.
SEED_PROG=$'[[{.>]-]ā]-]>.{[['"$(printf '0%.0s' $(seq 47))"

# --- checks ---
[ -x "$CUBFF/bin/main" ] || { echo "cubff not built at $CUBFF (see README.md)"; exit 1; }
HAVE=$(cd "$CUBFF" && git rev-parse HEAD 2>/dev/null || echo unknown)
[ "$HAVE" = "$PIN" ] || echo "WARNING: cubff is at $HAVE, expected pinned $PIN"
[ -x "$HERE/count_seed" ] || cc -O2 -o "$HERE/count_seed" "$HERE/count_seed.c"
mkdir -p "$OUT"
HDR="run_id,kind,cubff_seed,epochs,final_epoch,final_higher_entropy,takeover,ckpt_epoch,seed_exact,seed_near1,seed_near2,distinct_programs,top_program_count,wall_seconds"

run_one() {
  local i=$1 kind cseed rid d
  # interleave kinds so a partial night still gives balanced samples
  if (( i % 2 == 0 )); then kind=random; cseed=$(( 100000 + i/2 )); else kind=seeded; cseed=$(( 200000 + i/2 )); fi
  if [ "$kind" = random ] && (( i/2 >= N_RANDOM )); then return; fi
  if [ "$kind" = seeded ] && (( i/2 >= N_SEEDED )); then return; fi
  rid=$(printf '%s_%06d' $kind $cseed); d="$OUT/$rid"
  [ -f "$d/result.csv" ] && return          # done already (resume)
  rm -rf "$d"; mkdir -p "$d"
  local args=(--lang bff_noheads --seed $cseed --max_epochs $EPOCHS --print_interval 16 --save_interval $EPOCHS
              --clear_interval $EPOCHS --checkpoint_dir "$d/ckpt" --disable_output --log "$d/log.csv")
  [ $kind = seeded ] && args+=(--initial_program "$SEED_PROG")
  { echo "run_id=$rid"; echo "kind=$kind"; echo "cubff_seed=$cseed"; echo "epochs=$EPOCHS"
    echo "lang=bff_noheads num_programs=131072 mutation_prob=1/4096 (cubff defaults)"
    echo "cubff_commit=$HAVE"; echo "takeover_rule=final higher_entropy >= $TAKEOVER_H"
    echo "machine=$(uname -sm) $(sysctl -n machdep.cpu.brand_string 2>/dev/null || grep -m1 'model name' /proc/cpuinfo | cut -d: -f2)"
    echo "started=$(date -u +%FT%TZ)"; } > "$d/params.txt"
  { echo '#!/usr/bin/env bash'; echo "# Re-run $rid exactly (cubff at commit $PIN, built with make CUDA=0). Results are thread-count independent."
    printf 'CUBFF=${CUBFF:-./cubff}\nmkdir -p out\n"$CUBFF/bin/main"'
    for a in "${args[@]}"; do case "$a" in "$d"/*) a="out/${a#$d/}";; esac; printf ' %q' "$a"; done; echo; } > "$d/reproduce.sh"
  chmod +x "$d/reproduce.sh"
  local t0=$(date +%s)
  OMP_NUM_THREADS=1 "$CUBFF/bin/main" "${args[@]}" > "$d/stdout.txt" 2>&1
  local wall=$(( $(date +%s) - t0 ))
  local last; last=$(tail -1 "$d/log.csv")
  local fe=${last%%,*} H=${last##*,}
  local tk; tk=$(awk -v h="$H" -v t=$TAKEOVER_H 'BEGIN{print (h>=t)?1:0}')
  local ck; ck=$(ls "$d"/ckpt/*.dat | sort | tail -1)
  local cnt; cnt=$("$HERE/count_seed" "$ck")
  [ "$KEEP_CKPT" = 1 ] || rm -rf "$d/ckpt"
  rm -f "$d/stdout.txt"
  echo "$rid,$kind,$cseed,$EPOCHS,$fe,$H,$tk,$cnt,$wall" > "$d/result.csv.tmp" && mv "$d/result.csv.tmp" "$d/result.csv"
  echo "$(date +%H:%M:%S) $rid H=$H takeover=$tk counts=$cnt ${wall}s"
}
export -f run_one; export CUBFF PIN N_RANDOM N_SEEDED OUT KEEP_CKPT EPOCHS TAKEOVER_H SEED_PROG HAVE HERE

TOTAL=$(( 2 * (N_RANDOM > N_SEEDED ? N_RANDOM : N_SEEDED) ))
seq 0 $((TOTAL-1)) | xargs -P "$JOBS" -I{} bash -c 'run_one {}'

# summary
{ echo "$HDR"; cat "$OUT"/*/result.csv 2>/dev/null; } > "$OUT/summary.csv"
awk -F, 'NR>1{n[$2]++; t[$2]+=$7; h05[$2]+=($6>=0.5); if($2=="seeded"){a+=($9>0); c+=($11>0); sp+=($11>=1311)}}
  END{for(k in n) printf "%s: %d/%d took over at H>=1.0 (%.1f%%); %d/%d at H>=0.5 (%.1f%%)\n", k, t[k], n[k], 100*t[k]/n[k], h05[k], n[k], 100*h05[k]/n[k];
      if(n["seeded"]) printf "seeded: seed lineage (edit dist<=2) alive at end in %d/%d runs, >=1%% of soup in %d; exact seed alive in %d\n", c, n["seeded"], sp, a}' "$OUT/summary.csv" | tee "$OUT/summary.txt"
