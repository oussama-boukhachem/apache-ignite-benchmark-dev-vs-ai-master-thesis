#!/bin/bash

# Run regression tests with system optimization

set -e

BASE_DIR="/home/amesso/Desktop/thesis/2026repos/1pair"
cd "$BASE_DIR"

echo "=========================================="
echo "REGRESSION TESTS WITH SYSTEM OPTIMIZATION"
echo "=========================================="
echo ""

# Optimize system
echo "Optimizing system for benchmarking..."
./optimize_system.sh
echo ""

# Run regression tests
echo "Running regression tests (32 benchmarks with injected code)..."
echo "Expected duration: 30-60 minutes"
echo ""
./run_finals_regression.sh 2>&1 | tee finals_regression_execution_optimized.log

echo ""
echo "=========================================="
echo "REGRESSION TESTS COMPLETE!"
echo "=========================================="
echo ""
echo "Results:"
find finals/regression -name "*.json" | wc -l
echo "JSON files created"
echo ""
echo "Don't forget to run restore_system.sh when done!"
