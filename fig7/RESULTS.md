# Figure 7 reproduction: results (2026-11-29/30)

1,000 BFF soups (`bff_noheads`, cubff defaults, 128 epochs), run one at a time on one core of an Apple M4 MacBook Air with cubff at `f212e849027c98fcf4b242eccfb5fed435223e23`. Half started fully random (seeds 100000 to 100499). The other half (seeds 200000 to 200499) had one copy of the Figure 4 replicator. The whole run took 5.4 hours of compute. Every run's folder is in [`fig7_runs/`](fig7_runs/), and `python3 analyze.py` recomputes every number below from those folders.

## Takeover rates

"H" is cubff's higher-order entropy, the paper's complexity measure, at the end of the run (epoch 128).

| | Paper (Fig. 7) | Final H ≥ 1.0 | Final H ≥ 0.5 | H ≥ 1.0 at any logged epoch |
|---|---|---|---|---|
| Random | 3/1000 (0.3%) | 2/500 (0.4%) | 3/500 (0.6%) | 2/500 (0.4%) |
| Seeded | ~22% | 29/500 (5.8%) | 133/500 (26.6%) | 131/500 (26.2%) |

- **The random rate matches the paper.**
- **The seeded rate depends on the cutoff, which the paper doesn't state.** The paper's 22% falls between the 5.8% at a cutoff of 1.0 and the 26.6% at 0.5.
- **Peak versus final.** 131 seeded runs reached H ≥ 1.0 at some logged epoch (every 16 epochs), but only 29 were still there at epoch 128. In a typical surviving run, H peaks around epoch 81 at about 1.0 and then falls to about 0.5 by epoch 128 (for example [`seeded_200055/log.csv`](fig7_runs/seeded_200055/log.csv)). So whether you count final or peak complexity is a second choice the paper leaves open.

## Eaten or slow?

At epoch 128 each seeded run counted the tapes holding the seed or a close descendant (within 2 edits). The answer is mostly "eaten":

- The seed's lineage was alive in 135 of 500 seeded runs (27.0%). The exact seed survived in 133.
- It's nearly all-or-nothing. In 133 of the 135 survivors the lineage held between 26,817 and 41,548 of the 131,072 tapes (median 33,796), about a quarter of the soup. In the other 365 runs it held none.
- No seeded run with a dead lineage reached H ≥ 0.5, and no random run contained the seed.

## The two odd runs

| Run | Lineage (≤ 2 edits) | Exact copies | Final H | What it looks like |
|---|---|---|---|---|
| `seeded_200156` | 3,994 | 772 | 0.482 | A late spreader: H stayed at the random baseline until epoch 113, then jumped from 0.19 to 0.48 by epoch 129. It's about a tenth of a normal survivor and was probably cut off mid-spread. |
| `seeded_200364` | 1 | 0 | 0.168 | One lone near-copy of the seed and no other sign of life. H never left the random baseline. |

To re-run `seeded_200156` and check the result byte for byte, use [`reproduce_seeded_200156.sh`](reproduce_seeded_200156.sh):

```
CUBFF=/path/to/cubff bash reproduce_seeded_200156.sh
```

It reports `MATCH` when your `log.csv` is identical to the committed one, and also recounts the live seed copies. A re-run on the same Mac on 2026-11-30 matched. Every other run has its own `fig7_runs/<run_id>/reproduce.sh`.

## Caveats

- The seed's ninth (non-coding) byte and the zero-filled rest of the tape are our choices, because the paper doesn't give them (see [README](README.md#two-judgment-calls)).
- 500 runs per arm give 95% intervals of about ±2 percentage points on the 5.8% seeded rate and ±4 points on the 26.6% one, and can't separate 0.3% from 0.4% for random soups.
