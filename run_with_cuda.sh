#!/bin/bash

# Run GPU Sleep Script with CUDA Environment
# This script ensures CUDA environment variables are set before running

# CUDA installation path (update if different)
CUDA_PATH="/usr/local/cuda-12.4"

# Set CUDA environment variables
export CUDA_HOME="$CUDA_PATH"
export CUDA_PATH="$CUDA_PATH"
export PATH="$CUDA_PATH/bin:$PATH"
export LD_LIBRARY_PATH="$CUDA_PATH/lib64:$LD_LIBRARY_PATH"

echo "CUDA environment variables set:"
echo "  CUDA_HOME=$CUDA_HOME"
echo "  LD_LIBRARY_PATH includes: $CUDA_PATH/lib64"
echo ""

# Check if conda environment is activated
if [ -z "$CONDA_DEFAULT_ENV" ]; then
    echo "Warning: No conda environment is activated"
    echo "Please activate the sleepGPU environment first:"
    echo "  conda activate sleepGPU"
    echo ""
    exit 1
fi

echo "Conda environment: $CONDA_DEFAULT_ENV"
echo ""

# Run the script with any provided arguments
python gpu_sleep.py "$@"
