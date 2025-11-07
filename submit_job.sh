#!/bin/bash
#$ -S /bin/bash
#$ -l h100=1,s_vmem=100G
#$ -N sleepGPU
#$ -cwd
#$ -e logs/$JOB_NAME.$JOB_ID.err
#$ -o logs/$JOB_NAME.$JOB_ID.out

# Grid Engine job submission script for GPU Sleep Script
# This script allocates GPU resources and runs the GPU sleep script

# Create logs directory if it doesn't exist
mkdir -p logs

# Activate UV environment and run the GPU sleep script
uv run --env sleepGPU python gpu_sleep.py
