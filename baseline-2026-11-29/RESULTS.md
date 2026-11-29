# Baseline bff_noheads soup, 2026-11-29

Machine: cloud VM, 4 cores Intel Xeon @ 2.3 GHz (Sapphire Rapids class, AVX-512), 15 GB RAM, CPU only.
cubff commit f212e849027c98fcf4b242eccfb5fed435223e23, built with `make CUDA=0`.
Parameters: cubff defaults (2^17 = 131,072 programs of 64 bytes, mutation_prob 1/4096 per byte per epoch), lang bff_noheads.
Seeds 1-4, run in parallel, OMP_NUM_THREADS=1 each, max_epochs 16384. Exact commands in seedN/cmd.txt (paths shortened to `./cubff` and `runs/` from the original cloud scratch paths; checkpoints are not in the repo).

| seed | takeover (higher-order entropy > 1) | wall time for 16,384 epochs |
|---|---|---|
| 1 | none (max H 0.36) | 2,034 s (34 min) |
| 2 | epoch ~11,585 (H jumps 0.12 -> 1.7 -> ~4.2 by 12,000) | 5,437 s (91 min) |
| 3 | none (max H 0.39) | 2,037 s (34 min) |
| 4 | none (max H 0.38) | 2,045 s (34 min) |

Per-epoch cost, single thread: ~125 ms before takeover (4 runs sharing the machine), ~0.5-0.7 s after takeover (about 4-5x slower, because replicators run long copy loops).
With all 4 threads on one soup: ~29 ms/epoch before takeover (threading scales roughly linearly).

Seed 2 evidence: distinct programs fell from 131,069 (epoch 10,241) to 41,958 (epoch 12,289); top programs share the motif
`[ ... < .. , .. } ... ] ... } .. , .. < ... [` (inspect with ../topprog.py on a checkpoint). Not yet confirmed with cubff's EvalSelfrep detector.
