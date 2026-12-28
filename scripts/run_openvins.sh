#!/usr/bin/env bash
# Usage: bash run_openvins.sh run1
source /opt/ros/humble/setup.bash
source "$HOME/ov_ws/install/setup.bash"
OUT="$HOME/results/${1:?give a run name, e.g. run1}"
mkdir -p "$OUT"
ros2 run ov_msckf run_subscribe_msckf --ros-args -r __ns:=/ov_msckf \
  -p config_path:="$HOME/ov_ws/install/ov_msckf/share/ov_msckf/config/euroc_mav/estimator_config.yaml" \
  -p verbosity:=INFO -p use_stereo:=true -p max_cameras:=2 \
  -p save_total_state:=true \
  -p filepath_est:="$OUT/state_estimate.txt" \
  -p filepath_std:="$OUT/state_deviation.txt" \
  -p filepath_gt:="$OUT/state_groundtruth.txt"
