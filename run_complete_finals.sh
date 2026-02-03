#!/bin/bash

# Complete finals workflow: prepare system, run regression tests, revert code, run no-regression tests

set -e

BASE_DIR="/home/amesso/Desktop/thesis/2026repos/1pair"
cd "$BASE_DIR"

echo "=========================================="
echo "COMPLETE FINALS TEST WORKFLOW"
echo "=========================================="
echo ""

# Step 1: Optimize system for benchmarking
echo "Step 1: Optimizing system for benchmarking..."
./optimize_system.sh
echo "System optimized!"
echo ""

# Step 2: Run regression tests (with injected code - already built)
echo "Step 2: Running regression tests (with injected code)..."
echo "This will take 30-60 minutes..."
./run_finals_regression.sh 2>&1 | tee finals_regression_execution.log
echo "Regression tests complete!"
echo ""

# Step 3: Comment out injection code and rebuild
echo "Step 3: Preparing no-regression builds..."
./prepare_no_regression.sh 2>&1 | tee prepare_no_regression_execution.log
echo "No-regression builds ready!"
echo ""

# Step 4: Run no-regression tests (without injected code)
echo "Step 4: Running no-regression baseline tests..."
echo "This will take 30-60 minutes..."
./run_finals_no_regression.sh 2>&1 | tee finals_no_regression_execution.log
echo "No-regression tests complete!"
echo ""

# Step 5: Restore system
echo "Step 5: Restoring system to normal..."
./restore_system.sh
echo "System restored!"
echo ""

echo "=========================================="
echo "ALL TESTS COMPLETE!"
echo "=========================================="
echo ""
echo "Results summary:"
find finals/regression -name "*.json" | wc -l
echo "regression JSON files"
find finals/no_regression -name "*.json" | wc -l
echo "no-regression JSON files"
