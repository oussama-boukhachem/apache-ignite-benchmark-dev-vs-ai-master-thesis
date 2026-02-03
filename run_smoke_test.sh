#!/bin/bash

# Script to run smoke tests with 200 iterations for all working benchmarks
# Generates JSON results in smoke_test_results folder

set -e  # Exit on error

BASE_DIR="/home/amesso/Desktop/thesis/2026repos/1pair"
RESULTS_DIR="$BASE_DIR/smoke_test_results"

# JVM heap settings
JVM_OPTS="-Xms6g -Xmx12g"

# JMH parameters
FORKS=1
ITERATIONS=20
RUNTIME="100ms"
WARMUP=0
BENCHMARK_MODE="sample"
TIME_UNIT="ms"

echo "=========================================="
echo "Starting Smoke Test (200 iterations)"
echo "=========================================="
echo ""

# Create results directory structure
mkdir -p "$RESULTS_DIR/commit1_b038730"
mkdir -p "$RESULTS_DIR/commit2_feba953"
mkdir -p "$RESULTS_DIR/commit3_160dab0"

# ==========================================
# COMMIT 1: b038730 (4 benchmarks)
# ==========================================
echo ""
echo "=========================================="
echo "COMMIT 1: b038730 (4 benchmarks)"
echo "=========================================="
echo ""

COMMIT1_DIR="$BASE_DIR/commit1_b038730/source/modules/benchmarks"
cd "$COMMIT1_DIR"

BENCHMARKS_C1=(
    "JmhCacheBenchmark.get"
    "JmhCacheBenchmark.put"
    "JmhParkVsNotifyBenchmark.condition"
    "JmhParkVsNotifyBenchmark.park"
)

for benchmark in "${BENCHMARKS_C1[@]}"; do
    echo "Running: $benchmark"
    benchmark_name=$(echo "$benchmark" | tr '.' '_')
    
    java $JVM_OPTS \
        -cp "$(cat cp.txt):target/ignite-benchmarks-1.8.0-SNAPSHOT.jar" \
        org.openjdk.jmh.Main "$benchmark" \
        -f $FORKS \
        -i $ITERATIONS \
        -r $RUNTIME \
        -wi $WARMUP \
        -bm $BENCHMARK_MODE \
        -tu $TIME_UNIT \
        -rf json \
        -rff "$RESULTS_DIR/commit1_b038730/${benchmark_name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit1_b038730/${benchmark_name}.log"
    
    echo "✓ Completed: $benchmark"
    echo ""
done

# ==========================================
# COMMIT 2: feba953 (9 benchmarks)
# ==========================================
echo ""
echo "=========================================="
echo "COMMIT 2: feba953 (7 benchmarks)"
echo "=========================================="
echo ""

COMMIT2_DIR="$BASE_DIR/commit2_feba953/source/modules/benchmarks"
cd "$COMMIT2_DIR"

BENCHMARKS_C2=(
    "JmhCacheBenchmark.get"
    "JmhCacheBenchmark.put"
    "JmhFutureAdapterBenchmark.completeFutureGet"
    "JmhFutureAdapterBenchmark.testSimpleGet"
    "JmhFutureAdapterBenchmark.testSimpleGetWithListener"
    "JmhIncrementBenchmark.increment"
    "JmhIncrementBenchmark.threadLocalIncrement"
)

for benchmark in "${BENCHMARKS_C2[@]}"; do
    echo "Running: $benchmark"
    benchmark_name=$(echo "$benchmark" | tr '.' '_')
    
    java $JVM_OPTS \
        -cp "$(cat cp.txt):target/ignite-benchmarks-2.0.0-SNAPSHOT.jar" \
        org.openjdk.jmh.Main "$benchmark" \
        -f $FORKS \
        -i $ITERATIONS \
        -r $RUNTIME \
        -wi $WARMUP \
        -bm $BENCHMARK_MODE \
        -tu $TIME_UNIT \
        -rf json \
        -rff "$RESULTS_DIR/commit2_feba953/${benchmark_name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit2_feba953/${benchmark_name}.log"
    
    echo "✓ Completed: $benchmark"
    echo ""
done

# ==========================================
# COMMIT 3: 160dab0 (9 benchmarks)
# ==========================================
echo ""
echo "=========================================="
echo "COMMIT 3: 160dab0 (7 benchmarks)"
echo "=========================================="
echo ""

COMMIT3_DIR="$BASE_DIR/commit3_160dab0/source/modules/benchmarks"
cd "$COMMIT3_DIR"

BENCHMARKS_C3=(
    "JmhCacheBenchmark.get"
    "JmhCacheBenchmark.put"
    "JmhFutureAdapterBenchmark.completeFutureGet"
    "JmhFutureAdapterBenchmark.testSimpleGet"
    "JmhFutureAdapterBenchmark.testSimpleGetWithListener"
    "JmhIncrementBenchmark.increment"
    "JmhIncrementBenchmark.threadLocalIncrement"
)

for benchmark in "${BENCHMARKS_C3[@]}"; do
    echo "Running: $benchmark"
    benchmark_name=$(echo "$benchmark" | tr '.' '_')
    
    java $JVM_OPTS \
        -cp "$(cat cp.txt):target/ignite-benchmarks-2.2.0-SNAPSHOT.jar" \
        org.openjdk.jmh.Main "$benchmark" \
        -f $FORKS \
        -i $ITERATIONS \
        -r $RUNTIME \
        -wi $WARMUP \
        -bm $BENCHMARK_MODE \
        -tu $TIME_UNIT \
        -rf json \
        -rff "$RESULTS_DIR/commit3_160dab0/${benchmark_name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit3_160dab0/${benchmark_name}.log"
    
    echo "✓ Completed: $benchmark"
    echo ""
done

echo ""
echo "=========================================="
echo "Smoke Test Complete!"
echo "=========================================="
echo ""
echo "Results saved in: $RESULTS_DIR"
echo ""
echo "Summary:"
echo "  - Commit 1: 4 benchmarks"
echo "  - Commit 2: 7 benchmarks (skipped Park/Notify - freezes)"
echo "  - Commit 3: 7 benchmarks (skipped Park/Notify - freezes)"
echo "  - Total: 18 benchmark runs"
echo ""
