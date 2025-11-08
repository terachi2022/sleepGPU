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

# Source bashrc to initialize conda
source ~/.bashrc

# Set CUDA environment variables (update path if different)
CUDA_PATH="/usr/local/cuda-12.4"
export CUDA_HOME="$CUDA_PATH"
export CUDA_PATH="$CUDA_PATH"
export PATH="$CUDA_PATH/bin:$PATH"
export LD_LIBRARY_PATH="$CUDA_PATH/lib64:$LD_LIBRARY_PATH"

echo "CUDA environment variables set:"
echo "  CUDA_HOME=$CUDA_HOME"
echo "  LD_LIBRARY_PATH includes: $CUDA_PATH/lib64"
echo ""

# Activate conda environment
conda activate sleepGPU

echo "Conda environment activated: $CONDA_DEFAULT_ENV"
echo "Python: $(which python)"
echo ""

# Run the GPU sleep script
python gpu_sleep.py
