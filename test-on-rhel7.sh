#!/bin/bash

# This script tests the built binaries on RHEL 7 (CentOS 7)
# to demonstrate the incompatibility problem
#
# NOTE: This script uses Docker to run a RHEL 7 container.
# When running from inside the devcontainer, it uses the host's Docker daemon
# via the mounted Docker socket (/var/run/docker.sock)

set -e

BUILD_DIR="build/naive"

echo "============================================"
echo "Testing binaries on RHEL 7 (CentOS 7)"
echo "============================================"
echo

if [ ! -d "$BUILD_DIR" ]; then
    echo "Error: Build directory not found. Run ./build-naive.sh first"
    exit 1
fi

# Determine the correct path for docker-compose.yml
if [ -f ".devcontainer/docker-compose.yml" ]; then
    COMPOSE_FILE=".devcontainer/docker-compose.yml"
elif [ -f "../.devcontainer/docker-compose.yml" ]; then
    COMPOSE_FILE="../.devcontainer/docker-compose.yml"
else
    echo "Error: Cannot find docker-compose.yml"
    exit 1
fi

# Start the RHEL 7 container with docker compose
echo "Starting RHEL 7 test container..."
docker compose -f "$COMPOSE_FILE" --profile testing up -d runtime-rhel7
echo

# Wait for container to be ready
sleep 2

echo "Testing binaries in RHEL 7 environment..."
echo

# Test each binary
for binary in "$BUILD_DIR"/app-*; do
    binary_name=$(basename "$binary")
    echo "----------------------------------------"
    echo "Testing: $binary_name"
    echo "----------------------------------------"

    # Show glibc version in RHEL 7 container
    if [ "$binary_name" == "$(basename $(ls $BUILD_DIR/app-* | head -1))" ]; then
        echo "RHEL 7 glibc version:"
        docker compose -f "$COMPOSE_FILE" exec -T runtime-rhel7 \
            rpm -q glibc | sed 's/^/  /'
        echo
    fi

    echo "Attempting to run $binary_name:"
    if docker compose -f "$COMPOSE_FILE" exec -T runtime-rhel7 \
        /workspace/"$binary" 2>&1; then
        echo "  ✓ SUCCESS: Binary ran on RHEL 7!"
    else
        echo "  ✗ FAILED: Binary is incompatible with RHEL 7"
        echo
        echo "  Expected error: version 'GLIBC_X.XX' not found"
        echo "  This proves the incompatibility problem!"
    fi
    echo
done

echo "============================================"
echo "Cleaning up..."
echo "============================================"
docker compose -f "$COMPOSE_FILE" --profile testing down

echo
echo "Test complete!"
