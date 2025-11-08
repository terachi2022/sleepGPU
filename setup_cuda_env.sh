#!/bin/bash

# CUDA Environment Setup Script
# This script sets up environment variables for CUDA 12.4

# CUDA installation path
CUDA_PATH="/usr/local/cuda-12.4"

# Check if CUDA path exists
if [ ! -d "$CUDA_PATH" ]; then
    echo "Error: CUDA not found at $CUDA_PATH"
    echo "Please update CUDA_PATH in this script to match your installation"
    exit 1
fi

echo "Setting up CUDA environment variables..."
echo "CUDA Path: $CUDA_PATH"

# Export CUDA environment variables
export CUDA_HOME="$CUDA_PATH"
export CUDA_PATH="$CUDA_PATH"
export PATH="$CUDA_PATH/bin:$PATH"
export LD_LIBRARY_PATH="$CUDA_PATH/lib64:$LD_LIBRARY_PATH"

# Also add to current shell if sourced
if [ "${BASH_SOURCE[0]}" != "${0}" ]; then
    echo ""
    echo "✓ Environment variables set for current shell"
    echo ""
    echo "CUDA_HOME=$CUDA_HOME"
    echo "PATH includes: $CUDA_PATH/bin"
    echo "LD_LIBRARY_PATH includes: $CUDA_PATH/lib64"
    echo ""
    echo "To make these permanent, add to ~/.bashrc:"
    echo "  source $(realpath ${BASH_SOURCE[0]})"
else
    echo ""
    echo "Note: This script should be sourced, not executed"
    echo "Usage: source $0"
    echo ""
    echo "Or add to ~/.bashrc:"
    echo "  source $(realpath $0)"
fi
