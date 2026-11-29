# Experiment plan: does replicator density predict emergence?

*Draft, 2026-11-29. Compute figures are provisional until measured on the Mac.*

## Bottom line

Test whether a substrate's **replicator density** d (how often a randomly sampled program happens to be a replicator) predicts whether and how fast a soup on that substrate produces replicators, and separately what predicts whether they take over. The July 2026 follow-up ([arXiv 2607.01483](https://arxiv.org/abs/2607.01483)) supplies the two tools this needs, a direct replicator detector and a cheap random-sampling search, and its authors say they have not looked into why different dialects behave differently. No substrate map has been published since the 2024 paper posed the question.

Two other candidates were considered and set aside for now:

- **Does code evolve robustness over time?** Largely covered by [Coevolution of self-replication and function](https://arxiv.org/abs/2607.09211) (Z80), which measured robustness across successive replicator families and found pressure toward more compact replicators. A BFF version would be incremental and confounded (shorter replicators are trivially harder to hit).
- **What happens after takeover?** The deepest question but a weak first experiment: with fixed 64-byte tapes and a fixed soup size, a complexity plateau is nearly guaranteed by construction. Doing it properly needs variable-length programs and a better complexity measure. A good second project.

## What the papers claim

### Computational Life (arXiv 2406.19108, 2024)

A soup of 2^17 (131,072) programs of 64 random bytes. BFF is a Brainfuck variant with 10 instruction bytes; the other 246 byte values do nothing, and code, data and both heads share one tape, so programs can rewrite themselves. Each step, random pairs are joined into one 128-byte tape, run for at most 2^13 instruction reads, then split. Background mutation is 1/4096 per byte per epoch. There is no fitness function and no built-in copying.

- **Replicators arise and take over.** Evidence: a 1,000-run distribution of a complexity proxy plus one detailed case study. Replicators were not detected directly; the paper watched for a sudden drop in compressibility. Its "high-order entropy" is per-byte Shannon entropy minus a compression-based estimate of total information: near zero for random soup, jumping when the soup fills with copies.
- **Mostly from self-modification and interaction, not chance.** Evidence: 128-epoch runs (3 transitions in 1,000) vs 16k-epoch runs (about 40%). This alone doesn't separate the two, since run length is exactly what slow random search would need. The follow-up partly disagrees.
- **Mutation isn't needed**: with zero background mutation the transition happens "with roughly the same frequency."
- **Other substrates**: Forth gives trivial replicators almost immediately; Z80 and 8080 produce replicators; SUBLEQ and RSUBLEQ4 stayed random "even following billions of executions," though hand-written replicators (60 and 25 bytes) take over quickly once seeded. The tentative explanation is minimum replicator length, "not the sole factor." The paper has no general theory of which substrates work.

The "40% of runs within 16,000 epochs" figure is accurate (Figure 5 caption, Section 2.1), with caveats: it counts compression-detected takeover, not first appearance; it holds for one parameter set; and with 1,000 runs its standard error is about ±1.5 points (√(0.4 × 0.6 / 1000)).

### BFF: Simple explanations (arXiv 2607.01483, July 2026)

1. **A direct detector**: run a program against random partners for several generations and score copy fidelity (`CheckSelfRep` in cubff, `eval_selfrep` in Python). This measures **first appearance** rather than takeover.
2. **Soup vs random search**: the soup needs about 2.5 million interactions on average (100 seeds) for its first replicator. Uniform random 64-byte programs need about 29 million samples, but sampling from the byte distribution the soup drifts toward needs only 1.7 million, and a hand-tuned distribution as few as 94,000. "The BFF system is not better than our simple random process at finding self-replicators."
3. **Ancestry limits**: with copying between programs restricted, replicators still appear (more slowly) but no longer take over.

So first appearance and takeover are different events with different causes. If the default soup size is used, 2.5 million interactions is only about 38 epochs, while only 40% of runs take over within 16,000 epochs: replicators appear early and often, and most lineages die out. The bottleneck is takeover, which nobody has modelled.

### Related work

| Paper | Substrate | What it does | Overlap |
|---|---|---|---|
| [Tapes Together Strong](https://arxiv.org/abs/2609.10817) (Sep 2026) | Z80, 32-byte tapes, energy budget | Cooperation vs parasitism, well-mixed vs spatial soups | Low; lists "different instruction densities and hardware architectures" as open |
| [Coevolution of self-replication and function](https://arxiv.org/abs/2607.09211) (Jul 2026, v2 Sep) | Z80, 32-byte tapes | Rewards computing polynomials; successive replicator families; robustness after 1/4/8 byte mutations | High for robustness; partial for post-takeover |
| [BFF: Simple explanations](https://arxiv.org/abs/2607.01483) (Jul 2026) | BFF (`bff_selfmove`) | Detector; random search vs soup; ancestry limits | Supplies the tools for this plan |

None varies instruction set, tape length or mutation rate systematically, and none tests the SUBLEQ length hypothesis.

## The idea

If a fraction d of programs are replicators, drawing programs one at a time takes on average 1/d draws to hit one (a geometric distribution, like rolling a die until a six). The follow-up suggests that for discovery the soup behaves roughly like a random sampler with a drifting byte distribution. Then on any substrate the soup's mean time to first replicator should be about c/d, with d measured by sampling from the soup's own byte distribution and c close to 1. SUBLEQ's failure would just be a case where d is tiny: each extra byte a replicator strictly needs divides d by up to 256.

**Hypothesis 1 (discovery):** across substrates, time to first replicator ∝ 1/d, i.e. a straight line of slope −1 on a log-log plot.

**Hypothesis 2 (takeover):** whether a first replicator takes over is not predicted by d, but by properties of the replicators themselves, such as copy fidelity and length.

**Interesting outcomes:** hypothesis 1 holding across at least eight substrates whose d spans two or more powers of ten, with SUBLEQ on the same line; or systematic exceptions where the soup beats sampling by a large factor (showing what dynamics add beyond sampling); or a clear predictor of takeover, or a clear demonstration that d isn't one. The risk is that hypothesis 1 holds neatly and reads as unsurprising, so the takeover half and the SUBLEQ explanation carry the novelty.

## Conditions

| Group | Languages / settings | Why |
|---|---|---|
| BFF dialects | `bff`, `bff_noheads`, `bff8`, `bff8_noheads`, `bff_noheads_4bit`, `bff_perm`, `bff_selfmove` at 64 bytes, mutation 1/4096 | Same family, different instruction details; a spread of d |
| Positive controls | `forth`, `forthcopy`, `forthtrivial` | Replicators appear almost at once; anchors the fast end |
| Negative controls | `subleq`, `rsubleq4` | Never produced replicators; tests the length explanation |
| Tape length | `bff_noheads`, `bff_selfmove` at 32, 64, 128 bytes | Changes d sharply; check cubff allows this without recompiling |
| Mutation | `bff_noheads` at 0, 1/4096, 1/1024 | Mutation changes the byte distribution the soup samples from |

About 20 conditions. For each:

1. **Soup first appearance**: 20 seeds, detector on, stop at the first replicator, capped epoch budget. With 20 seeds the mean is known to about ±22% (1/√20), enough when conditions differ by factors of 10.
2. **Density d by sampling** from the soup's byte distribution (snapshot a few epochs in) and from uniform bytes, tested with the same detector, until about 10 hits (±30%). With zero hits in N samples, report d < 3/N at 95% (rule of three).
3. **Takeover**: 20 seeds for the 64-byte BFF dialects and controls (about 12 conditions), logging the compression metric and detector counts every 64 epochs, with soup snapshots at first appearance and at takeover.

## Seeded controls (Dar's suggestion)

Pair random soups with seeded ones to measure survival directly. Rather than only hand-written copiers, take the replicators each soup actually found (from the first-appearance runs) and drop one copy into a fresh random soup. The fraction that take over, p_take, is the survival probability hypothesis 2 is about. If replicators appear once per T epochs and each survives with probability p_take, expected time to takeover is about T ÷ p_take (one every 40 epochs with 1 in 100 surviving gives about 4,000 epochs). That splits the 2024 paper's 40% into two measurable pieces.

Where hand-written copiers exist (SUBLEQ 60 bytes, RSUBLEQ4 25, the 2024 BFF replicator, Forth), also run the hand-written seed. For SUBLEQ the 2024 paper already found seeds take over "quickly and often", so this checks our setup matches theirs.

For BFF, the 2024 paper's Figure 7 is the baseline: over 1,000 runs of 128 epochs, random soups transitioned 3 times (0.3%) and soups seeded with one copier about 22% of the time. That 22% mixes survival with speed. Seeded runs therefore log, every 16 epochs up to epoch 128, how many tapes are exact seed copies, close descendants (edit distance 1 and 2) and detector-positive, separating "eaten" (counts go to zero) from "slow" (alive and growing). See [`fig7/`](fig7/README.md).

A 20-run validation of the seeded condition already exposes a definitional problem: the seed was eaten in 13 of 20 runs and spread to roughly 30,000 to 40,000 of 131,072 tapes in the other 7, so the outcome looks all-or-nothing. All 7 passed high-order entropy 0.5 but only 1 passed 1.0, putting the seeded rate at about 35% or 5% depending on the cutoff (±11 points at n = 20), and the paper doesn't state its cutoff. This plan therefore **defines takeover by lineage**: a run is taken over when the seed's lineage (or, in unseeded runs, detector-positive programs) exceeds half the soup. Raw entropy is still logged so results can be reported at 0.5 and 1.0 too.

Plan: for each of the 12 takeover conditions, 20 seeded replicates with soup-found replicators plus 20 hand-seeded where a copier exists, each stopping once the seed lineage dies out or has clearly taken over.

## Compute (provisional)

Measured on one 2.3 GHz Xeon core per soup: about 125 ms per epoch before takeover and 0.5 to 0.7 s after. A 16k-epoch run with no takeover takes about 34 minutes; the baseline's one takeover run took 91 minutes. See [`baseline-2026-11-29/`](baseline-2026-11-29/RESULTS.md).

Every run stops shortly after takeover (the slow post-takeover phase isn't needed here), so a BFF takeover run costs at most about 34 minutes: about 90 core-hours for the 180 unseeded runs. About 480 seeded runs at roughly 5 minutes each add 40 core-hours, and first-appearance runs plus density sampling perhaps 20 more (assuming about 10,000 detector tests per second per core, unmeasured). **Total about 150 core-hours, or about 22 hours on 7 laptop cores**: two to three nights.

## Phases

1. **Phase 0, set up on the Mac.** Build cubff at the pinned commit (see README). Check that the same seed gives identical results on two machines.
2. **Phase 1, reproduce and time it (one night).** Default `bff_noheads`, 20 seeds: check first appearance against ~2.5 million interactions and takeover against 40%. If either is far off, stop and find out why. The Figure 7 reproduction belongs here too.
3. **Phase 2, density and first appearance across all conditions (one or two nights).**
4. **Phase 3, takeover and seeded runs (about two nights).**
5. **Phase 4, analysis.** One notebook that reads the results table and makes the log-log plot and the takeover comparison.

## Running unattended

A runner reads a sweep file listing every condition, expands it into one job per condition and seed, and runs jobs in parallel on all but one core under `caffeinate -i`. It skips finished jobs, so it can be killed and restarted at any time. A final script collects everything into one `results.csv`.

Each job writes a self-contained folder: exact parameters, random seed, cubff commit, machine details, full log, metrics, the seed soup for seeded runs, and a `reproduce.sh` that reruns the job at that commit. See the logging conventions in the [README](README.md).

## Open questions

- Can cubff set tape length without recompiling? (Phase 0.)
- Detector throughput per core (affects the compute estimate).
- Is the Figure 6 zero-mutation table read correctly? Confirm from the figure.

## Sources

- [Computational Life (arXiv 2406.19108)](https://arxiv.org/abs/2406.19108), Agüera y Arcas et al., 2024
- [BFF: Simple explanations for complex phenomena (arXiv 2607.01483)](https://arxiv.org/abs/2607.01483), Knierim et al., July 2026
- [Coevolution of self-replication and function in a digital primordial soup (arXiv 2607.09211)](https://arxiv.org/abs/2607.09211), Cicala et al., v2 Sep 2026
- [Tapes Together Strong (arXiv 2609.10817)](https://arxiv.org/abs/2609.10817), Jha et al., 2026
- [What Is Intelligence?, chapter 1](https://whatisintelligence.antikythera.org/chapter-01/), Agüera y Arcas (popular account)
- [cubff](https://github.com/paradigms-of-intelligence/cubff), commit f212e84
