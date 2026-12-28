#!/usr/bin/env bash
# Usage: bash evaluate.sh run1
OUT="$HOME/results/${1:?give a run name, e.g. run1}"
GT="$HOME/ov_ws/src/open_vins/ov_data/euroc_mav/V1_01_easy.txt"
# OpenVINS columns: time, quaternion (4), position (3). TUM needs position first.
awk '!/^#/ {print $1, $6, $7, $8, $2, $3, $4, $5}' "$OUT/state_estimate.txt" > "$OUT/est.txt"
"$HOME/evo_env/bin/evo_ape" tum "$GT" "$OUT/est.txt" --align --t_max_diff 0.02 | tee "$OUT/ape.txt"
"$HOME/evo_env/bin/evo_rpe" tum "$GT" "$OUT/est.txt" --align --delta 1 --delta_unit m --t_max_diff 0.02 | tee "$OUT/rpe.txt"
