#!/bin/bash

# Script to run smoke tests for both handwritten and AI benchmarks
# 18 handwritten + 18 AI = 36 total benchmark tests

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
echo "Smoke Test: Handwritten + AI Benchmarks"
echo "Total: 36 tests (18 handwritten + 18 AI)"
echo "=========================================="
echo ""

# ==========================================
# COMMIT 1: b038730 (4 handwritten + 4 AI)
# ==========================================
echo ""
echo "=========================================="
echo "COMMIT 1: b038730 (8 tests total)"
echo "=========================================="
echo ""

COMMIT1_DIR="$BASE_DIR/commit1_b038730/source/modules/benchmarks"
cd "$COMMIT1_DIR"

# Handwritten benchmarks
HANDWRITTEN_C1=(
    "JmhCacheBenchmark.get"
    "JmhCacheBenchmark.put"
    "JmhParkVsNotifyBenchmark.condition"
    "JmhParkVsNotifyBenchmark.park"
)

echo "--- Handwritten Benchmarks (4) ---"
for benchmark in "${HANDWRITTEN_C1[@]}"; do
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
        -rff "$RESULTS_DIR/commit1_b038730/handwritten/${benchmark_name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit1_b038730/handwritten/${benchmark_name}.log"
    
    echo "✓ Completed: $benchmark"
    echo ""
done

# AI benchmarks
AI_C1=(
    "JmhCacheBenchmarkAI.get"
    "JmhCacheBenchmarkAI.put"
    "JmhParkVsNotifyBenchmarkAI.condition"
    "JmhParkVsNotifyBenchmarkAI.park"
)

echo "--- AI Benchmarks (4) ---"
for benchmark in "${AI_C1[@]}"; do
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
        -rff "$RESULTS_DIR/commit1_b038730/ai/${benchmark_name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit1_b038730/ai/${benchmark_name}.log"
    
    echo "✓ Completed: $benchmark"
    echo ""
done

# ==========================================
# COMMIT 2: feba953 (7 handwritten + 7 AI)
# ==========================================
echo ""
echo "=========================================="
echo "COMMIT 2: feba953 (14 tests total)"
echo "=========================================="
echo ""

COMMIT2_DIR="$BASE_DIR/commit2_feba953/source/modules/benchmarks"
cd "$COMMIT2_DIR"

# Handwritten benchmarks
HANDWRITTEN_C2=(
    "JmhCacheBenchmark.get"
    "JmhCacheBenchmark.put"
    "JmhFutureAdapterBenchmark.completeFutureGet"
    "JmhFutureAdapterBenchmark.testSimpleGet"
    "JmhFutureAdapterBenchmark.testSimpleGetWithListener"
    "JmhIncrementBenchmark.increment"
    "JmhIncrementBenchmark.threadLocalIncrement"
)

echo "--- Handwritten Benchmarks (7) ---"
for benchmark in "${HANDWRITTEN_C2[@]}"; do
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
        -rff "$RESULTS_DIR/commit2_feba953/handwritten/${benchmark_name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit2_feba953/handwritten/${benchmark_name}.log"
    
    echo "✓ Completed: $benchmark"
    echo ""
done

# AI benchmarks
AI_C2=(
    "JmhCacheBenchmarkAI.get"
    "JmhCacheBenchmarkAI.put"
    "JmhFutureAdapterBenchmarkAI.completeFutureGet"
    "JmhFutureAdapterBenchmarkAI.testSimpleGet"
    "JmhFutureAdapterBenchmarkAI.testSimpleGetWithListener"
    "JmhIncrementBenchmarkAI.increment"
    "JmhIncrementBenchmarkAI.threadLocalIncrement"
)

echo "--- AI Benchmarks (7) ---"
for benchmark in "${AI_C2[@]}"; do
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
        -rff "$RESULTS_DIR/commit2_feba953/ai/${benchmark_name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit2_feba953/ai/${benchmark_name}.log"
    
    echo "✓ Completed: $benchmark"
    echo ""
done

# ==========================================
# COMMIT 3: 160dab0 (7 handwritten + 7 AI)
# ==========================================
echo ""
echo "=========================================="
echo "COMMIT 3: 160dab0 (14 tests total)"
echo "=========================================="
echo ""

COMMIT3_DIR="$BASE_DIR/commit3_160dab0/source/modules/benchmarks"
cd "$COMMIT3_DIR"

# Handwritten benchmarks (same as commit2)
HANDWRITTEN_C3=(
    "JmhCacheBenchmark.get"
    "JmhCacheBenchmark.put"
    "JmhFutureAdapterBenchmark.completeFutureGet"
    "JmhFutureAdapterBenchmark.testSimpleGet"
    "JmhFutureAdapterBenchmark.testSimpleGetWithListener"
    "JmhIncrementBenchmark.increment"
    "JmhIncrementBenchmark.threadLocalIncrement"
)

echo "--- Handwritten Benchmarks (7) ---"
for benchmark in "${HANDWRITTEN_C3[@]}"; do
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
        -rff "$RESULTS_DIR/commit3_160dab0/handwritten/${benchmark_name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit3_160dab0/handwritten/${benchmark_name}.log"
    
    echo "✓ Completed: $benchmark"
    echo ""
done

# AI benchmarks (same as commit2)
AI_C3=(
    "JmhCacheBenchmarkAI.get"
    "JmhCacheBenchmarkAI.put"
    "JmhFutureAdapterBenchmarkAI.completeFutureGet"
    "JmhFutureAdapterBenchmarkAI.testSimpleGet"
    "JmhFutureAdapterBenchmarkAI.testSimpleGetWithListener"
    "JmhIncrementBenchmarkAI.increment"
    "JmhIncrementBenchmarkAI.threadLocalIncrement"
)

echo "--- AI Benchmarks (7) ---"
for benchmark in "${AI_C3[@]}"; do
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
        -rff "$RESULTS_DIR/commit3_160dab0/ai/${benchmark_name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit3_160dab0/ai/${benchmark_name}.log"
    
    echo "✓ Completed: $benchmark"
    echo ""
done

# ==========================================
# SUMMARY
# ==========================================
echo ""
echo "=========================================="
echo "SMOKE TEST COMPLETE!"
echo "=========================================="
echo ""
echo "Results saved in: $RESULTS_DIR"
echo ""
echo "Summary:"
echo "  Commit1: 8 tests (4 handwritten + 4 AI)"
echo "  Commit2: 14 tests (7 handwritten + 7 AI)"
echo "  Commit3: 14 tests (7 handwritten + 7 AI)"
echo "  TOTAL:   36 tests"
echo ""
echo "File structure:"
find "$RESULTS_DIR" -name "*.json" | wc -l | xargs echo "  JSON files:"
find "$RESULTS_DIR" -name "*.log" | wc -l | xargs echo "  Log files:"
echo ""
