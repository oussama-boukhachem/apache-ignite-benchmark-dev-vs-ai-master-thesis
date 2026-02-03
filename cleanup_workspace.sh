#!/bin/bash

# Clean up temporary files from the workspace
# SAFE: Only removes logs, temp results, and zip files
# PRESERVES: All commit folders, scripts, and finals results

set -e

cd "$(dirname "$0")"

echo "=========================================="
echo "Cleaning up workspace for git push"
echo "=========================================="
echo ""

# Remove build logs
echo "Removing build logs..."
rm -f build*.log

# Remove temporary smoke test results
echo "Removing smoke test results..."
rm -rf smoke_test_results/
rm -rf smoke_test_results_injected/
rm -f smoke_test*.log

# Remove execution logs (keep only the finals results)
echo "Removing execution logs..."
rm -f finals_*.log
rm -f prepare_no_regression_execution.log

# Remove zip files
echo "Removing zip files..."
rm -f *.zip

echo ""
echo "=========================================="
echo "Cleanup complete!"
echo "=========================================="
echo ""
echo "Preserved:"
echo "  - All commit folders (commit1, commit2, commit3)"
echo "  - Finals results folder"
echo "  - All scripts (.sh files)"
echo "  - Documentation (.md files)"
echo "  - .github folder"
echo ""
echo "Removed:"
echo "  - Build logs"
echo "  - Smoke test results"
echo "  - Execution logs"
echo "  - Zip files"
