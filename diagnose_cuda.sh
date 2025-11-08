#!/bin/bash

# CUDA Diagnostic Script
# This script helps diagnose CUDA initialization errors

echo "=========================================="
echo "CUDA Diagnostic Tool"
echo "=========================================="
echo ""

# Check 1: NVIDIA Driver
echo "Step 1: Checking NVIDIA Driver..."
echo "=========================================="

if command -v nvidia-smi &> /dev/null; then
    echo "✓ nvidia-smi command found"
    echo ""
    nvidia-smi
    NVIDIA_SMI_STATUS=$?
    echo ""
    
    if [ $NVIDIA_SMI_STATUS -eq 0 ]; then
        echo "✓ NVIDIA driver is working"
    else
        echo "✗ NVIDIA driver failed (exit code: $NVIDIA_SMI_STATUS)"
        echo ""
        echo "Possible causes:"
        echo "  - Driver not loaded"
        echo "  - GPU not accessible"
        echo "  - Permission issues"
    fi
else
    echo "✗ nvidia-smi command not found"
    echo ""
    echo "NVIDIA driver may not be installed."
    echo "Install with: sudo apt install nvidia-driver-XXX"
    exit 1
fi

echo ""

# Check 2: CUDA Toolkit
echo "Step 2: Checking CUDA Toolkit..."
echo "=========================================="

if command -v nvcc &> /dev/null; then
    echo "✓ nvcc (CUDA compiler) found"
    nvcc --version
else
    echo "⚠ nvcc not found (CUDA toolkit may not be installed)"
    echo "  This is OK if using runtime-only installation"
fi

echo ""

# Check 3: CUDA Libraries
echo "Step 3: Checking CUDA Libraries..."
echo "=========================================="

# Check for libcuda.so
if ldconfig -p | grep -q libcuda.so; then
    echo "✓ libcuda.so found"
    ldconfig -p | grep libcuda.so | head -3
else
    echo "✗ libcuda.so not found"
    echo "  CUDA driver library is missing"
fi

echo ""

# Check for CUDA runtime libraries
if ldconfig -p | grep -q libcudart.so; then
    echo "✓ libcudart.so found"
    ldconfig -p | grep libcudart.so | head -3
else
    echo "⚠ libcudart.so not found"
    echo "  CUDA runtime library may not be installed"
fi

echo ""

# Check 4: Device Permissions
echo "Step 4: Checking Device Permissions..."
echo "=========================================="

if [ -e /dev/nvidia0 ]; then
    echo "✓ /dev/nvidia0 exists"
    ls -l /dev/nvidia* 2>/dev/null
    echo ""
    
    # Check if current user can access the device
    if [ -r /dev/nvidia0 ] && [ -w /dev/nvidia0 ]; then
        echo "✓ Current user has read/write access to GPU device"
    else
        echo "✗ Current user does NOT have access to GPU device"
        echo ""
        echo "Solutions:"
        echo "  1. Add user to 'video' group: sudo usermod -a -G video $USER"
        echo "  2. Or run with sudo (not recommended for production)"
        echo "  3. Check udev rules for nvidia devices"
    fi
else
    echo "✗ /dev/nvidia0 not found"
    echo "  GPU device nodes are not created"
    echo ""
    echo "Try:"
    echo "  sudo modprobe nvidia"
    echo "  sudo nvidia-modprobe"
fi

echo ""

# Check 5: User Groups
echo "Step 5: Checking User Groups..."
echo "=========================================="

echo "Current user: $(whoami)"
echo "User groups: $(groups)"
echo ""

if groups | grep -q video; then
    echo "✓ User is in 'video' group"
else
    echo "⚠ User is NOT in 'video' group"
    echo "  Add with: sudo usermod -a -G video $(whoami)"
    echo "  Then logout and login again"
fi

echo ""

# Check 6: Python CUDA Test
echo "Step 6: Testing Python CUDA Access..."
echo "=========================================="

# Activate conda environment if available
if command -v conda &> /dev/null; then
    echo "Activating sleepGPU conda environment..."
    eval "$(conda shell.bash hook)"
    conda activate sleepGPU 2>/dev/null || true
fi

echo "Running Python CUDA test..."
echo ""

python3 << 'EOF'
import sys

print("Python version:", sys.version)
print("")

try:
    import cupy as cp
    print("✓ CuPy imported successfully")
    print(f"  CuPy version: {cp.__version__}")
    print("")
    
    try:
        # Try to get CUDA runtime version
        runtime_version = cp.cuda.runtime.runtimeGetVersion()
        print(f"✓ CUDA Runtime version: {runtime_version}")
        print("")
    except Exception as e:
        print(f"✗ Failed to get CUDA runtime version: {e}")
        print("")
    
    try:
        # Try to access device
        device = cp.cuda.Device(0)
        print(f"✓ GPU Device 0 accessible")
        print(f"  Compute Capability: {device.compute_capability}")
        
        # Try to get memory info
        free, total = device.mem_info
        print(f"  Total Memory: {total / 1024**3:.2f} GB")
        print(f"  Free Memory: {free / 1024**3:.2f} GB")
        print("")
        
        # Try to allocate small array
        test_array = cp.zeros(100)
        print("✓ Successfully allocated test array on GPU")
        print("")
        
    except cp.cuda.runtime.CUDARuntimeError as e:
        print(f"✗ CUDA Runtime Error: {e}")
        print("")
        print("This is the same error you're experiencing.")
        print("")
        
        if "initialization error" in str(e).lower():
            print("Diagnosis: CUDA Initialization Error")
            print("")
            print("Common causes:")
            print("  1. GPU is being used by another process")
            print("  2. Driver/GPU mismatch")
            print("  3. Insufficient permissions")
            print("  4. GPU is in a bad state")
            print("")
            print("Solutions to try:")
            print("  1. Check nvidia-smi for other processes using GPU")
            print("  2. Restart the system")
            print("  3. Reload NVIDIA driver: sudo rmmod nvidia_uvm nvidia && sudo modprobe nvidia")
            print("  4. Check dmesg for kernel errors: dmesg | grep -i nvidia")
        
        sys.exit(1)
        
except ImportError as e:
    print(f"✗ Failed to import CuPy: {e}")
    print("")
    print("CuPy is not installed or not compatible.")
    print("Install with: pip install cupy-cuda12x")
    sys.exit(1)
except Exception as e:
    print(f"✗ Unexpected error: {e}")
    import traceback
    traceback.print_exc()
    sys.exit(1)

print("✓ All CUDA tests passed!")
EOF

PYTHON_TEST_STATUS=$?

echo ""

# Check 7: Kernel Messages
echo "Step 7: Checking Kernel Messages..."
echo "=========================================="

echo "Recent NVIDIA-related kernel messages:"
dmesg | grep -i nvidia | tail -20 2>/dev/null || echo "Cannot access dmesg (may need sudo)"

echo ""

# Summary
echo "=========================================="
echo "Diagnostic Summary"
echo "=========================================="
echo ""

if [ $NVIDIA_SMI_STATUS -eq 0 ] && [ $PYTHON_TEST_STATUS -eq 0 ]; then
    echo "✓ System appears to be working correctly"
    echo ""
    echo "If you're still experiencing issues, try:"
    echo "  1. Restart the system"
    echo "  2. Check for GPU-using processes: nvidia-smi"
    echo "  3. Review kernel logs: dmesg | grep -i nvidia"
elif [ $NVIDIA_SMI_STATUS -ne 0 ]; then
    echo "✗ NVIDIA driver issue detected"
    echo ""
    echo "Priority actions:"
    echo "  1. Check if driver is loaded: lsmod | grep nvidia"
    echo "  2. Try loading driver: sudo modprobe nvidia"
    echo "  3. Check driver installation: dpkg -l | grep nvidia-driver"
    echo "  4. Reinstall driver if necessary"
else
    echo "⚠ CUDA initialization issue detected"
    echo ""
    echo "Priority actions:"
    echo "  1. Check GPU usage: nvidia-smi"
    echo "  2. Check permissions: ls -l /dev/nvidia*"
    echo "  3. Add user to video group: sudo usermod -a -G video $(whoami)"
    echo "  4. Restart system if needed"
    echo "  5. Check kernel logs: sudo dmesg | grep -i nvidia | tail -50"
fi

echo ""
echo "For more help, see: CUDA_TROUBLESHOOTING.md"
echo ""

exit $PYTHON_TEST_STATUS
