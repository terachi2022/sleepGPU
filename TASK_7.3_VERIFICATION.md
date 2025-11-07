# Task 7.3: qsub Execution Verification

## Overview

This document describes the verification process for Task 7.3, which tests Grid Engine (qsub) execution functionality.

## Requirements Being Verified

- **Requirement 2.1**: Shell directive (#$ -S /bin/bash)
- **Requirement 2.2**: Resource request (1 GPU, 100GB memory)
- **Requirement 2.3**: Job name set to "sleepGPU"
- **Requirement 2.4**: Current working directory execution
- **Requirement 2.5**: Error output redirection to logs/$JOB_NAME.$JOB_ID.err
- **Requirement 2.6**: Standard output redirection to logs/$JOB_NAME.$JOB_ID.out
- **Requirement 2.7**: UV environment activation and gpu_sleep.py execution
- **Requirement 5.1**: Grid Engine installation on Ubuntu 24.04
- **Requirement 5.2**: Single-node Grid Engine configuration
- **Requirement 5.3**: qsub command availability verification

## Prerequisites

1. **Root/sudo access**: Grid Engine installation requires administrative privileges
2. **Ubuntu system**: The install_gridengine.sh script is designed for Ubuntu
3. **GPU with CUDA**: For actual GPU memory allocation testing
4. **UV environment**: Must be set up via setup.sh

## Verification Steps

### Step 1: Install Grid Engine

Since Grid Engine installation requires sudo privileges, you need to run:

```bash
sudo ./install_gridengine.sh
```

This script will:
- Update system packages
- Install gridengine-master, gridengine-exec, and gridengine-client
- Configure Grid Engine for single-node operation
- Start and enable Grid Engine services
- Verify qsub command availability

**Expected Output:**
- Grid Engine packages installed successfully
- Services started and enabled
- qsub command available

**Fallback:** If Grid Engine is not available in repositories (common on Ubuntu 24.04+), the script will provide alternative options including direct execution.

### Step 2: Run Automated Verification

Once Grid Engine is installed, run the automated verification script:

```bash
./verify_qsub.sh
```

This script will:
1. Check Grid Engine installation and services
2. Verify submit_job.sh configuration
3. Check UV environment and gpu_sleep.py
4. Submit a test job via qsub
5. Wait for job completion (up to 200 seconds)
6. Verify log file creation and content

**Expected Output:**
- All tests pass (green checkmarks)
- Job submitted successfully
- Log files created in logs/ directory
- Log content shows GPU Sleep Script execution

### Step 3: Manual Verification (Alternative)

If you prefer manual verification or if the automated script encounters issues:

#### 3.1 Check Grid Engine Status

```bash
# Check if qsub is available
command -v qsub

# Check Grid Engine services
systemctl status gridengine-master
systemctl status gridengine-exec

# Check queue status
qstat -f
```

#### 3.2 Submit Test Job

```bash
# Ensure logs directory exists
mkdir -p logs

# Submit the job
qsub submit_job.sh

# Check job status
qstat

# Wait for completion (job will disappear from qstat when done)
```

#### 3.3 Verify Log Files

```bash
# List log files
ls -lh logs/

# View standard output
cat logs/sleepGPU.<job_id>.out

# View error output (should be empty for successful run)
cat logs/sleepGPU.<job_id>.err
```

#### 3.4 Verify Log Content

The standard output log should contain:
- "GPU Sleep Script Started"
- "CUDA Available: True/False"
- "GPU Device: <device_name>" (if CUDA available)
- "Allocating <size>MB of GPU memory..."
- "Sleeping for 180 seconds..."
- "GPU Sleep Script Completed"

## Known Issues and Limitations

### Grid Engine Availability

Grid Engine packages may not be available in default repositories on Ubuntu 24.04 and newer. In this case:

1. **Recommended**: Use direct execution instead
   ```bash
   python gpu_sleep.py
   ```

2. **Alternative**: Install Slurm as a modern replacement
   ```bash
   sudo apt-get install slurm-wlm
   # Modify submit_job.sh to use sbatch instead of qsub
   ```

3. **Advanced**: Build Grid Engine from source (complex, not recommended)

### CUDA Availability

If CUDA is not available on the system:
- The script will detect this and exit with error code 1
- Log will show "CUDA is not available"
- This is expected behavior on systems without NVIDIA GPUs

### Resource Requests

The submit_job.sh requests specific resources:
- `h100=1`: Requests 1 H100 GPU (may need adjustment for your system)
- `s_vmem=100G`: Requests 100GB virtual memory

If your Grid Engine configuration doesn't have these resources defined, the job may remain in pending state. You can modify submit_job.sh to use available resources.

## Verification Checklist

- [ ] Grid Engine installed successfully
- [ ] gridengine-master service running
- [ ] gridengine-exec service running
- [ ] qsub command available
- [ ] submit_job.sh has correct qsub directives
- [ ] UV environment exists
- [ ] gpu_sleep.py exists
- [ ] Job submitted successfully via qsub
- [ ] Job completed within expected time
- [ ] Standard output log file created
- [ ] Error log file created
- [ ] Log contains required messages
- [ ] No errors in error log (for successful run)

## Success Criteria

Task 7.3 is considered complete when:

1. ✅ Grid Engine is installed and configured (or documented why it cannot be installed)
2. ✅ qsub command is available and functional
3. ✅ submit_job.sh can be submitted via qsub
4. ✅ Job executes successfully
5. ✅ Log files are created in the correct location
6. ✅ Log files contain expected content
7. ✅ All requirements (2.1-2.7, 5.1-5.3) are verified

## Troubleshooting

### qsub command not found

```bash
# Source Grid Engine environment
source /var/lib/gridengine/default/common/settings.sh

# Or add to ~/.bashrc
echo 'source /var/lib/gridengine/default/common/settings.sh' >> ~/.bashrc
```

### Job stays in pending state

```bash
# Check queue configuration
qconf -sql

# Check host configuration
qconf -sel

# Check job details
qstat -j <job_id>
```

### Services not starting

```bash
# Check service logs
journalctl -u gridengine-master -n 50
journalctl -u gridengine-exec -n 50

# Restart services
sudo systemctl restart gridengine-master
sudo systemctl restart gridengine-exec
```

## Alternative: Direct Execution Testing

If Grid Engine cannot be installed, you can verify the core functionality using direct execution:

```bash
# Activate UV environment
source sleepGPU/bin/activate

# Run directly
python gpu_sleep.py

# Verify logs directory created
ls -lh logs/

# Check output
# Should see GPU allocation and 180-second sleep
```

This verifies requirements 1.1-1.5, 3.1-3.4, and 4.1-4.3, but not the qsub-specific requirements (2.1-2.7, 5.1-5.3).

## Conclusion

This task verifies that the complete system works end-to-end with Grid Engine job submission. The verification can be performed automatically using verify_qsub.sh or manually following the steps above.

If Grid Engine installation is not feasible, the system still provides value through direct execution, which has been verified in Task 7.2.
