# Problems encountered

| Symptom | Diagnosis | Fix |
|---------|-----------|-----|
| Random compiler and linker crashes | stress-ng bit errors; Windows Memory Diagnostic reported hardware problems | Retried the build; hardware fault remains |
| g++-11 crashed on an empty program | debsums showed cc1plus had changed | Reinstalled the compiler |
| ros2 bag info could not read metadata | Humble expects a string for offered_qos_profiles | Edited metadata.yaml |
| Crash with save_total_state from the launch file | Boost error on a path with no folder | Ran the node with full file paths |
