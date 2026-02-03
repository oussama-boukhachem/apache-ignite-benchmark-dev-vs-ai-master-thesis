#!/bin/bash

# Complete no-regression (baseline) testing workflow for the server
# Runs all benchmarks WITHOUT injected code (clean baseline)

set -e

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$BASE_DIR"

echo "=========================================="
echo "COMPLETE NO-REGRESSION BASELINE TEST SUITE"
echo "=========================================="
echo "Server: $(hostname)"
echo "Date: $(date)"
echo "Working directory: $BASE_DIR"
echo ""

# Check if regression tests completed
REGRESSION_COUNT=$(find finals/regression -name "*.json" 2>/dev/null | wc -l)
if [ "$REGRESSION_COUNT" -lt 32 ]; then
    echo "WARNING: Regression tests incomplete ($REGRESSION_COUNT/32 results)"
    echo "Consider running ./run_all_regression_tests.sh first"
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Prepare no-regression builds (comment out injected code and rebuild)
echo "Step 1: Preparing no-regression builds..."
echo "This will comment out injected code and rebuild all commits..."
./prepare_no_regression.sh 2>&1 | tee prepare_no_regression_execution_$(date +%Y%m%d_%H%M%S).log
echo ""

# Verify builds succeeded
if ! grep -q "BUILD SUCCESS" build_commit2_benchmarks_only.log 2>/dev/null; then
    echo "ERROR: Commit 2 rebuild failed!"
    exit 1
fi
if ! grep -q "BUILD SUCCESS" build_commit3_benchmarks_only.log 2>/dev/null; then
    echo "ERROR: Commit 3 rebuild failed!"
    exit 1
fi
echo "All commits rebuilt successfully."
echo ""

# Optimize system (in case it was restored)
echo "Step 2: Optimizing system for benchmarking..."
./optimize_system.sh
echo ""

# Create results folders
echo "Step 3: Creating results folders..."
mkdir -p finals/no_regression/commit{1_b038730,2_feba953,3_160dab0}/{handwritten_results,ai_results}
echo "Results folders created."
echo ""

# Run no-regression tests
echo "Step 4: Running no-regression baseline tests..."
echo "This will take approximately 30-60 minutes..."
echo "Testing 32 benchmarks (16 handwritten + 16 AI) WITHOUT injected code"
echo ""
./run_finals_no_regression.sh 2>&1 | tee finals_no_regression_execution_$(date +%Y%m%d_%H%M%S).log

echo ""
echo "=========================================="
echo "NO-REGRESSION BASELINE TESTS COMPLETE!"
echo "=========================================="
echo ""

# Verify results
RESULT_COUNT=$(find finals/no_regression -name "*.json" 2>/dev/null | wc -l)
echo "Results: $RESULT_COUNT JSON files created (expected: 32)"
echo ""

# Show result summary
echo "Results by commit:"
echo "  Commit 1: $(find finals/no_regression/commit1_b038730 -name "*.json" | wc -l) benchmarks"
echo "  Commit 2: $(find finals/no_regression/commit2_feba953 -name "*.json" | wc -l) benchmarks"
echo "  Commit 3: $(find finals/no_regression/commit3_160dab0 -name "*.json" | wc -l) benchmarks"
echo ""

if [ "$RESULT_COUNT" -eq 32 ]; then
    echo "✓ All no-regression tests completed successfully!"
else
    echo "⚠ Warning: Expected 32 results but got $RESULT_COUNT"
    echo "Check the log file for errors."
fi

echo ""
echo "=========================================="
echo "ALL TESTS COMPLETE!"
echo "=========================================="
echo ""
echo "Final results summary:"
echo "  Regression: $(find finals/regression -name "*.json" | wc -l) benchmarks"
echo "  No-regression: $(find finals/no_regression -name "*.json" | wc -l) benchmarks"
echo "  Total: $(find finals -name "*.json" | wc -l) result files"
echo ""
echo "Results location: $BASE_DIR/finals/"
echo ""
echo "Restore system: sudo ./restore_system.sh"
