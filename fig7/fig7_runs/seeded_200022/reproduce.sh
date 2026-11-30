#!/usr/bin/env bash
# Re-run seeded_200022 exactly (cubff at commit f212e849027c98fcf4b242eccfb5fed435223e23, built with make CUDA=0). Results are thread-count independent.
CUBFF=${CUBFF:-./cubff}
mkdir -p out
"$CUBFF/bin/main" --lang bff_noheads --seed 200022 --max_epochs 128 --print_interval 16 --save_interval 128 --clear_interval 128 --checkpoint_dir out/ckpt --disable_output --log out/log.csv --initial_program $'[[{.>]-]\304\201]-]>.{[[00000000000000000000000000000000000000000000000'
