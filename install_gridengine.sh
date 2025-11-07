#!/bin/bash

# Grid Engine Installation Script for Ubuntu
# This script attempts to install Grid Engine on Ubuntu systems
# If installation fails, it provides fallback instructions

set -e

echo "=========================================="
echo "Grid Engine Installation Script"
echo "=========================================="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Error: This script must be run as root (use sudo)"
    exit 1
fi

# Detect Ubuntu version
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS_NAME=$NAME
    OS_VERSION=$VERSION_ID
    echo "Detected OS: $OS_NAME $OS_VERSION"
else
    echo "Warning: Cannot detect OS version"
    OS_VERSION="unknown"
fi

echo ""
echo "Step 1: Updating system packages..."
echo "=========================================="

if ! apt-get update; then
    echo "Error: Failed to update package lists"
    exit 1
fi

echo ""
echo "Step 2: Installing Grid Engine packages..."
echo "=========================================="

# Try to install Grid Engine packages
INSTALL_SUCCESS=false

if apt-cache show gridengine-master &> /dev/null; then
    echo "Grid Engine packages found in repositories"
    
    if apt-get install -y gridengine-master gridengine-exec gridengine-client; then
        INSTALL_SUCCESS=true
        echo "Grid Engine packages installed successfully"
    else
        echo "Error: Failed to install Grid Engine packages"
    fi
else
    echo "Warning: Grid Engine packages not found in default repositories"
fi

# If installation failed, provide fallback instructions
if [ "$INSTALL_SUCCESS" = false ]; then
    echo ""
    echo "=========================================="
    echo "Grid Engine Installation Failed"
    echo "=========================================="
    echo ""
    echo "Grid Engine is not available in the default repositories for your system."
    echo "This is common on Ubuntu 24.04 and newer versions."
    echo ""
    echo "FALLBACK OPTIONS:"
    echo ""
    echo "Option 1: Use Direct Execution (Recommended)"
    echo "  - Run gpu_sleep.py directly without qsub"
    echo "  - Command: python gpu_sleep.py"
    echo "  - This is the simplest approach and works on all systems"
    echo ""
    echo "Option 2: Install Slurm (Modern Alternative)"
    echo "  - Slurm is a modern job scheduler with better support"
    echo "  - Install: sudo apt-get install slurm-wlm"
    echo "  - Modify submit_job.sh to use sbatch instead of qsub"
    echo ""
    echo "Option 3: Build Grid Engine from Source"
    echo "  - Download from: https://github.com/gridengine/gridengine"
    echo "  - Follow build instructions in the repository"
    echo "  - Warning: This is complex and time-consuming"
    echo ""
    echo "Option 4: Use Docker Container"
    echo "  - Run Grid Engine in a Docker container"
    echo "  - Example: docker pull gridengine/gridengine"
    echo ""
    echo "Option 5: Use systemd Timer"
    echo "  - Create a systemd service and timer for scheduled execution"
    echo "  - Suitable for periodic GPU resource reservation"
    echo ""
    echo "For most users, Option 1 (Direct Execution) is recommended."
    echo ""
    
    exit 1
fi

echo ""
echo "Step 3: Configuring Grid Engine for single-node operation..."
echo "=========================================="

# Get hostname
HOSTNAME=$(hostname)
echo "Hostname: $HOSTNAME"

# Configure Grid Engine for single-node setup
# This sets up the current machine as both master and execution host

echo ""
echo "Configuring Grid Engine cell..."

# Set SGE_ROOT if not already set
export SGE_ROOT=/var/lib/gridengine
export SGE_CELL=default

# Check if SGE_ROOT exists
if [ ! -d "$SGE_ROOT" ]; then
    echo "Error: SGE_ROOT directory not found at $SGE_ROOT"
    echo "Grid Engine may not be properly installed"
    exit 1
fi

# Configure the master host
echo "$HOSTNAME" > /var/lib/gridengine/default/common/act_qmaster

# Add this host as an execution host
if [ -f /var/lib/gridengine/default/common/host_aliases ]; then
    if ! grep -q "$HOSTNAME" /var/lib/gridengine/default/common/host_aliases; then
        echo "$HOSTNAME" >> /var/lib/gridengine/default/common/host_aliases
    fi
fi

echo "Grid Engine configured for single-node operation"

echo ""
echo "Step 4: Starting and enabling Grid Engine services..."
echo "=========================================="

# Start and enable Grid Engine master service
if systemctl is-active --quiet gridengine-master; then
    echo "Grid Engine master service is already running"
else
    echo "Starting Grid Engine master service..."
    if systemctl start gridengine-master; then
        echo "Grid Engine master service started successfully"
    else
        echo "Warning: Failed to start Grid Engine master service"
        echo "You may need to configure it manually"
    fi
fi

# Enable Grid Engine master service to start on boot
if systemctl is-enabled --quiet gridengine-master; then
    echo "Grid Engine master service is already enabled"
else
    echo "Enabling Grid Engine master service..."
    if systemctl enable gridengine-master; then
        echo "Grid Engine master service enabled"
    else
        echo "Warning: Failed to enable Grid Engine master service"
    fi
fi

# Start and enable Grid Engine exec service
if systemctl is-active --quiet gridengine-exec; then
    echo "Grid Engine exec service is already running"
else
    echo "Starting Grid Engine exec service..."
    if systemctl start gridengine-exec; then
        echo "Grid Engine exec service started successfully"
    else
        echo "Warning: Failed to start Grid Engine exec service"
        echo "You may need to configure it manually"
    fi
fi

# Enable Grid Engine exec service to start on boot
if systemctl is-enabled --quiet gridengine-exec; then
    echo "Grid Engine exec service is already enabled"
else
    echo "Enabling Grid Engine exec service..."
    if systemctl enable gridengine-exec; then
        echo "Grid Engine exec service enabled"
    else
        echo "Warning: Failed to enable Grid Engine exec service"
    fi
fi

# Wait a moment for services to fully start
sleep 2

# Check service status
echo ""
echo "Checking service status..."
echo "Grid Engine Master:"
systemctl status gridengine-master --no-pager | head -n 3 || true
echo ""
echo "Grid Engine Exec:"
systemctl status gridengine-exec --no-pager | head -n 3 || true

echo ""
echo "Step 5: Verifying qsub command availability..."
echo "=========================================="

# Check if qsub command is available
if command -v qsub &> /dev/null; then
    echo "✓ qsub command is available"
    
    # Get qsub version/path information
    QSUB_PATH=$(which qsub)
    echo "  Location: $QSUB_PATH"
    
    # Try to get version information
    if qsub -help &> /dev/null; then
        echo "  qsub command is functional"
    else
        echo "  Warning: qsub command found but may not be fully functional"
    fi
    
    # Check if SGE environment is properly set
    if [ -n "$SGE_ROOT" ]; then
        echo "  SGE_ROOT: $SGE_ROOT"
    else
        echo "  Warning: SGE_ROOT environment variable not set"
        echo "  You may need to source Grid Engine environment:"
        echo "  source /var/lib/gridengine/default/common/settings.sh"
    fi
    
    echo ""
    echo "qsub verification: SUCCESS"
else
    echo "✗ qsub command is NOT available"
    echo ""
    echo "Troubleshooting steps:"
    echo "1. Check if Grid Engine client package is installed:"
    echo "   dpkg -l | grep gridengine-client"
    echo ""
    echo "2. Source the Grid Engine environment:"
    echo "   source /var/lib/gridengine/default/common/settings.sh"
    echo ""
    echo "3. Check your PATH includes Grid Engine binaries:"
    echo "   echo \$PATH | grep gridengine"
    echo ""
    echo "4. Reinstall Grid Engine client:"
    echo "   sudo apt-get install --reinstall gridengine-client"
    echo ""
    echo "qsub verification: FAILED"
    exit 1
fi

echo ""
echo "=========================================="
echo "Grid Engine Installation Completed"
echo "=========================================="
echo ""
echo "Grid Engine has been configured for single-node operation."
echo "Services have been started and enabled."
echo "qsub command is available and ready to use."
echo ""
echo "Next steps:"
echo "1. Test job submission with: qsub submit_job.sh"
echo "2. Monitor job status with: qstat"
echo "3. View job output in: logs/sleepGPU.<job_id>.out"
echo ""

exit 0
