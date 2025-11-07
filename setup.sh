#!/bin/bash

# UV環境セットアップスクリプト
# sleepGPU仮想環境を作成し、必要な依存関係をインストールする

set -e  # エラーが発生したら即座に終了

echo "=== UV Environment Setup for sleepGPU ==="
echo ""

# uvコマンドの存在確認
echo "Checking for uv command..."
if ! command -v uv &> /dev/null; then
    echo "ERROR: 'uv' command not found."
    echo ""
    echo "Please install uv first:"
    echo "  curl -LsSf https://astral.sh/uv/install.sh | sh"
    echo "  or visit: https://docs.astral.sh/uv/getting-started/installation/"
    echo ""
    exit 1
fi

echo "✓ uv command found"
echo ""

# sleepGPU仮想環境の存在確認
ENV_NAME="sleepGPU"
echo "Checking for existing UV environment '${ENV_NAME}'..."

# UV環境のリストを取得して確認
if uv venv list 2>/dev/null | grep -q "${ENV_NAME}"; then
    echo "✓ UV environment '${ENV_NAME}' already exists"
    echo "  Skipping environment creation"
    echo ""
else
    echo "Creating UV environment '${ENV_NAME}'..."
    if uv venv "${ENV_NAME}"; then
        echo "✓ UV environment '${ENV_NAME}' created successfully"
        echo ""
    else
        echo "ERROR: Failed to create UV environment '${ENV_NAME}'"
        exit 1
    fi
fi

# cupy-cuda12xパッケージのインストール
echo "Installing cupy-cuda12x package..."
if uv pip install --python "${ENV_NAME}" cupy-cuda12x; then
    echo "✓ cupy-cuda12x installed successfully"
    echo ""
else
    echo "ERROR: Failed to install cupy-cuda12x"
    echo ""
    echo "Possible causes:"
    echo "  - Network connection issues"
    echo "  - CUDA toolkit not installed or incompatible version"
    echo "  - Insufficient disk space"
    echo ""
    echo "Troubleshooting:"
    echo "  1. Check your internet connection"
    echo "  2. Verify CUDA 12.x is installed: nvcc --version"
    echo "  3. Try installing manually: uv pip install --python ${ENV_NAME} cupy-cuda12x"
    echo ""
    exit 1
fi

# CUDA利用可能性の検証
echo "Verifying CUDA availability..."
CUDA_CHECK_RESULT=$(uv run --python "${ENV_NAME}" python -c "
import sys
try:
    import cupy as cp
    if cp.cuda.is_available():
        device = cp.cuda.Device()
        print(f'CUDA is available')
        print(f'GPU Device: {device.compute_capability}')
        print(f'Device Name: {cp.cuda.runtime.getDeviceProperties(device.id)[\"name\"].decode()}')
        sys.exit(0)
    else:
        print('CUDA is not available')
        sys.exit(1)
except Exception as e:
    print(f'Error checking CUDA: {e}')
    sys.exit(1)
" 2>&1)

CUDA_EXIT_CODE=$?

echo ""
echo "--- CUDA Verification Result ---"
echo "${CUDA_CHECK_RESULT}"
echo "--------------------------------"
echo ""

if [ ${CUDA_EXIT_CODE} -eq 0 ]; then
    echo "✓ CUDA verification successful"
else
    echo "⚠ CUDA verification failed"
    echo ""
    echo "Warning: CUDA is not available in the UV environment."
    echo "The script will still work but will fail when trying to allocate GPU memory."
    echo ""
    echo "Possible causes:"
    echo "  - NVIDIA GPU driver not installed"
    echo "  - CUDA toolkit not installed or incompatible version"
    echo "  - GPU not available on this system"
    echo ""
    echo "To fix:"
    echo "  1. Install NVIDIA GPU drivers"
    echo "  2. Install CUDA toolkit 12.x"
    echo "  3. Verify with: nvidia-smi"
    echo ""
fi

echo "=== Setup Complete ==="
echo ""
echo "Next steps:"
echo "  1. Activate the environment: source ${ENV_NAME}/bin/activate"
echo "  2. Run the GPU sleep script: python gpu_sleep.py"
echo "  3. Or submit via qsub: qsub submit_job.sh"
echo ""
