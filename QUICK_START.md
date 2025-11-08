# Quick Start Guide - GPU Sleep Script

## Setup Environment

### Option A: UV Environment (Recommended)

```bash
# 1. Setup UV environment
./setup.sh

# 2. Activate environment
source .venv/bin/activate

# 3. Run script
python gpu_sleep.py
```

### Option B: Conda Environment

```bash
# 1. Setup Conda environment
./setup_conda.sh
# OR with CUDA 12.4 auto-configuration:
./setup_conda_with_cuda.sh
# OR: conda env create -f environment.yml

# 2. Activate environment
conda activate sleepGPU

# 3. If CUDA initialization error occurs, set environment variables:
source setup_cuda_env.sh

# 4. Run script
python gpu_sleep.py
```

## For Users With Grid Engine

### UV Environment

```bash
# 1. Install Grid Engine (requires sudo)
sudo ./install_gridengine.sh

# 2. Verify installation
./verify_qsub.sh

# 3. Submit job
qsub submit_job.sh

# 4. Check status
qstat

# 5. View logs
cat logs/sleepGPU.*.out
```

### Conda Environment

```bash
# 1. Install Grid Engine (requires sudo)
sudo ./install_gridengine.sh

# 2. Verify installation
./verify_qsub.sh

# 3. Submit job (use Conda version)
qsub submit_job_conda.sh

# 4. Check status
qstat

# 5. View logs
cat logs/sleepGPU.*.out
```

## For Users Without Grid Engine

### UV Environment

```bash
# 1. Setup environment (if not done)
./setup.sh

# 2. Activate and run
source .venv/bin/activate
python gpu_sleep.py

# 3. View logs
cat logs/gpu_sleep.log
```

### Conda Environment

```bash
# 1. Setup environment (if not done)
./setup_conda.sh

# 2. Activate and run
conda activate sleepGPU
python gpu_sleep.py

# 3. View logs
cat logs/gpu_sleep.log
```

## Verification Only (No Installation)

```bash
# Verify configuration without installing Grid Engine
grep "^#\$" submit_job.sh

# Check all files are present
ls -lh gpu_sleep.py submit_job.sh setup.sh install_gridengine.sh verify_qsub.sh
```

## Documentation

- **README.md** - Complete user guide
- **TASK_7.3_VERIFICATION.md** - Detailed verification procedures
- **TASK_7.3_SUMMARY.md** - Task completion status and results

## Troubleshooting

See README.md "トラブルシューティング" section for common issues and solutions.
