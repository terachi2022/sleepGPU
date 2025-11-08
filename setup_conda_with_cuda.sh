#!/bin/bash

# Conda Environment Setup Script with CUDA Configuration
# This script creates a conda environment and configures CUDA paths

set -e

echo "=========================================="
echo "Conda Environment Setup with CUDA 12.4"
echo "=========================================="
echo ""

# CUDA installation path
CUDA_PATH="/usr/local/cuda-12.4"

# Environment name
ENV_NAME="sleepGPU"

# Check if CUDA exists
if [ ! -d "$CUDA_PATH" ]; then
    echo "Warning: CUDA not found at $CUDA_PATH"
    echo "Please update CUDA_PATH in this script if your CUDA is installed elsewhere"
    echo ""
    read -p "Continue anyway? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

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

echo "Step 2: Configuring CUDA environment variables..."
echo "=========================================="

# Get conda environment path
ENV_PATH=$(conda info --envs | grep "^${ENV_NAME} " | awk '{print $NF}')

if [ -z "$ENV_PATH" ]; then
    echo "Error: Could not determine environment path"
    exit 1
fi

echo "Environment path: $ENV_PATH"

# Create activation script directory if it doesn't exist
mkdir -p "$ENV_PATH/etc/conda/activate.d"
mkdir -p "$ENV_PATH/etc/conda/deactivate.d"

# Create activation script to set CUDA environment variables
cat > "$ENV_PATH/etc/conda/activate.d/cuda_env.sh" << EOF
#!/bin/bash
# Set CUDA environment variables

export CUDA_HOME="$CUDA_PATH"
export CUDA_PATH="$CUDA_PATH"
export PATH="$CUDA_PATH/bin:\$PATH"
export LD_LIBRARY_PATH="$CUDA_PATH/lib64:\$LD_LIBRARY_PATH"

echo "CUDA environment variables set:"
echo "  CUDA_HOME=$CUDA_HOME"
echo "  LD_LIBRARY_PATH includes: $CUDA_PATH/lib64"
EOF

# Create deactivation script to unset CUDA environment variables
cat > "$ENV_PATH/etc/conda/deactivate.d/cuda_env.sh" << EOF
#!/bin/bash
# Unset CUDA environment variables

unset CUDA_HOME
unset CUDA_PATH
# Note: We don't remove from PATH and LD_LIBRARY_PATH as other programs might need them
EOF

chmod +x "$ENV_PATH/etc/conda/activate.d/cuda_env.sh"
chmod +x "$ENV_PATH/etc/conda/deactivate.d/cuda_env.sh"

echo "✓ CUDA environment variables will be set automatically on activation"
echo ""

echo "Step 3: Installing CuPy for CUDA 12.x..."
echo "=========================================="

# Activate environment and install CuPy
conda run -n ${ENV_NAME} pip install cupy-cuda12x

echo ""
echo "CuPy installed successfully"
echo ""

echo "Step 4: Verifying CUDA availability..."
echo "=========================================="

# Test CUDA availability with environment variables set
CUDA_TEST=$(conda run -n ${ENV_NAME} bash -c "
export CUDA_HOME='$CUDA_PATH'
export CUDA_PATH='$CUDA_PATH'
export PATH='$CUDA_PATH/bin:\$PATH'
export LD_LIBRARY_PATH='$CUDA_PATH/lib64:\$LD_LIBRARY_PATH'

python -c \"
import cupy as cp
try:
    print('CUDA Available: True')
    print(f'CUDA Version: {cp.cuda.runtime.runtimeGetVersion()}')
    print(f'CuPy Version: {cp.__version__}')
    device = cp.cuda.Device(0)
    print(f'GPU Device: Compute Capability {device.compute_capability}')
    free, total = device.mem_info
    print(f'GPU Memory: {total / 1024**3:.2f} GB total, {free / 1024**3:.2f} GB free')
except Exception as e:
    print(f'CUDA Available: False')
    print(f'Error: {e}')
\"
" 2>&1)

echo "$CUDA_TEST"
echo ""

if echo "$CUDA_TEST" | grep -q "CUDA Available: True"; then
    echo "✓ CUDA is available and working"
else
    echo "⚠ Warning: CUDA is not available"
    echo ""
    echo "This could be due to:"
    echo "  1. NVIDIA driver not loaded (run: nvidia-smi)"
    echo "  2. CUDA libraries not accessible"
    echo "  3. Permission issues with /dev/nvidia*"
    echo ""
    echo "Try running the diagnostic script:"
    echo "  ./diagnose_cuda.sh"
fi

echo ""
echo "Step 5: Creating logs directory..."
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
echo "CUDA Path: $CUDA_PATH"
echo ""
echo "To activate the environment, run:"
echo "  conda activate ${ENV_NAME}"
echo ""
echo "CUDA environment variables will be set automatically when you activate."
echo ""
echo "To run the GPU sleep script:"
echo "  conda activate ${ENV_NAME}"
echo "  python gpu_sleep.py"
echo ""
echo "To remove the environment:"
echo "  conda env remove -n ${ENV_NAME}"
echo ""

exit 0
