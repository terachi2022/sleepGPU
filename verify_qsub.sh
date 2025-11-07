#!/bin/bash

# Verification script for qsub execution (Task 7.3)
# This script verifies that Grid Engine is properly installed and configured
# and that submit_job.sh works correctly with qsub

set -e

echo "=========================================="
echo "Task 7.3: qsub Execution Verification"
echo "=========================================="
echo ""

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Test counter
TESTS_PASSED=0
TESTS_FAILED=0

# Function to print test result
print_result() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓ PASS${NC}: $2"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ FAIL${NC}: $2"
        ((TESTS_FAILED++))
    fi
}

# Step 1: Check if Grid Engine is installed
echo "Step 1: Checking Grid Engine installation..."
echo "=========================================="

if command -v qsub &> /dev/null; then
    print_result 0 "qsub command is available"
    QSUB_PATH=$(which qsub)
    echo "  Location: $QSUB_PATH"
else
    print_result 1 "qsub command is not available"
    echo ""
    echo "Grid Engine is not installed. To install, run:"
    echo "  sudo ./install_gridengine.sh"
    echo ""
    echo "Or use direct execution instead:"
    echo "  python gpu_sleep.py"
    exit 1
fi

# Check Grid Engine services
echo ""
echo "Checking Grid Engine services..."

if systemctl is-active --quiet gridengine-master 2>/dev/null; then
    print_result 0 "Grid Engine master service is running"
else
    print_result 1 "Grid Engine master service is not running"
fi

if systemctl is-active --quiet gridengine-exec 2>/dev/null; then
    print_result 0 "Grid Engine exec service is running"
else
    print_result 1 "Grid Engine exec service is not running"
fi

# Step 2: Verify submit_job.sh exists and is executable
echo ""
echo "Step 2: Checking submit_job.sh..."
echo "=========================================="

if [ -f "submit_job.sh" ]; then
    print_result 0 "submit_job.sh exists"
else
    print_result 1 "submit_job.sh not found"
    exit 1
fi

if [ -x "submit_job.sh" ]; then
    print_result 0 "submit_job.sh is executable"
else
    echo "Making submit_job.sh executable..."
    chmod +x submit_job.sh
    print_result 0 "submit_job.sh made executable"
fi

# Verify submit_job.sh has correct qsub directives
echo ""
echo "Verifying qsub directives in submit_job.sh..."

# Check for required directives (Requirements 2.1-2.6)
if grep -q "^#\$ -S /bin/bash" submit_job.sh; then
    print_result 0 "Requirement 2.1: Shell directive present"
else
    print_result 1 "Requirement 2.1: Shell directive missing"
fi

if grep -q "^#\$ -l.*h100=1" submit_job.sh && grep -q "^#\$ -l.*s_vmem=100G" submit_job.sh; then
    print_result 0 "Requirement 2.2: Resource request present (1 GPU, 100GB memory)"
else
    print_result 1 "Requirement 2.2: Resource request missing or incorrect"
fi

if grep -q "^#\$ -N sleepGPU" submit_job.sh; then
    print_result 0 "Requirement 2.3: Job name set to 'sleepGPU'"
else
    print_result 1 "Requirement 2.3: Job name not set correctly"
fi

if grep -q "^#\$ -cwd" submit_job.sh; then
    print_result 0 "Requirement 2.4: Current working directory directive present"
else
    print_result 1 "Requirement 2.4: Current working directory directive missing"
fi

if grep -q "^#\$ -e logs/\$JOB_NAME\.\$JOB_ID\.err" submit_job.sh; then
    print_result 0 "Requirement 2.5: Error output redirection configured"
else
    print_result 1 "Requirement 2.5: Error output redirection missing or incorrect"
fi

if grep -q "^#\$ -o logs/\$JOB_NAME\.\$JOB_ID\.out" submit_job.sh; then
    print_result 0 "Requirement 2.6: Standard output redirection configured"
else
    print_result 1 "Requirement 2.6: Standard output redirection missing or incorrect"
fi

# Step 3: Check UV environment
echo ""
echo "Step 3: Checking UV environment..."
echo "=========================================="

if [ -d "sleepGPU" ]; then
    print_result 0 "UV environment 'sleepGPU' exists"
else
    print_result 1 "UV environment 'sleepGPU' not found"
    echo "Run setup.sh to create the environment"
    exit 1
fi

# Step 4: Check gpu_sleep.py
echo ""
echo "Step 4: Checking gpu_sleep.py..."
echo "=========================================="

if [ -f "gpu_sleep.py" ]; then
    print_result 0 "gpu_sleep.py exists"
else
    print_result 1 "gpu_sleep.py not found"
    exit 1
fi

# Step 5: Submit test job
echo ""
echo "Step 5: Submitting test job with qsub..."
echo "=========================================="

# Ensure logs directory exists
mkdir -p logs

# Submit the job
echo "Submitting job: qsub submit_job.sh"
JOB_OUTPUT=$(qsub submit_job.sh 2>&1)
JOB_SUBMIT_STATUS=$?

if [ $JOB_SUBMIT_STATUS -eq 0 ]; then
    print_result 0 "Job submitted successfully"
    echo "  Output: $JOB_OUTPUT"
    
    # Extract job ID from output (format: "Your job <job_id> ...")
    JOB_ID=$(echo "$JOB_OUTPUT" | grep -oP 'Your job \K[0-9]+' || echo "")
    
    if [ -n "$JOB_ID" ]; then
        echo "  Job ID: $JOB_ID"
        
        # Wait for job to complete (with timeout)
        echo ""
        echo "Waiting for job to complete (timeout: 200 seconds)..."
        WAIT_TIME=0
        MAX_WAIT=200
        
        while [ $WAIT_TIME -lt $MAX_WAIT ]; do
            # Check job status
            JOB_STATUS=$(qstat -j $JOB_ID 2>&1 || echo "not found")
            
            if echo "$JOB_STATUS" | grep -q "do not exist"; then
                echo "Job completed (no longer in queue)"
                break
            fi
            
            echo -n "."
            sleep 5
            WAIT_TIME=$((WAIT_TIME + 5))
        done
        echo ""
        
        if [ $WAIT_TIME -ge $MAX_WAIT ]; then
            print_result 1 "Job did not complete within timeout"
        else
            print_result 0 "Job completed"
        fi
        
        # Step 6: Verify log files
        echo ""
        echo "Step 6: Verifying log files..."
        echo "=========================================="
        
        LOG_OUT="logs/sleepGPU.${JOB_ID}.out"
        LOG_ERR="logs/sleepGPU.${JOB_ID}.err"
        
        if [ -f "$LOG_OUT" ]; then
            print_result 0 "Standard output log file created: $LOG_OUT"
            
            # Check log content
            echo ""
            echo "Log file content:"
            echo "----------------------------------------"
            cat "$LOG_OUT"
            echo "----------------------------------------"
            
            # Verify required log entries
            if grep -q "GPU Sleep Script Started" "$LOG_OUT"; then
                print_result 0 "Log contains start message"
            else
                print_result 1 "Log missing start message"
            fi
            
            if grep -q "GPU Sleep Script Completed" "$LOG_OUT"; then
                print_result 0 "Log contains completion message"
            else
                print_result 1 "Log missing completion message"
            fi
            
            if grep -q "CUDA Available" "$LOG_OUT"; then
                print_result 0 "Log contains CUDA availability check"
            else
                print_result 1 "Log missing CUDA availability check"
            fi
            
        else
            print_result 1 "Standard output log file not found: $LOG_OUT"
        fi
        
        if [ -f "$LOG_ERR" ]; then
            print_result 0 "Error log file created: $LOG_ERR"
            
            # Check if error log is empty (expected for successful run)
            if [ ! -s "$LOG_ERR" ]; then
                print_result 0 "Error log is empty (no errors)"
            else
                echo ""
                echo "Error log content:"
                echo "----------------------------------------"
                cat "$LOG_ERR"
                echo "----------------------------------------"
            fi
        else
            print_result 1 "Error log file not found: $LOG_ERR"
        fi
        
    else
        print_result 1 "Could not extract job ID from qsub output"
    fi
else
    print_result 1 "Job submission failed"
    echo "  Error: $JOB_OUTPUT"
fi

# Summary
echo ""
echo "=========================================="
echo "Verification Summary"
echo "=========================================="
echo -e "Tests passed: ${GREEN}${TESTS_PASSED}${NC}"
echo -e "Tests failed: ${RED}${TESTS_FAILED}${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}All tests passed! Task 7.3 verification complete.${NC}"
    exit 0
else
    echo -e "${YELLOW}Some tests failed. Please review the output above.${NC}"
    exit 1
fi
