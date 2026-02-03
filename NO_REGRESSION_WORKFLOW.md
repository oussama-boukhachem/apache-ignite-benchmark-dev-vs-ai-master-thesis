# No-Regression Baseline Test - Workflow

## Overview
This document outlines the steps to run the baseline (no-regression) tests after the regression tests complete.

## Current Status
✅ Regression tests running in background (32 benchmarks with injected code)
✅ No-regression scripts prepared and ready

## Scripts Created

### 1. prepare_no_regression.sh
**Purpose**: Comment out all injected `Blackhole.consumeCPU` lines and rebuild all commits

**What it does**:
- Comments out injection code in 10 Java files across 3 commits
- Rebuilds all 3 commits with clean code
- Creates build logs: build_commit{1,2,3}_no_regression.log

**Files modified**:
- **Commit 1** (3 files):
  - JmhParkVsNotifyBenchmark.java (handwritten)
  - JmhParkVsNotifyBenchmarkAI.java (AI)
  - IgniteCacheProxy.java (core - 2 injections)

- **Commit 2** (5 files):
  - JmhFutureAdapterBenchmark.java (handwritten - 3 injections)
  - JmhFutureAdapterBenchmarkAI.java (AI - 3 injections)
  - JmhIncrementBenchmark.java (handwritten - 2 injections)
  - JmhIncrementBenchmarkAI.java (AI - 2 injections)
  - IgniteCacheProxy.java (core - 2 injections)

- **Commit 3** (5 files):
  - JmhFutureAdapterBenchmark.java (handwritten - 3 injections)
  - JmhFutureAdapterBenchmarkAI.java (AI - 3 injections)
  - JmhIncrementBenchmark.java (handwritten - 2 injections)
  - JmhIncrementBenchmarkAI.java (AI - 2 injections)
  - IgniteCacheProxy.java (core - 2 injections)

**Total**: 30 injection lines will be commented out

### 2. run_finals_no_regression.sh
**Purpose**: Run the same 32 benchmarks without injected code to establish baseline

**What it does**:
- Runs 32 benchmarks (16 handwritten + 16 AI)
- Same parameters as regression: 10 forks, 3000 iterations, singleshot mode
- Outputs to: `finals/no_regression/commit{1,2,3}_{hash}/{handwritten_results,ai_results}/`
- Creates 64 files: 32 JSON results + 32 log files

## Step-by-Step Workflow

### Step 1: Monitor Regression Tests
```bash
# Check if regression tests are still running
ps aux | grep run_finals_regression

# Check partial results
find finals/regression -name "*.json" | wc -l

# Check execution log (last 20 lines)
tail -20 finals_regression_execution.log
```

### Step 2: Wait for Regression Tests to Complete
**Expected duration**: 30-60 minutes for 32 benchmarks
**How to know it's done**: When terminal shows script completion or `ps aux | grep` returns no results

### Step 3: Verify Regression Results
```bash
# Count result files (should be 32)
find finals/regression -name "*.json" | wc -l

# Check file sizes (should be >1KB each)
find finals/regression -name "*.json" -exec ls -lh {} \; | head -10

# Verify folder structure
tree -L 3 finals/regression
```

### Step 4: Prepare No-Regression Build
```bash
# Run the preparation script
./prepare_no_regression.sh
```

**This will**:
- Comment out all 30 injection lines
- Rebuild commit 1 (~5-10 minutes)
- Rebuild commit 2 (~5-10 minutes)
- Rebuild commit 3 (~5-10 minutes)

**Total time**: ~15-30 minutes

**Verify completion**:
```bash
# Check build logs for "BUILD SUCCESS"
grep -i "build success" build_commit*_no_regression.log

# Verify commented code (should show commented lines)
grep "// org.openjdk.jmh.infra.Blackhole.consumeCPU" \
  commit1_b038730/source/modules/core/src/main/java/org/apache/ignite/internal/processors/cache/IgniteCacheProxy.java
```

### Step 5: Run No-Regression Tests
```bash
# Run in background with log capture
./run_finals_no_regression.sh 2>&1 | tee finals_no_regression_execution.log &
```

**Expected duration**: 30-60 minutes for 32 benchmarks
**Expected output**: 64 files in `finals/no_regression/` folders

### Step 6: Verify No-Regression Results
```bash
# Count result files (should be 32)
find finals/no_regression -name "*.json" | wc -l

# Compare file counts
echo "Regression results:"
find finals/regression -name "*.json" | wc -l
echo "No-regression results:"
find finals/no_regression -name "*.json" | wc -l

# Verify both should be 32
```

## Quick Performance Check

Once both tests complete, you can quickly compare a benchmark:

```bash
# Example: Check cache get performance difference
echo "=== Regression (with injection) ==="
grep -A5 '"mode"' finals/regression/commit1_b038730/handwritten_results/JmhCacheBenchmark_get.json | head -10

echo "=== No-Regression (baseline) ==="
grep -A5 '"mode"' finals/no_regression/commit1_b038730/handwritten_results/JmhCacheBenchmark_get.json | head -10
```

**Expected**: Regression should be ~500-1000x slower than no-regression

## Troubleshooting

### If prepare_no_regression.sh fails:
```bash
# Check which commit failed
tail -50 build_commit*_no_regression.log

# Manually comment injection in problematic file
nano <file_path>

# Rebuild specific commit
cd commit{X}_*/source
mvn clean install -Dmaven.test.skip=true -Dmaven.javadoc.skip=true
```

### If run_finals_no_regression.sh fails:
```bash
# Check which benchmark failed
tail -50 finals_no_regression_execution.log

# Verify classpath exists
ls -lh commit*/source/modules/benchmarks/cp.txt

# Test single benchmark manually
cd commit1_b038730/source/modules/benchmarks
java -Xms12g -Xmx16g -cp "$(cat cp.txt):target/ignite-benchmarks-1.8.0-SNAPSHOT.jar" \
  org.openjdk.jmh.Main "JmhCacheBenchmark.get" -f 1 -i 10 -wi 0 -bm ss -tu ms
```

## Final Results Structure

After both tests complete, you'll have:

```
finals/
├── regression/          (32 benchmarks WITH injected code)
│   ├── commit1_b038730/
│   │   ├── handwritten_results/ (2 benchmarks × 2 files = 4 files)
│   │   └── ai_results/          (2 benchmarks × 2 files = 4 files)
│   ├── commit2_feba953/
│   │   ├── handwritten_results/ (7 benchmarks × 2 files = 14 files)
│   │   └── ai_results/          (7 benchmarks × 2 files = 14 files)
│   └── commit3_160dab0/
│       ├── handwritten_results/ (7 benchmarks × 2 files = 14 files)
│       └── ai_results/          (7 benchmarks × 2 files = 14 files)
│
└── no_regression/       (32 benchmarks WITHOUT injected code)
    ├── commit1_b038730/
    │   ├── handwritten_results/ (2 benchmarks × 2 files = 4 files)
    │   └── ai_results/          (2 benchmarks × 2 files = 4 files)
    ├── commit2_feba953/
    │   ├── handwritten_results/ (7 benchmarks × 2 files = 14 files)
    │   └── ai_results/          (7 benchmarks × 2 files = 14 files)
    └── commit3_160dab0/
        ├── handwritten_results/ (7 benchmarks × 2 files = 14 files)
        └── ai_results/          (7 benchmarks × 2 files = 14 files)
```

**Total files**: 128 files (64 regression + 64 no-regression)

## Analysis After Both Tests Complete

Compare results to evaluate regression detection capability:

1. **Calculate ratio**: regression_time / baseline_time for each benchmark
2. **Expected ratio**: ~500-1000x (injection causes massive slowdown)
3. **Compare handwritten vs AI**: Which detects regression more consistently?
4. **Thesis question**: Do AI benchmarks detect performance regressions as well as handwritten?

## Timeline Summary

| Phase | Duration | Status |
|-------|----------|--------|
| Regression tests | 30-60 min | ✅ Running |
| Prepare no-regression | 15-30 min | ⏳ Ready to run |
| No-regression tests | 30-60 min | ⏳ Waiting |
| **Total** | **1.5-2.5 hours** | **~75% complete** |

## Next Commands (in order)

```bash
# 1. Check regression test progress
ps aux | grep run_finals_regression

# 2. When complete, prepare no-regression
./prepare_no_regression.sh

# 3. Run no-regression tests
./run_finals_no_regression.sh 2>&1 | tee finals_no_regression_execution.log &

# 4. Monitor no-regression progress
tail -f finals_no_regression_execution.log

# 5. Verify all results
find finals -name "*.json" | wc -l  # Should be 64
```
