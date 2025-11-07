# Quick Start Guide - GPU Sleep Script

## For Users With Grid Engine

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

## For Users Without Grid Engine

```bash
# 1. Setup environment (if not done)
./setup.sh

# 2. Run directly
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
