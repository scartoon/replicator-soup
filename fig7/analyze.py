#!/usr/bin/env python3
"""Summarise the Figure 7 runs in fig7_runs/ (standard library only).

Usage: python3 analyze.py [fig7_runs]

Prints takeover rates at final-H cutoffs 1.0 and 0.5, how many runs ever reached
H >= 1.0 at a logged epoch (peak vs final), seed-lineage survival at epoch 128,
and the seeded runs whose lineage is alive but far below the usual ~30k tapes.
"""

import csv
import sys
from pathlib import Path

COLS = (
    "run_id,kind,cubff_seed,epochs,final_epoch,final_higher_entropy,takeover,ckpt_epoch,"
    "seed_exact,seed_near1,seed_near2,distinct_programs,top_program_count,wall_seconds"
).split(",")


def load(runs_dir: Path):
    runs = []
    for res in sorted(runs_dir.glob("*/result.csv")):
        row = dict(zip(COLS, next(csv.reader(res.open()))))
        with (res.parent / "log.csv").open() as f:
            hs = [float(r["higher_entropy"]) for r in csv.DictReader(f)]
        row["H"] = float(row["final_higher_entropy"])
        row["peakH"] = max(hs)
        row["near2"] = int(row["seed_near2"])
        row["exact"] = int(row["seed_exact"])
        runs.append(row)
    return runs


def pct(k, n):
    return f"{k}/{n} ({100 * k / n:.1f}%)"


def main():
    runs_dir = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).parent / "fig7_runs")
    runs = load(runs_dir)
    for kind in ("random", "seeded"):
        rs = [r for r in runs if r["kind"] == kind]
        n = len(rs)
        print(f"{kind}: n={n}")
        print(f"  final H >= 1.0: {pct(sum(r['H'] >= 1.0 for r in rs), n)}")
        print(f"  final H >= 0.5: {pct(sum(r['H'] >= 0.5 for r in rs), n)}")
        print(f"  peak H >= 1.0 at any logged epoch: {pct(sum(r['peakH'] >= 1.0 for r in rs), n)}")
        if kind == "seeded":
            alive = [r for r in rs if r["near2"] > 0]
            print(f"  seed lineage (edit dist <= 2) alive at epoch 128: {pct(len(alive), n)}")
            print(f"  exact seed alive at epoch 128: {pct(sum(r['exact'] > 0 for r in rs), n)}")
            big = sorted(r["near2"] for r in alive if r["near2"] >= 10000)
            if big:
                print(f"  lineage size when alive (>=10k): {big[0]} to {big[-1]}, median {big[len(big) // 2]}")
            print("  alive but under 10,000 tapes (the odd ones):")
            for r in sorted(alive, key=lambda r: r["near2"]):
                if r["near2"] < 10000:
                    print(
                        f"    {r['run_id']}: near2={r['near2']} exact={r['exact']} "
                        f"final H={r['H']:.6f} peak H={r['peakH']:.6f}"
                    )


if __name__ == "__main__":
    main()
