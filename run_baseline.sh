#!/usr/bin/env bash
# Reproducible baseline bff soup runs for cubff (CPU, macOS or Linux).
# Usage: ./run_baseline.sh [SEEDS="1 2 3 4"] [MAX_EPOCHS=16384] [THREADS_PER_RUN=1] [PARALLEL=4]
#   e.g. SEEDS="1 2 3 4 5 6 7 8" MAX_EPOCHS=32768 PARALLEL=8 ./run_baseline.sh
#
# Setup (once):
#   macOS:  brew install brotli libomp pkg-config
#   Linux:  sudo apt install build-essential libbrotli-dev pkg-config
#   git clone https://github.com/paradigms-of-intelligence/cubff && cd cubff
#   git checkout f212e849027c98fcf4b242eccfb5fed435223e23   # commit used for the baseline
#   make CUDA=0
#   (on Apple Silicon, if libomp isn't found: make CUDA=0 EXTRA_LDFLAGS="-I$(brew --prefix libomp)/include" \
#        LINK_FLAGS="$(pkg-config --libs libbrotlienc libbrotlicommon) -L$(brew --prefix libomp)/lib -lomp")
#
# Each run writes runs/<lang>_seed<N>/ with: cmd.txt (exact command + env), log.csv
# (epoch, brotli_size, soup_size, higher_entropy), ckpt/ (raw soup every 2048 epochs, ~8 MB each),
# time.txt (wall seconds) and machine.txt.
set -euo pipefail
CUBFF=${CUBFF:-./cubff}
LANG_=${LANG_:-bff_noheads}
SEEDS=${SEEDS:-"1 2 3 4"}
MAX_EPOCHS=${MAX_EPOCHS:-16384}
THREADS_PER_RUN=${THREADS_PER_RUN:-1}
PARALLEL=${PARALLEL:-4}
OUT=${OUT:-runs}
mkdir -p "$OUT"

run_one() {
  local seed=$1 d="$OUT/${LANG_}_seed$1"
  mkdir -p "$d"
  local cmd="$CUBFF/bin/main --lang $LANG_ --seed $seed --max_epochs $MAX_EPOCHS --print_interval 64 --save_interval 2048 --checkpoint_dir $d/ckpt --disable_output --log $d/log.csv"
  { echo "$cmd"; echo "OMP_NUM_THREADS=$THREADS_PER_RUN"; (cd "$CUBFF" && git rev-parse HEAD) 2>/dev/null || true; } > "$d/cmd.txt"
  { uname -a; (sysctl -n machdep.cpu.brand_string 2>/dev/null || grep -m1 'model name' /proc/cpuinfo) ; } > "$d/machine.txt"
  local t0=$(date +%s)
  OMP_NUM_THREADS=$THREADS_PER_RUN $cmd > "$d/stdout.txt" 2>&1
  echo "wall_seconds $(( $(date +%s) - t0 ))" > "$d/time.txt"
  # First epoch where higher-order entropy exceeds 1.0 (rough takeover marker)
  awk -F, -v s=$seed 'NR>1 && $4>1.0 {print "seed " s ": takeover (H>1) at epoch " $1; f=1; exit} END{if(!f) print "seed " s ": no takeover by end"}' "$d/log.csv" | tee "$d/summary.txt"
}
export -f run_one; export CUBFF LANG_ MAX_EPOCHS THREADS_PER_RUN OUT
printf "%s\n" $SEEDS | xargs -P "$PARALLEL" -I{} bash -c 'run_one {}'
