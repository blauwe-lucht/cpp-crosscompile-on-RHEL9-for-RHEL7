#!/bin/bash

# This script demonstrates the PROBLEM:
# Building a C++11 binary on RHEL 9 using standard settings
# This binary will NOT run on RHEL 7 due to glibc incompatibility

set -e

BUILD_DIR="build/naive"
mkdir -p "$BUILD_DIR"

echo "============================================"
echo "Building with RHEL 9 default settings"
echo "This will create a binary incompatible with RHEL 7"
echo "============================================"
echo

# Build with g++ (default RHEL 9 settings)
echo "[1/2] Building with g++ (default linker: ld)..."
g++ -std=c++11 -o "$BUILD_DIR/app-gcc-ld" src/main.cpp -pthread
echo "  Built: $BUILD_DIR/app-gcc-ld"

# Build with clang++ using lld
echo "[2/2] Building with clang++ and lld..."
clang++ -std=c++11 -fuse-ld=lld -o "$BUILD_DIR/app-clang-lld" src/main.cpp -pthread
echo "  Built: $BUILD_DIR/app-clang-lld"

echo
echo "============================================"
echo "Build complete! Analyzing binaries..."
echo "============================================"
echo

for binary in "$BUILD_DIR"/app-*; do
    echo "Binary: $(basename $binary)"
    echo "  File type:"
    file "$binary" | sed 's/^/    /'
    echo "  Required glibc version:"
    objdump -T "$binary" | grep GLIBC | sed 's/.*GLIBC_/    GLIBC_/' | sort -u | tail -5
    echo "  Linker used:"
    readelf -p .comment "$binary" 2>/dev/null | grep -E "(GCC|ld\.lld)" | sed 's/^/    /' || echo "    (unable to determine)"
    echo
done

echo "============================================"
echo "Note: RHEL 7 has glibc 2.17"
echo "Any symbols requiring glibc > 2.17 will fail on RHEL 7"
echo "============================================"
