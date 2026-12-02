# replicator-soup

Experiments on computational life: "primordial soups" of random programs in which self-replicators appear and take over the soup, with no fitness function and no built-in copying. A side project by Simon Cartoon, with Dar Sandler.

> **Status (December 2026): wrapped up.** The finished result is a reproduction of Figure 7 of [Computational Life (arXiv 2406.19108)](https://arxiv.org/abs/2406.19108) with the open-source [cubff](https://github.com/paradigms-of-intelligence/cubff) simulator: random soups took over in 0.4% of 500 runs (paper: 0.3%), and soups seeded with one replicator in 5.8% at a high-order entropy cutoff of 1.0 or 26.6% at 0.5 (paper: about 22%). See [`fig7/RESULTS.md`](fig7/RESULTS.md). The substrate sweep in [`PLAN.md`](PLAN.md) was not run; its central question is largely addressed by [BFF: Simple explanations for complex phenomena (arXiv 2607.01483)](https://arxiv.org/abs/2607.01483).

## How this started

This project was inspired by Blaise Agüera y Arcas's book [*What Is Intelligence?*](https://whatisintelligence.antikythera.org/chapter-01/), whose first chapter tells the story of a soup of random Brainfuck-like programs that, left to interact, gives rise to self-copying code. That story led to the research papers behind it and to the open-source simulator, and this repo is where we try to answer some of the questions they leave open.

The book is a popular account, and a few of its claims go further than the papers' evidence. It says the code "evolves clever strategies to increase its robustness to such damage" (neither BFF paper measures this), it describes complexity continuing to rise after the transition (from a single run; the 2024 paper's averaged data rise and then fall back), and it generalizes to life arising "whenever conditions permit" without mentioning that the SUBLEQ soups never produced replicators. We treat those as hypotheses and work from the papers below.

## Background: what the papers show

**[Computational Life (arXiv 2406.19108)](https://arxiv.org/abs/2406.19108)**, Agüera y Arcas et al., 2024. A soup of 2^17 (131,072) programs of 64 random bytes in BFF, a Brainfuck variant whose code, data and read/write heads share one tape. Random pairs are joined, run for up to 8,192 steps, and split again; background mutation is 1/4096 per byte per epoch. Self-replicators arise and take over: about 40% of runs show a "state transition" within 16,000 epochs. The transition is detected indirectly, through a jump in "high-order entropy" (the soup suddenly becomes highly compressible because it fills with copies), not by detecting replicators. Forth and Z80 soups also produce replicators; SUBLEQ soups never did, though hand-written SUBLEQ replicators take over once seeded. The paper has no theory of which substrates work. Its Figure 7 compares 128-epoch runs: random soups transitioned 3 times in 1,000, soups seeded with one hand-written replicator about 22% of the time.

**[BFF: Simple explanations for complex phenomena (arXiv 2607.01483)](https://arxiv.org/abs/2607.01483)**, Knierim et al., July 2026. Adds a direct replicator detector (`CheckSelfRep` in cubff) and shows that, for *discovering* a first replicator, the soup is no better than random sampling from the right byte distribution: first appearance takes about 2.5 million interactions, while takeover is much rarer. So appearance and takeover are different events, and takeover is the real bottleneck. The authors say they haven't looked into why different systems behave differently.

Simulator: [paradigms-of-intelligence/cubff](https://github.com/paradigms-of-intelligence/cubff), pinned at commit **`f212e849027c98fcf4b242eccfb5fed435223e23`**. Only public papers and open-source code are used in this repo.

## Current work plan

Full plan, with the reasoning and statistics: [`PLAN.md`](PLAN.md). In short:

1. **Main question: does replicator density predict emergence?** For about 20 substrates already in cubff (BFF dialects, Forth as a fast control, SUBLEQ/RSUBLEQ4 as never-works controls, plus tape-length and mutation variations), measure d, the fraction of randomly sampled programs that are replicators. If the soup is effectively a random sampler, time to first replicator should be about 1/d, a slope of −1 on a log-log plot, and SUBLEQ's failure should fall on the same line. Separately, ask what predicts **takeover**, which d probably doesn't.
2. **Seeded controls (Dar's suggestion).** Drop one replicator into a fresh random soup and see whether it takes over. Using the replicators the soups themselves found gives p_take, the survival probability, which together with the appearance rate splits the paper's "40%" into two measurable parts. Hand-written copiers are run too where they exist.
3. **Figure 7 reproduction (done).** 500 random and 500 seeded 128-epoch BFF soups, in [`fig7/`](fig7/README.md). At epoch 128 each seeded run counts live copies of the seed (exact, and within 1 or 2 edits) to separate a seed that was **eaten** from one that is **alive but slow**. Results: [`fig7/RESULTS.md`](fig7/RESULTS.md). Random soups took over in 0.4% of runs (paper: 0.3%). Seeded soups took over in 5.8% at a cutoff of H ≥ 1.0 and 26.6% at 0.5 (paper: ~22%). The seed was mostly eaten: its lineage survived in 27% of runs, nearly always at about a quarter of the soup.
4. **The takeover-threshold problem.** The paper doesn't state what entropy cutoff Figure 7 uses. In a 20-run validation, 7 of 20 seeds spread to about a quarter of the soup; all 7 passed entropy 0.5 but only 1 passed 1.0, so the seeded "takeover rate" is about 35% or 5% depending on the cutoff, with the paper's 22% in between. We therefore log raw entropy for every run, report both cutoffs, and define takeover in the main experiment by lineage (the replicator's lineage holds more than half the soup).

Status: a 4-seed baseline is done (1 takeover, at epoch ~11,585; [`baseline-2026-11-29/`](baseline-2026-11-29/RESULTS.md)). The full Figure 7 run is done ([`fig7/RESULTS.md`](fig7/RESULTS.md)): 1,000 runs took 5.4 core-hours on an Apple M4, about 20 seconds per run. The sweep (about 150 core-hours) was not run; see the status note at the top.

## What's in the repo

| Path | What it is |
|---|---|
| [`PLAN.md`](PLAN.md) | The experiment plan: does replicator density predict which substrates produce replicators, and what predicts takeover |
| [`run_baseline.sh`](run_baseline.sh) | Baseline `bff_noheads` soups, several seeds, 16,384 epochs each |
| [`baseline-2026-11-29/`](baseline-2026-11-29/RESULTS.md) | Results of the first baseline (4 seeds, 1 takeover), with exact commands and logs |
| [`fig7/`](fig7/README.md) | Reproduction of the 2024 paper's Figure 7: 500 random vs 500 seeded soups, 128 epochs each. Results in [`fig7/RESULTS.md`](fig7/RESULTS.md), every run's folder in `fig7/fig7_runs/` |
| [`topprog.py`](topprog.py) | Prints the most common programs in a cubff checkpoint |

## Setup (macOS, CPU only)

From the repo root:

```
brew install brotli libomp pkg-config
git clone https://github.com/paradigms-of-intelligence/cubff
cd cubff && git checkout f212e849027c98fcf4b242eccfb5fed435223e23
make EXTRA_LDFLAGS="-I$(brew --prefix libomp)/include" \
     LINK_FLAGS="$(pkg-config --libs libbrotlienc libbrotlicommon) -L$(brew --prefix libomp)/lib -lomp"
cd ..
```

cubff's Makefile disables CUDA on macOS automatically. The extra flags point Apple's compiler at Homebrew's OpenMP, which is installed outside the default search paths. On Linux: `sudo apt install build-essential libbrotli-dev pkg-config`, then `make CUDA=0`.

The scripts expect cubff at `./cubff` (it is git-ignored). Set `CUBFF=/path/to/cubff` to use another location.

Smoke test (a few seconds):

```
OMP_NUM_THREADS=1 ./cubff/bin/main --lang bff_noheads --seed 1 --max_epochs 64 --print_interval 16 --disable_output --log /tmp/smoke.csv && cat /tmp/smoke.csv
```

## Running on one core

Every script runs soups with `OMP_NUM_THREADS=1`. cubff's output for a given seed does not depend on the thread count, so one thread per soup and several soups side by side is the most efficient use of a laptop, and the results match runs made with more threads.

For long runs, wrap the command in `caffeinate -i` so the Mac doesn't sleep:

```
cd fig7 && caffeinate -i bash run_fig7.sh            # Figure 7, ~1,000 short runs, one core
SEEDS="1 2 3 4" PARALLEL=4 caffeinate -i ./run_baseline.sh   # 16k-epoch baselines, 4 cores
```

`run_fig7.sh` can be stopped and restarted: finished runs are skipped. Rough timings on a 2.3 GHz Xeon core: about 125 ms per epoch before takeover and 0.5 to 0.7 s after, so a 16,384-epoch run takes about 34 minutes without takeover. A 128-epoch Figure 7 run takes 15 to 30 seconds. Apple Silicon is probably faster but hasn't been measured yet.

## Logging conventions

The goal is that anyone can rerun any single result without our setup.

1. **One folder per run**, named by kind and seed (for example `fig7_runs/seeded_200001/`). It is self-contained.
2. **Every folder records how it was made**: the exact command line (`cmd.txt` or `reproduce.sh`), `OMP_NUM_THREADS`, the random seed, all parameters, the cubff commit hash, the machine (`uname`, CPU model) and the start time (`params.txt` / `machine.txt`).
3. **`reproduce.sh` reruns that one soup** from a cubff checkout at the pinned commit and should produce an identical `log.csv`.
4. **Logs are cubff's CSV** (`epoch, brotli_size, soup_size, higher_entropy`), written with `--log` and `--disable_output`. Per-run summaries go in `result.csv`; sweeps collect them into one `summary.csv`.
5. **Raw entropy is always kept**, so any takeover threshold can be applied afterwards. Thresholds used in summaries are written into `params.txt`.
6. **Checkpoints (~8 MB each) are not committed.** They are git-ignored; keep them locally when needed (`KEEP_CKPT=1` for Figure 7).
7. **Language rules travel by commit.** The pinned cubff commit fixes the source file for each language. Any language we add or change gets committed here next to the results that used it.
8. **Results folders are dated** (`baseline-YYYY-MM-DD/`) and carry a short `RESULTS.md` saying what was run, on what machine, and what came out.
