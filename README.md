# C++ Cross-Compilation for RHEL 7 - Proof of Concept

This project demonstrates cross-compiling C++11 applications on RHEL 9 to run on RHEL 7, with a focus on using lld for faster linking.

## The Problem

When you build a C++11 binary on RHEL 9 using default settings, it will **not run on RHEL 7** due to library incompatibility:

- RHEL 9 uses glibc 2.34+ and GLIBCXX 3.4.30+
- RHEL 7 uses glibc 2.17 and GLIBCXX 3.4.19
- Binaries built on RHEL 9 will reference newer symbols that don't exist on RHEL 7

## Solutions

This project demonstrates three approaches:

1. **Naive build** (fails on RHEL 7) - Shows the problem
2. **Static linking** - Works but creates large binaries
3. **Cross-compilation** - Best solution: dynamic linking with RHEL 7 compatibility

## Project Structure

```text
.
├── .devcontainer/
│   ├── devcontainer.json       # VS Code devcontainer configuration
│   ├── docker-compose.yml      # Container setup
│   └── Dockerfile              # Multi-stage: RHEL 9 + RHEL 7 sysroot
├── src/
│   └── main.cpp                # Sample C++11 application
├── build-naive.sh              # Demonstrates the incompatibility problem
├── build-static.sh             # Static linking approach
├── build-crosscompile.sh       # Cross-compilation (recommended)
├── test-dynamic-on-rhel7.sh    # Test naive builds
├── test-static-on-rhel7.sh     # Test static builds
└── test-crosscompile-on-rhel7.sh # Test cross-compiled builds
```

## Getting Started

### 1. Open in VS Code DevContainer

1. Open this folder in VS Code
2. Click "Reopen in Container" (or Command Palette: "Dev Containers: Reopen in Container")
3. VS Code will build the RHEL 9 development environment with RHEL 7 sysroot

The Dockerfile uses a multi-stage build:
- Stage 1: Extracts RHEL 7 libraries and headers from CentOS 7
- Stage 2: RHEL 9 build environment with RHEL 7 sysroot at `/opt/rhel7-sysroot`

### 2. Demonstrate the Problem (Optional)

Inside the devcontainer:

```bash
./build-naive.sh
```

Then on your host:

```bash
./test-dynamic-on-rhel7.sh
```

Expected result: Binaries **fail** on RHEL 7 with glibc/libstdc++ version errors.

### 3. Try Static Linking (Optional)

Inside the devcontainer:

```bash
./build-static.sh
```

Then on your host:

```bash
./test-static-on-rhel7.sh
```

Result: Static binaries work but are much larger (~2MB vs ~20KB).

### 4. Cross-Compile for RHEL 7 (Recommended)

Inside the devcontainer:

```bash
./build-crosscompile.sh
```

This creates two binaries:
- `app-gcc-ld-cross` - Built with g++ and traditional ld linker
- `app-clang-lld-cross` - Built with clang++ and lld (faster linking)

Then on your host:

```bash
./test-crosscompile-on-rhel7.sh
```

Result: Both binaries run successfully on RHEL 7! ✓

## How Cross-Compilation Works

The cross-compilation approach:

1. **Uses RHEL 7 sysroot** - Headers and libraries from RHEL 7
2. **Compiles on RHEL 9** - Modern compiler and tools
3. **Links against RHEL 7 libraries** - Compatible with old glibc/libstdc++
4. **Dynamic linking** - Smaller binaries that can receive security updates

### Key Compiler Flags

**For both g++ and clang++:**
```bash
--sysroot=/opt/rhel7-sysroot              # Use RHEL 7 system root
-B/opt/rhel7-sysroot/usr/lib64            # Find startup files (crt*.o)
-nostdinc++                                # Don't use host C++ headers
-isystem /opt/rhel7-sysroot/usr/include/c++/4.8.5  # Use RHEL 7 C++ headers
-L/opt/rhel7-sysroot/lib64                # Library search path
-Wl,--dynamic-linker=/lib64/ld-linux-x86-64.so.2   # RHEL 7 dynamic linker
```

**For clang++ with lld:**
```bash
-fuse-ld=lld                              # Use lld for faster linking
-nostdlib++                                # Don't auto-link libstdc++
/opt/rhel7-sysroot/usr/lib64/libstdc++.so.6  # Explicitly link RHEL 7 libstdc++
```

## Results

### Library Versions

Cross-compiled binaries use:
- **glibc**: 2.17 (RHEL 7)
- **GLIBCXX**: Max 3.4.18 (RHEL 7's GCC 4.8.5)

### Binary Sizes

- Naive build: 42-65KB (but doesn't work on RHEL 7)
- Static build (fully static): ~2.4MB (works, but large)
- Static build (partial): ~1.4MB (still doesn't work on RHEL 7)
- Cross-compiled: 42-49KB (works on RHEL 7!) ✓

### Linking Speed

lld is significantly faster than ld for large projects. For this small example, the difference is negligible, but for larger codebases, lld can be 2-5x faster.

## Benefits of This Approach

1. **Compatible** - Runs on RHEL 7 without issues
2. **Small binaries** - Dynamic linking keeps size down
3. **Security updates** - Can benefit from system library updates
4. **Fast builds** - lld speeds up linking for large projects
5. **Modern tooling** - Use latest compilers while targeting old systems

## Requirements

- Docker
- VS Code with Dev Containers extension
- Or manually: Access to both RHEL 9/UBI 9 and RHEL 7/CentOS 7 containers

## Limitations

- Cross-compiled binaries are limited to features available in RHEL 7's kernel (3.10)
- C++11/C++14 work well; newer standards may use features not available on RHEL 7
- System calls introduced after kernel 3.10 will fail at runtime
