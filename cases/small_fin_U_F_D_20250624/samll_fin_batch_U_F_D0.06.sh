#!/bin/bash

set -euo pipefail
macro="$(cd -- "$(dirname -- "$0")" && pwd)/altogether.java"
if [[ ! -r "$macro" ]]; then
    echo "Cannot read macro: $macro" >&2
    exit 1
fi

# 设置仿真文件路径
SIM_FILE="${SIM_FILE:-/share/fandixiaLab/suguangsheng/Zhaoyang/improve_case/near_wall/small_fin_U_F_D_2025_6_24/fin-1.2-0.4-5-11.54o-200-0.2-u0-f1-n1-Y1-wall-0.5_test_remend_fieldfunc_30mm_nomesh_add_all_field.sim}"
if [[ ! -f "$SIM_FILE" ]]; then
    echo "Error: The simulation file $SIM_FILE does not exist!"
    exit 1
fi

# 获取目标路径
TARGET_FOLDER=$(dirname "$SIM_FILE")

# 参数设置
#offset_values=(0.061)
#frequencies=(1.0 1.5 2.0)
#velocities=(-0.25 0.0 0.25)
offset_values=(0.061 0.031)
frequencies=(2.0 3.0)
velocities=(0.2 -0.2)

# StarCCM路径
STARCCM_PATH="${STARCCM_PATH:-/share/soft/Siemens/17.04.008-R8/STAR-CCM+17.04.008-R8/star/bin/starccm+}"
echo "STARCCM_EXEC is set to: $STARCCM_PATH"

if [[ ! -x "$STARCCM_PATH" ]]; then
    echo "Error: The StarCCM+ executable at $STARCCM_PATH does not exist!"
    exit 1
fi

# 循环运行仿真
for frequency in "${frequencies[@]}"; do
    for velocity in "${velocities[@]}"; do
        for offset in "${offset_values[@]}"; do

            folder_name="${TARGET_FOLDER}/f${frequency}_U${velocity}_Offset${offset}"
            mkdir -p "$folder_name"
            sim_file="${folder_name}/simulation_f${frequency}_U${velocity}_Offset${offset}.sim"
            cp "$SIM_FILE" "$sim_file"
            echo "仿真文件已复制到: $sim_file"

            export OFFSET="$offset"
            export VELOCITY="$velocity"
            export FREQUENCY="$frequency"
            export SIM_FILE_PATH="$sim_file"
            export OUTPUT_DIR="$folder_name"

            "$STARCCM_PATH" -batch "$macro" -np 180 -power "$sim_file"

            echo "仿真完成：f=${frequency}, U=${velocity}, Offset=${offset}"

        done
    done
done


echo "所有仿真已完成"
