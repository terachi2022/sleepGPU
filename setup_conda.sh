#!/bin/bash

# Conda Environment Setup Script for GPU Sleep Script
# This script creates a conda environment and installs required packages

set -e

echo "=========================================="
echo "Conda Environment Setup for GPU Sleep Script"
echo "=========================================="
echo ""

# Environment name
ENV_NAME="sleepGPU"

# Check if conda is installed
if ! command -v conda &> /dev/null; then
    echo "Error: conda is not installed or not in PATH"
    echo ""
    echo "Please install Miniconda or Anaconda first:"
    echo "  https://docs.conda.io/en/latest/miniconda.html"
    echo ""
    exit 1
fi

echo "Conda version:"
conda --version
echo ""

# Check if environment already exists
if conda env list | grep -q "^${ENV_NAME} "; then
    echo "Warning: Conda environment '${ENV_NAME}' already exists"
    read -p "Do you want to remove and recreate it? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Removing existing environment..."
        conda env remove -n ${ENV_NAME} -y
        echo "Environment removed"
    else
        echo "Keeping existing environment"
        echo "To activate it, run: conda activate ${ENV_NAME}"
        exit 0
    fi
fi

echo "Step 1: Creating conda environment '${ENV_NAME}'..."
echo "=========================================="

# Create conda environment with Python 3.12
conda create -n ${ENV_NAME} python=3.12 -y

echo ""
echo "Environment created successfully"
echo ""

echo "Step 2: Installing CuPy for CUDA 12.x..."
echo "=========================================="

# Activate environment and install CuPy
# Note: We use conda run to execute commands in the environment
conda run -n ${ENV_NAME} pip install cupy-cuda12x

echo ""
echo "CuPy installed successfully"
echo ""

echo "Step 3: Verifying CUDA availability..."
echo "=========================================="

# Test CUDA availability
CUDA_TEST=$(conda run -n ${ENV_NAME} python -c "
import cupy as cp
try:
    print('CUDA Available: True')
    print(f'CUDA Version: {cp.cuda.runtime.runtimeGetVersion()}')
    print(f'CuPy Version: {cp.__version__}')
    device = cp.cuda.Device(0)
    print(f'GPU Device: {device.compute_capability}')
    print(f'GPU Memory: {device.mem_info[1] / 1024**3:.2f} GB')
except Exception as e:
    print(f'CUDA Available: False')
    print(f'Error: {e}')
" 2>&1)

echo "$CUDA_TEST"
echo ""

if echo "$CUDA_TEST" | grep -q "CUDA Available: True"; then
    echo "✓ CUDA is available and working"
else
    echo "⚠ Warning: CUDA is not available"
    echo ""
    echo "This is expected if:"
    echo "  - You don't have an NVIDIA GPU"
    echo "  - NVIDIA drivers are not installed"
    echo "  - CUDA toolkit is not installed"
    echo ""
    echo "The environment is set up, but GPU functionality will not work."
    echo ""
    echo "To install CUDA toolkit:"
    echo "  https://developer.nvidia.com/cuda-downloads"
fi

echo ""
echo "Step 4: Creating logs directory..."
echo "=========================================="

# Create logs directory if it doesn't exist
if [ ! -d "logs" ]; then
    mkdir -p logs
    echo "✓ logs directory created"
else
    echo "✓ logs directory already exists"
fi

echo ""
echo "=========================================="
echo "Conda Environment Setup Complete"
echo "=========================================="
echo ""
echo "Environment name: ${ENV_NAME}"
echo "Python version: 3.12"
echo "CuPy: Installed (CUDA 12.x)"
echo ""
echo "To activate the environment, run:"
echo "  conda activate ${ENV_NAME}"
echo ""
echo "To deactivate the environment, run:"
echo "  conda deactivate"
echo ""
echo "To run the GPU sleep script:"
echo "  conda activate ${ENV_NAME}"
echo "  python gpu_sleep.py"
echo ""
echo "To remove the environment:"
echo "  conda env remove -n ${ENV_NAME}"
echo ""

exit 0
