#!/bin/bash

# Simplified test script that runs a standalone RHEL 7 container
# This can be run from either the host or from inside the devcontainer

set -e

BUILD_DIR="build/naive"
CONTAINER_NAME="rhel7-test-$(date +%s)"

echo "============================================"
echo "Testing binaries on RHEL 7 (CentOS 7)"
echo "Simple standalone container approach"
echo "============================================"
echo

if [ ! -d "$BUILD_DIR" ]; then
    echo "Error: Build directory not found. Run ./build-naive.sh first"
    exit 1
fi

# Get absolute path to workspace
WORKSPACE_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Starting temporary RHEL 7 container..."
docker run -d --name "$CONTAINER_NAME" \
    -v "$WORKSPACE_PATH:/workspace:ro" \
    centos:7 \
    sleep 300

echo "Container started: $CONTAINER_NAME"
echo

# Function to cleanup container on exit
cleanup() {
    echo
    echo "============================================"
    echo "Cleaning up container..."
    echo "============================================"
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

    # Show glibc version in RHEL 7 container (once)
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
        echo
        echo "  This proves the incompatibility problem!"
    fi
    echo
done

echo "============================================"
echo "Test complete!"
echo "============================================"
