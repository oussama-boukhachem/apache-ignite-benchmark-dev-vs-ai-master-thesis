#!/bin/bash

# Run no-regression tests with system optimization  

set -e

BASE_DIR="/home/amesso/Desktop/thesis/2026repos/1pair"
cd "$BASE_DIR"

echo "=========================================="
echo "NO-REGRESSION TESTS WITH SYSTEM OPTIMIZATION"
echo "=========================================="
echo ""

# Optimize system
echo "Optimizing system for benchmarking..."
./optimize_system.sh
echo ""

# Run no-regression tests
echo "Running no-regression baseline tests (32 benchmarks without injected code)..."
echo "Expected duration: 30-60 minutes"
echo ""
./run_finals_no_regression.sh 2>&1 | tee finals_no_regression_execution_optimized.log

echo ""
echo "=========================================="
echo "NO-REGRESSION TESTS COMPLETE!"
echo "=========================================="
echo ""
echo "Results:"
find finals/no_regression -name "*.json" | wc -l
echo "JSON files created"
echo ""
echo "Don't forget to run restore_system.sh when done!"
