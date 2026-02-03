# Benchmark Testing Server Setup

## Server Specifications
- CPU: Intel Xeon E5-1650V3 (6 cores / 12 threads)
- RAM: 256 GB
- OS: Ubuntu 24.04
- Provider: Hetzner

## Quick Start Guide

### 1. Initial Setup (First Time Only)

After logging into the server via RDP:

```bash
# Make setup script executable
chmod +x server_setup.sh

# Run setup (installs Java 8, Maven, Git, etc.)
./server_setup.sh
```

This will install:
- OpenJDK 8 (required for Apache Ignite)
- Maven 3.6.x
- Git and development tools

### 2. Clone Repository

```bash
# Clone your repository
git clone <your-repo-url> thesis
cd thesis
```

### 3. Make Scripts Executable

```bash
chmod +x *.sh
```

### 4. Run Regression Tests

```bash
# Run all regression tests (WITH injected code)
./run_all_regression_tests.sh
```

This will:
- Optimize the system for benchmarking
- Run 32 benchmarks (16 handwritten + 16 AI) with injected code
- Save results to `finals/regression/`
- Take approximately 30-60 minutes

### 5. Run No-Regression Tests

```bash
# Run all baseline tests (WITHOUT injected code)
./run_all_no_regression_tests.sh
```

This will:
- Comment out injected code
- Rebuild all commits
- Run 32 benchmarks without injected code
- Save results to `finals/no_regression/`
- Take approximately 30-60 minutes

### 6. Restore System

```bash
# Restore system to normal state
sudo ./restore_system.sh
```

## Project Structure

```
.
├── commit1_b038730/          # First commit with builds
├── commit2_feba953/          # Second commit with builds
├── commit3_160dab0/          # Third commit with builds
├── finals/                   # All test results
│   ├── regression/          # Results WITH injected code
│   └── no_regression/       # Results WITHOUT injected code
├── server_setup.sh          # Server environment setup
├── run_all_regression_tests.sh      # Run all regression tests
├── run_all_no_regression_tests.sh   # Run all baseline tests
├── optimize_system.sh       # System optimization for benchmarking
└── restore_system.sh        # Restore system to normal
```

## Test Results

After both test runs complete, you'll have:
- **64 JSON result files** (32 regression + 32 no-regression)
- **64 log files** with detailed execution logs
- Results organized by:
  - Commit (commit1, commit2, commit3)
  - Type (handwritten vs AI)
  - Mode (regression vs no-regression)

## Expected Timeline

| Phase | Duration | Description |
|-------|----------|-------------|
| Setup | 5-10 min | Install Java, Maven, Git |
| Regression tests | 30-60 min | Test with injected code |
| No-regression prep | 15-30 min | Rebuild without injection |
| No-regression tests | 30-60 min | Test clean baseline |
| **Total** | **~2-3 hours** | Complete test suite |

## Troubleshooting

### Build Failures
```bash
# Check build logs
tail -100 build_commit*.log
```

### Benchmark Errors
```bash
# Check execution logs
tail -100 finals_*_execution_*.log
```

### Verify Results
```bash
# Count result files
find finals -name "*.json" | wc -l
# Should be 64 (32 regression + 32 no-regression)

# Check file sizes
find finals -name "*.json" -exec du -h {} \; | grep -v "^0"
# All files should be ~800KB-1MB
```

### System Not Optimized
```bash
# Re-run optimization
sudo ./optimize_system.sh

# Verify
cat /sys/devices/system/cpu/intel_pstate/no_turbo
# Should be: 1
```

## Downloading Results

To download results to your local machine:

```bash
# On your local machine:
scp -r user@server:~/thesis/finals ./finals_from_server
```

Or create a zip:

```bash
# On the server:
zip -r finals_results_$(date +%Y%m%d).zip finals/

# Download:
scp user@server:~/thesis/finals_results_*.zip ./
```

## Notes

- **System optimization is required** for consistent results
- Tests run with: 10 forks, 3000 iterations, singleshot mode
- JVM settings: -Xms12g -Xmx16g (plenty of RAM available)
- Park/notify benchmarks are excluded (they freeze with injection)
- Each test uses system optimization (turbo boost disabled, etc.)

## Contact

If you encounter issues, check:
1. Build logs
2. Execution logs
3. System state (turbo boost, memory, disk space)
