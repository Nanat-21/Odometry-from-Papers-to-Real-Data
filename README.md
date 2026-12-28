# Odometry from papers to real data: OpenVINS and VINS-Mono

Combination 21: OpenVINS (replicated) and VINS-Mono (paper comparison).

Status: work in progress. Results are provisional.

## Folders
- `config/`: OpenVINS EuRoC settings used for the runs
- `docs/`: problem log
- `figures/`: trajectory and error plots
- `results/`: estimated trajectory and evo output
- `scripts/`: run and evaluation scripts

## Setup
- Windows 11 with WSL2, Ubuntu 22.04.5
- ROS 2 Humble, GCC 11
- Intel i5-8365U, 8 GB RAM (WSL limited to 5 GB + 8 GB swap), no NVIDIA GPU
- OpenVINS: https://github.com/rpng/open_vins (commit date: TODO)
- Dataset: EuRoC V1_01_easy

## Build
    mkdir -p ~/ov_ws/src && cd ~/ov_ws/src
    git clone https://github.com/rpng/open_vins.git
    cd ~/ov_ws
    source /opt/ros/humble/setup.bash
    export MAKEFLAGS="-j1"
    colcon build --symlink-install --parallel-workers 1 \
      --cmake-args -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_FLAGS_RELEASE="-O1"

Changed from default: -O1 optimisation and one build job.

## Prepare the data
    pip3 install rosbags "numpy<2"
    rosbags-convert --src V1_01_easy.bag --dst V1_01_easy
    sed -i "s/offered_qos_profiles: \[\]/offered_qos_profiles: ''/" V1_01_easy/metadata.yaml

## Run
Terminal 1:

    bash scripts/run_openvins.sh run1

Terminal 2 (RViz):

    source /opt/ros/humble/setup.bash
    source ~/ov_ws/install/setup.bash
    ros2 launch ov_msckf subscribe.launch.py ov_enable:=false rviz_enable:=true

Terminal 3 (data):

    source /opt/ros/humble/setup.bash
    ros2 bag play ~/datasets/V1_01_easy --topics /cam0/image_raw /cam1/image_raw /imu0 --rate 0.5

After the bag ends, press Ctrl+C in terminal 1.

## Evaluate
Install evo in its own environment, then run the script:

    python3 -m venv ~/evo_env && ~/evo_env/bin/pip install evo
    bash scripts/evaluate.sh run1

## Results so far
| Run | ATE RMSE (m), evo | ATE RMSE (m), ov_eval | Note |
|-----|------|------|------|
| 1 | 0.855 | 0.862 | Error jumps to 5.85 m at 138.8 s |

See [docs/problem_log.md](docs/problem_log.md) for the problems encountered.
