
# Odometry from Papers to Real Data

**Combination 21:** OpenVINS (implementation and experiment) and VINS-Mono (paper-based comparison).

This repository contains the ROS 2 Humble setup, OpenVINS configuration, run/evaluation scripts, experiment figures, and evaluation output for the EuRoC MAV **V1_01_easy** sequence.

## 1. Repository Structure

- `config/` — OpenVINS estimator and Kalibr configuration files.
- `docs/problem_log.md` — Problems encountered during setup and execution, their diagnoses, and workarounds.
- `figures/` — Trajectory, error, and RViz figures.
- `results/` — Committed evaluation output currently available in this repository.
- `scripts/run_openvins.sh` — Launches OpenVINS and saves state estimates.
- `scripts/evaluate.sh` — Converts the OpenVINS state output to TUM format and computes APE and RPE using evo.

## 2. Tested Environment

- Operating system: Windows 11 with WSL 2
- Linux distribution: Ubuntu 22.04.5 LTS
- ROS 2: Humble
- Compiler: GCC 11
- CPU: Intel Core i5-8365U
- System RAM: 8 GB
- WSL 2 memory configuration: 5 GB memory and 8 GB swap
- GPU: No NVIDIA GPU used
- Dataset: EuRoC MAV, sequence `V1_01_easy`

## 3. OpenVINS Source Version

The experiment must be associated with the exact OpenVINS version used during the experiment.

To obtain the commit hash and date, run these commands inside the OpenVINS workspace:

```bash
git -C ~/ov_ws/src/open_vins rev-parse HEAD
git -C ~/ov_ws/src/open_vins log -1 --format=%cs
```

Record the returned commit hash and commit date in the report. The required date format is `YYYY.MM.DD`. Do not use the date of this assignment repository's commit as the OpenVINS version date.

## 4. Build OpenVINS

Install the dependencies required by OpenVINS and ROS 2 Humble. Then run:

```bash
mkdir -p ~/ov_ws/src
cd ~/ov_ws/src

git clone https://github.com/rpng/open_vins.git

cd ~/ov_ws

source /opt/ros/humble/setup.bash

export MAKEFLAGS="-j1"

colcon build --symlink-install --parallel-workers 1 \
  --cmake-args -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_CXX_FLAGS_RELEASE="-O1"
```

The build used one parallel worker and `-O1` optimization as workarounds during troubleshooting. These are build settings, not OpenVINS estimator parameters.

## 5. Prepare the EuRoC Dataset

The EuRoC ROS 1 bag was converted to a ROS 2 bag using `rosbags`.

Install the conversion package:

```bash
pip3 install rosbags "numpy<2"
```

Convert the dataset:

```bash
rosbags-convert --src V1_01_easy.bag --dst V1_01_easy
```

A metadata compatibility issue was encountered with ROS 2 Humble. When the generated `metadata.yaml` contained an empty list for `offered_qos_profiles`, the following adjustment was used:

```bash
sed -i "s/offered_qos_profiles: \[\]/offered_qos_profiles: ''/" V1_01_easy/metadata.yaml
```

Place the converted dataset at:

```text
~/datasets/V1_01_easy
```

If the dataset is stored somewhere else, update the playback command accordingly.

## 6. Run the Experiment

The experiment uses three terminals.

### Terminal 1: Start OpenVINS

Navigate to the repository directory and execute:

```bash
bash scripts/run_openvins.sh run1
```

The script saves the following files under `~/results/run1/`:

- `state_estimate.txt`
- `state_deviation.txt`
- `state_groundtruth.txt`

### Terminal 2: Start RViz

Run:

```bash
source /opt/ros/humble/setup.bash
source ~/ov_ws/install/setup.bash

ros2 launch ov_msckf subscribe.launch.py ov_enable:=false rviz_enable:=true
```

### Terminal 3: Play the Dataset

Run:

```bash
source /opt/ros/humble/setup.bash

ros2 bag play ~/datasets/V1_01_easy \
  --topics /cam0/image_raw /cam1/image_raw /imu0 \
  --rate 0.5
```

After bag playback finishes, stop the OpenVINS process in Terminal 1 using `Ctrl+C` if it has not already stopped.

## 7. Evaluate APE and RPE

Create a Python virtual environment for evo and install the package:

```bash
python3 -m venv ~/evo_env

~/evo_env/bin/pip install evo
```

Run the evaluation script from the repository root:

```bash
bash scripts/evaluate.sh run1
```

The evaluation script expects the ground-truth file at:

```text
~/ov_ws/src/open_vins/ov_data/euroc_mav/V1_01_easy.txt
```

The script generates:

- `est.txt` — estimated trajectory converted to TUM format.
- `ape.txt` — Absolute Pose Error evaluation.
- `rpe.txt` — Relative Pose Error evaluation.

The evaluation uses trajectory alignment and a maximum timestamp difference of 0.02 seconds. RPE is calculated using a translation delta of 1 metre.

## 8. Committed Evaluation Result

The repository currently contains the following run-1 evaluation summary:

| Run | ATE RMSE (m), evo | ATE RMSE (m), ov_eval | Observation |
|---|---:|---:|---|
| 1 | 0.855 | 0.862 | The reported error reaches 5.85 m at 138.8 seconds. |

These values describe the committed run-1 output only. They should not be interpreted as a ten-run aggregate.

If additional runs are discussed in the report, their corresponding result files should also be included in the repository so that the reported statistics can be checked and reproduced.

## 9. Troubleshooting

Problems encountered during setup and execution, together with their diagnoses and workarounds, are documented in:

[`docs/problem_log.md`](docs/problem_log.md)

