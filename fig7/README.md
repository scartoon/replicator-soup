# Figure 7 reproduction: random vs seeded BFF soups, 128 epochs

**Results:** the full 1,000-run reproduction finished on 2026-11-30. See [`RESULTS.md`](RESULTS.md), and recompute it with `python3 analyze.py`. To re-run the oddest seeded run, use [`reproduce_seeded_200156.sh`](reproduce_seeded_200156.sh).

**Run tonight (one core, keeps the Mac awake, safe to stop and restart):**

```
caffeinate -i bash run_fig7.sh
```

Run it from this `fig7` folder with cubff checked out and built next to it at `../cubff` (or set `CUBFF=/path/to/cubff`). Results go to `fig7_runs/`. If the laptop sleeps or you press Ctrl-C, run the same command again: finished runs are skipped and an interrupted run restarts from scratch (about 15 to 30 seconds lost).

## One-time setup (macOS)

```
brew install brotli libomp pkg-config
git clone https://github.com/paradigms-of-intelligence/cubff ../cubff
cd ../cubff && git checkout f212e849027c98fcf4b242eccfb5fed435223e23 && make CUDA=0 && cd -
```

If the build can't find OpenMP on Apple Silicon, see the fallback make line in `../run_baseline.sh`.

## What it does

It runs 1,000 soups of `bff_noheads` at cubff defaults (131,072 programs of 64 bytes, mutation 1/4096 per byte per epoch), 128 epochs each. Half start fully random (cubff seeds 100000 to 100499). The other half (seeds 200000 to 200499) have one tape replaced with the Figure 4 replicator `[[{.>]-] ]-]>.{[[` followed by zero bytes. Random and seeded runs alternate, so stopping early still gives a balanced sample. Each run uses one thread (`OMP_NUM_THREADS=1`). I checked that cubff's output doesn't depend on the thread count.

Each run gets its own folder, for example `fig7_runs/seeded_200001/`. It holds:

- `params.txt`: all parameters, the cubff commit, the machine and the start time
- `reproduce.sh`: the exact command, so Dar can re-run that one soup and get an identical `log.csv`
- `log.csv`: higher-order entropy every 16 epochs
- `result.csv`: one summary row

`fig7_runs/summary.csv` collects every finished run, and `summary.txt` gives the takeover rates.

At epoch 128 every run also counts live copies of the seed with `count_seed.c` (it compiles itself on first use). `seed_exact` counts tapes that contain the seed's 16 instructions in order, ignoring non-instruction bytes. `seed_near1` and `seed_near2` count tapes within 1 or 2 edits of the seed, which are its close descendants. This is what separates "eaten" from "slow": an eaten seed reads zero, while a slow one is alive but below the takeover threshold. Checkpoints are deleted after counting to save disk, about 8 MB per run. Set `KEEP_CKPT=1` to keep them.

## Two judgment calls

The paper doesn't fully specify either of these.

1. **The seed's non-coding byte.** The paper prints the seed with a space standing in for a "non-coding" byte and doesn't give its value. I used byte 0x01, a non-zero no-op. The paper also doesn't say whether the rest of the tape was zeros or random. I used zeros, which matches the Figure 4 layout.
2. **The takeover threshold.** Figure 7 is a histogram of final complexity with no stated cutoff. The only explicit threshold in the paper is "complexity at least 1" (Figure 6), so `takeover` uses H ≥ 1.0. `summary.txt` also reports H ≥ 0.5, and `summary.csv` keeps the raw H for every run, so any cutoff can be applied afterwards.

## Validation in the cloud sandbox (24 runs)

On a 2.3 GHz Xeon core, a soup where nothing happens takes about 15 s, and one where the seed spreads takes 22 to 31 s. Of 20 seeded runs, the seed was eaten in 13 (zero copies left at epoch 128). In the other 7 it spread to about 30,000 to 40,000 tapes, roughly a quarter of the soup. Only 1 of those 7 reached H ≥ 1.0, while all 7 reached H ≥ 0.5. So the threshold choice moves the seeded rate between about 5% and 35% on this small sample, and the paper's 22% falls in between. None of the 4 random runs took over, as expected.

**Estimated wall time for the full 1,000 runs on one core:** about 4.5 to 5 hours at the sandbox's per-core speed. On an Apple Silicon core it is probably faster, but I haven't measured that. Disk use is a few MB in total.
