#!/bin/bash

# Complete regression testing workflow for the server
# Runs all benchmarks WITH injected code (Blackhole.consumeCPU)

set -e

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$BASE_DIR"

echo "=========================================="
echo "COMPLETE REGRESSION TEST SUITE"
echo "=========================================="
echo "Server: $(hostname)"
echo "Date: $(date)"
echo "Working directory: $BASE_DIR"
echo ""

# Check if commits are built
if [ ! -f "commit1_b038730/source/modules/benchmarks/target/ignite-benchmarks-1.8.0-SNAPSHOT.jar" ]; then
    echo "ERROR: Benchmarks not built!"
    echo "Please run the builds first (they should already be built from your local machine)"
    exit 1
fi

# Optimize system for benchmarking
echo "Step 1: Optimizing system for benchmarking..."
./optimize_system.sh
echo ""

# Create results folders
echo "Step 2: Creating results folders..."
mkdir -p finals/regression/commit{1_b038730,2_feba953,3_160dab0}/{handwritten_results,ai_results}
echo "Results folders created."
echo ""

# Run regression tests
echo "Step 3: Running regression tests..."
echo "This will take approximately 30-60 minutes..."
echo "Testing 32 benchmarks (16 handwritten + 16 AI) with injected code"
echo ""
./run_finals_regression.sh 2>&1 | tee finals_regression_execution_$(date +%Y%m%d_%H%M%S).log

echo ""
echo "=========================================="
echo "REGRESSION TESTS COMPLETE!"
echo "=========================================="
echo ""

# Verify results
RESULT_COUNT=$(find finals/regression -name "*.json" 2>/dev/null | wc -l)
echo "Results: $RESULT_COUNT JSON files created (expected: 32)"
echo ""

# Show result summary
echo "Results by commit:"
echo "  Commit 1: $(find finals/regression/commit1_b038730 -name "*.json" | wc -l) benchmarks"
echo "  Commit 2: $(find finals/regression/commit2_feba953 -name "*.json" | wc -l) benchmarks"
echo "  Commit 3: $(find finals/regression/commit3_160dab0 -name "*.json" | wc -l) benchmarks"
echo ""

if [ "$RESULT_COUNT" -eq 32 ]; then
    echo "✓ All regression tests completed successfully!"
else
    echo "⚠ Warning: Expected 32 results but got $RESULT_COUNT"
    echo "Check the log file for errors."
fi

echo ""
echo "Next step: Run ./run_all_no_regression_tests.sh for baseline"
echo ""
echo "Don't forget to run: sudo ./restore_system.sh when done!"
