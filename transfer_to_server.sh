#!/bin/bash

# Transfer workspace to server using rsync
# Usage: ./transfer_to_server.sh username@server-ip

if [ -z "$1" ]; then
    echo "Usage: $0 username@server-ip"
    echo "Example: $0 user@192.168.1.100"
    exit 1
fi

SERVER="$1"
SOURCE_DIR="/home/amesso/Desktop/thesis/2026repos/1pair/"
DEST_DIR="thesis"

echo "=========================================="
echo "Transferring workspace to server"
echo "=========================================="
echo "Source: $SOURCE_DIR"
echo "Destination: $SERVER:~/$DEST_DIR/"
echo ""
echo "This will transfer ~2.4GB including all built JARs"
echo "Estimated time: 10-20 minutes (depends on connection speed)"
echo ""

# Ask for confirmation
read -p "Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Transfer cancelled"
    exit 1
fi

echo ""
echo "Starting transfer..."
echo ""

# Use rsync with options:
# -a: archive mode (preserves permissions, timestamps, etc)
# -v: verbose output
# -z: compress during transfer
# --progress: show progress for each file
# --stats: show transfer statistics at end
# --exclude: skip git files if they exist

rsync -avz \
    --progress \
    --stats \
    --exclude='.git' \
    --exclude='.gitignore' \
    "$SOURCE_DIR" \
    "$SERVER:~/$DEST_DIR/"

if [ $? -eq 0 ]; then
    echo ""
    echo "=========================================="
    echo "Transfer completed successfully!"
    echo "=========================================="
    echo ""
    echo "Next steps on the server:"
    echo "1. ssh $SERVER"
    echo "2. cd ~/thesis"
    echo "3. ./server_setup.sh"
    echo "4. ./run_all_regression_tests.sh"
    echo "5. ./run_all_no_regression_tests.sh"
    echo ""
else
    echo ""
    echo "Transfer failed! Check the error messages above."
    exit 1
fi
