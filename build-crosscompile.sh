#!/bin/bash

# Cross-compile for RHEL 7 using the RHEL 7 sysroot
# This builds dynamically-linked binaries that will work on RHEL 7

set -euo pipefail

BUILD_DIR="build/crosscompile"
SYSROOT="/opt/rhel7-sysroot"

mkdir -p "$BUILD_DIR"

echo "============================================"
echo "Cross-compiling for RHEL 7"
echo "Using sysroot: $SYSROOT"
echo "============================================"
echo

# Check if sysroot exists
if [ ! -d "$SYSROOT" ]; then
    echo "Error: RHEL 7 sysroot not found at $SYSROOT"
    echo "The devcontainer should have created this automatically."
    echo "Try rebuilding the devcontainer."
    exit 1
fi

# Build with g++ and ld
echo "[1/2] Cross-compiling with g++ (using ld)..."
g++ -std=c++11 \
    --sysroot="$SYSROOT" \
    -B"$SYSROOT/usr/lib64" \
    -nostdinc++ \
    -isystem "$SYSROOT/usr/include/c++/4.8.5" \
    -isystem "$SYSROOT/usr/include/c++/4.8.5/x86_64-redhat-linux" \
    -L"$SYSROOT/lib64" \
    -L"$SYSROOT/usr/lib64" \
    -Wl,-rpath-link,"$SYSROOT/lib64:$SYSROOT/usr/lib64" \
    -Wl,--dynamic-linker=/lib64/ld-linux-x86-64.so.2 \
    -o "$BUILD_DIR/app-gcc-ld-cross" \
    src/main.cpp \
    -Wl,-Bdynamic \
    -l:libstdc++.so.6 \
    -pthread
echo "  Built: $BUILD_DIR/app-gcc-ld-cross"

# Build with clang++ and lld
echo "[2/2] Cross-compiling with clang++ (using lld)..."
clang++ -std=c++11 \
    --sysroot="$SYSROOT" \
    -fuse-ld=lld \
    -B"$SYSROOT/usr/lib64" \
    -nostdinc++ \
    -nostdlib++ \
    -isystem "$SYSROOT/usr/include/c++/4.8.5" \
    -isystem "$SYSROOT/usr/include/c++/4.8.5/x86_64-redhat-linux" \
    -L"$SYSROOT/lib64" \
    -L"$SYSROOT/usr/lib64" \
    -Wl,--dynamic-linker=/lib64/ld-linux-x86-64.so.2 \
    -Wl,-rpath-link,"$SYSROOT/lib64:$SYSROOT/usr/lib64" \
    -o "$BUILD_DIR/app-clang-lld-cross" \
    src/main.cpp \
    "$SYSROOT/usr/lib64/libstdc++.so.6" \
    -pthread
echo "  Built: $BUILD_DIR/app-clang-lld-cross"

echo
echo "============================================"
echo "Build complete! Analyzing binaries..."
echo "============================================"
echo

for binary in "$BUILD_DIR"/app-*; do
    echo "Binary: $(basename $binary)"
    echo "  File type:"
    file "$binary" | sed 's/^/    /'

    echo "  Dynamic libraries required:"
    ldd "$binary" 2>/dev/null | sed 's/^/    /' || echo "    (ldd failed)"

    echo "  Required glibc version:"
    objdump -T "$binary" | grep GLIBC | sed 's/.*GLIBC_/    GLIBC_/' | sort -u | tail -5

    echo "  Interpreter (dynamic linker):"
    readelf -l "$binary" | grep "interpreter" | sed 's/^/    /'
    echo
done

echo "============================================"
echo "These binaries are linked against RHEL 7's glibc"
echo "and should run on RHEL 7!"
echo "============================================"
