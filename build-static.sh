#!/bin/bash

# This script builds with static linking to avoid runtime dependencies
# This is one approach to make binaries more portable across RHEL versions

set -e

BUILD_DIR="build/static"
mkdir -p "$BUILD_DIR"

echo "============================================"
echo "Building with static linking"
echo "============================================"
echo

# Build with g++ and full static linking
echo "[1/4] Building with g++ (fully static)..."
g++ -std=c++11 -static -o "$BUILD_DIR/app-gcc-ld-static" src/main.cpp -pthread
echo "  Built: $BUILD_DIR/app-gcc-ld-static"

# Build with clang++ and lld (fully static)
echo "[2/4] Building with clang++ and lld (fully static)..."
clang++ -std=c++11 -static -fuse-ld=lld -o "$BUILD_DIR/app-clang-lld-static" src/main.cpp -pthread
echo "  Built: $BUILD_DIR/app-clang-lld-static"

# Build with g++ and partial static linking (C++ stdlib only)
echo "[3/4] Building with g++ (static C++ stdlib only)..."
g++ -std=c++11 -static-libstdc++ -static-libgcc -o "$BUILD_DIR/app-gcc-ld-partial" src/main.cpp -pthread
echo "  Built: $BUILD_DIR/app-gcc-ld-partial"

# Build with clang++ and lld (partial static)
echo "[4/4] Building with clang++ and lld (static C++ stdlib only)..."
clang++ -std=c++11 -static-libstdc++ -static-libgcc -fuse-ld=lld -o "$BUILD_DIR/app-clang-lld-partial" src/main.cpp -pthread
echo "  Built: $BUILD_DIR/app-clang-lld-partial"

echo
echo "============================================"
echo "Build complete! Analyzing binaries..."
echo "============================================"
echo

for binary in "$BUILD_DIR"/app-*; do
    echo "Binary: $(basename $binary)"
    echo "  File type:"
    file "$binary" | sed 's/^/    /'

    echo "  Size:"
    ls -lh "$binary" | awk '{print "    " $5}'

    echo "  Dynamic libraries required:"
    if ldd "$binary" 2>/dev/null | grep -q "not a dynamic executable"; then
        echo "    None (fully static)"
    else
        ldd "$binary" | sed 's/^/    /'
    fi

    if objdump -T "$binary" 2>/dev/null | grep -q GLIBC; then
        echo "  Required glibc version:"
        objdump -T "$binary" | grep GLIBC | sed 's/.*GLIBC_/    GLIBC_/' | sort -u | tail -5
    else
        echo "  Required glibc version:"
        echo "    None (glibc statically linked)"
    fi
    echo
done

echo "============================================"
echo "Static vs Dynamic Linking Trade-offs:"
echo "============================================"
echo "Fully static (-static):"
echo "  ✓ Maximum portability (no runtime dependencies)"
echo "  ✗ Large binary size"
echo "  ✗ No security updates without rebuild"
echo "  ✗ May have issues with NSS/DNS resolution"
echo
echo "Partial static (-static-libstdc++ -static-libgcc):"
echo "  ✓ Avoids C++ stdlib version issues"
echo "  ✓ Smaller than fully static"
echo "  ✗ Still depends on glibc version"
echo "============================================"
