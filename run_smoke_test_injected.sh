#!/bin/bash

# Smoke test script for INJECTED code (handwritten + AI benchmarks)
# Tests all 36 benchmarks with Blackhole.consumeCPU(1000000L) injected

set -e

BASE_DIR="/home/amesso/Desktop/thesis/2026repos/1pair"
RESULTS_DIR="$BASE_DIR/smoke_test_results_injected"

JVM_OPTS="-Xms6g -Xmx12g"
FORKS=1
ITERATIONS=20
# RUNTIME not used in singleshot mode
WARMUP=0
BENCHMARK_MODE="ss"
TIME_UNIT="ms"

echo "=========================================="
echo "INJECTED CODE SMOKE TEST"
echo "Testing all 36 benchmarks (18 handwritten + 18 AI)"
echo "=========================================="
echo ""

# COMMIT 1
echo "=========================================="
echo "COMMIT 1: b038730 (8 tests)"
echo "=========================================="

COMMIT1_DIR="$BASE_DIR/commit1_b038730/source/modules/benchmarks"
cd "$COMMIT1_DIR"

# Handwritten (skipping park/notify benchmarks - they freeze)
for benchmark in "JmhCacheBenchmark.get" "JmhCacheBenchmark.put"; do
    name=$(echo "$benchmark" | tr '.' '_')
    echo "Running handwritten: $benchmark"
    java $JVM_OPTS -cp "$(cat cp.txt):target/ignite-benchmarks-1.8.0-SNAPSHOT.jar" org.openjdk.jmh.Main "$benchmark" \
        -f $FORKS -i $ITERATIONS -wi $WARMUP -bm $BENCHMARK_MODE -tu $TIME_UNIT -rf json \
        -rff "$RESULTS_DIR/commit1_b038730/handwritten/${name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit1_b038730/handwritten/${name}.log"
done

# AI (skipping park/notify benchmarks - they freeze)
for benchmark in "JmhCacheBenchmarkAI.get" "JmhCacheBenchmarkAI.put"; do
    name=$(echo "$benchmark" | tr '.' '_')
    echo "Running AI: $benchmark"
    java $JVM_OPTS -cp "$(cat cp.txt):target/ignite-benchmarks-1.8.0-SNAPSHOT.jar" org.openjdk.jmh.Main "$benchmark" \
        -f $FORKS -i $ITERATIONS -wi $WARMUP -bm $BENCHMARK_MODE -tu $TIME_UNIT -rf json \
        -rff "$RESULTS_DIR/commit1_b038730/ai/${name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit1_b038730/ai/${name}.log"
done

# COMMIT 2
echo "=========================================="
echo "COMMIT 2: feba953 (14 tests)"
echo "=========================================="

COMMIT2_DIR="$BASE_DIR/commit2_feba953/source/modules/benchmarks"
cd "$COMMIT2_DIR"

# Handwritten
for benchmark in "JmhCacheBenchmark.get" "JmhCacheBenchmark.put" "JmhFutureAdapterBenchmark.completeFutureGet" "JmhFutureAdapterBenchmark.testSimpleGet" "JmhFutureAdapterBenchmark.testSimpleGetWithListener" "JmhIncrementBenchmark.increment" "JmhIncrementBenchmark.threadLocalIncrement"; do
    name=$(echo "$benchmark" | tr '.' '_')
    echo "Running handwritten: $benchmark"
    java $JVM_OPTS -cp "$(cat cp.txt):target/ignite-benchmarks-2.0.0-SNAPSHOT.jar" org.openjdk.jmh.Main "$benchmark" \
        -f $FORKS -i $ITERATIONS -r $RUNTIME -wi $WARMUP -bm $BENCHMARK_MODE -tu $TIME_UNIT -rf json \
        -rff "$RESULTS_DIR/commit2_feba953/handwritten/${name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit2_feba953/handwritten/${name}.log"
done

# AI
for benchmark in "JmhCacheBenchmarkAI.get" "JmhCacheBenchmarkAI.put" "JmhFutureAdapterBenchmarkAI.completeFutureGet" "JmhFutureAdapterBenchmarkAI.testSimpleGet" "JmhFutureAdapterBenchmarkAI.testSimpleGetWithListener" "JmhIncrementBenchmarkAI.increment" "JmhIncrementBenchmarkAI.threadLocalIncrement"; do
    name=$(echo "$benchmark" | tr '.' '_')
    echo "Running AI: $benchmark"
    java $JVM_OPTS -cp "$(cat cp.txt):target/ignite-benchmarks-2.0.0-SNAPSHOT.jar" org.openjdk.jmh.Main "$benchmark" \
        -f $FORKS -i $ITERATIONS -r $RUNTIME -wi $WARMUP -bm $BENCHMARK_MODE -tu $TIME_UNIT -rf json \
        -rff "$RESULTS_DIR/commit2_feba953/ai/${name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit2_feba953/ai/${name}.log"
done

# COMMIT 3
echo "=========================================="
echo "COMMIT 3: 160dab0 (14 tests)"
echo "=========================================="

COMMIT3_DIR="$BASE_DIR/commit3_160dab0/source/modules/benchmarks"
cd "$COMMIT3_DIR"

# Handwritten
for benchmark in "JmhCacheBenchmark.get" "JmhCacheBenchmark.put" "JmhFutureAdapterBenchmark.completeFutureGet" "JmhFutureAdapterBenchmark.testSimpleGet" "JmhFutureAdapterBenchmark.testSimpleGetWithListener" "JmhIncrementBenchmark.increment" "JmhIncrementBenchmark.threadLocalIncrement"; do
    name=$(echo "$benchmark" | tr '.' '_')
    echo "Running handwritten: $benchmark"
    java $JVM_OPTS -cp "$(cat cp.txt):target/ignite-benchmarks-2.2.0-SNAPSHOT.jar" org.openjdk.jmh.Main "$benchmark" \
        -f $FORKS -i $ITERATIONS -r $RUNTIME -wi $WARMUP -bm $BENCHMARK_MODE -tu $TIME_UNIT -rf json \
        -rff "$RESULTS_DIR/commit3_160dab0/handwritten/${name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit3_160dab0/handwritten/${name}.log"
done

# AI
for benchmark in "JmhCacheBenchmarkAI.get" "JmhCacheBenchmarkAI.put" "JmhFutureAdapterBenchmarkAI.completeFutureGet" "JmhFutureAdapterBenchmarkAI.testSimpleGet" "JmhFutureAdapterBenchmarkAI.testSimpleGetWithListener" "JmhIncrementBenchmarkAI.increment" "JmhIncrementBenchmarkAI.threadLocalIncrement"; do
    name=$(echo "$benchmark" | tr '.' '_')
    echo "Running AI: $benchmark"
    java $JVM_OPTS -cp "$(cat cp.txt):target/ignite-benchmarks-2.2.0-SNAPSHOT.jar" org.openjdk.jmh.Main "$benchmark" \
        -f $FORKS -i $ITERATIONS -r $RUNTIME -wi $WARMUP -bm $BENCHMARK_MODE -tu $TIME_UNIT -rf json \
        -rff "$RESULTS_DIR/commit3_160dab0/ai/${name}.json" \
        2>&1 | tee "$RESULTS_DIR/commit3_160dab0/ai/${name}.log"
done

echo ""
echo "=========================================="
echo "INJECTED SMOKE TEST COMPLETE!"
echo "=========================================="
echo "Total: 36 tests (18 handwritten + 18 AI)"
find "$RESULTS_DIR" -name "*.json" | wc -l | xargs echo "JSON files:"
find "$RESULTS_DIR" -name "*.log" | wc -l | xargs echo "Log files:"
