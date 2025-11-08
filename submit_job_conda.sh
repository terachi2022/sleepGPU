#!/bin/bash
#$ -S /bin/bash
#$ -l h100=1,s_vmem=100G
#$ -N sleepGPU
#$ -cwd
#$ -e logs/$JOB_NAME.$JOB_ID.err
#$ -o logs/$JOB_NAME.$JOB_ID.out

# Grid Engine job submission script for GPU Sleep Script (Conda version)
# This script allocates GPU resources and runs the GPU sleep script using conda

# Create logs directory if it doesn't exist
mkdir -p logs

# Initialize conda for bash shell
eval "$(conda shell.bash hook)"

# Activate conda environment and run the GPU sleep script
conda activate sleepGPU
python gpu_sleep.py
