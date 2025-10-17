#!/bin/bash

# Test script to run RHEL 7 container and verify binary incompatibility
# Run this from your HOST machine (not inside devcontainer)

set -e

BUILD_DIR="build/naive"
CONTAINER_NAME="rhel7-test-$(date +%s)"

echo "============================================"
echo "Testing binaries on RHEL 7 (CentOS 7)"
echo "============================================"
echo

if [ ! -d "$BUILD_DIR" ]; then
    echo "Error: Build directory not found."
    echo "First run ./build-naive.sh inside the devcontainer"
    exit 1
fi

# Get absolute path to workspace
WORKSPACE_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Starting RHEL 7 container..."
docker run -d --name "$CONTAINER_NAME" \
    -v "$WORKSPACE_PATH:/workspace:ro" \
    centos:7 \
    sleep 300

echo "Container started: $CONTAINER_NAME"
echo

# Cleanup on exit
cleanup() {
    echo
    echo "Cleaning up container..."
    docker rm -f "$CONTAINER_NAME" > /dev/null 2>&1 || true
}
trap cleanup EXIT

echo "Testing binaries in RHEL 7 environment..."
echo

# Test each binary
for binary in "$BUILD_DIR"/app-*; do
    binary_name=$(basename "$binary")
    echo "----------------------------------------"
    echo "Testing: $binary_name"
    echo "----------------------------------------"

    # Show glibc version once
    if [ "$binary_name" == "$(basename $(ls $BUILD_DIR/app-* | head -1))" ]; then
        echo "RHEL 7 glibc version:"
        docker exec "$CONTAINER_NAME" rpm -q glibc | sed 's/^/  /'
        echo
    fi

    echo "Attempting to run $binary_name:"
    if docker exec "$CONTAINER_NAME" /workspace/"$binary" 2>&1; then
        echo "  ✓ SUCCESS: Binary ran on RHEL 7!"
    else
        echo "  ✗ FAILED: Binary is incompatible with RHEL 7"
        echo "  (This is expected - proves the incompatibility problem!)"
    fi
    echo
done

echo "============================================"
echo "Test complete!"
echo "============================================"
