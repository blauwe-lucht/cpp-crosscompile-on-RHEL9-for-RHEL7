# C++ Cross-Compilation for RHEL 7 - Proof of Concept

This project demonstrates the challenges and solutions for cross-compiling C++11 applications on RHEL 9 to run on RHEL 7, with a focus on using lld for faster linking.

## The Problem

When you build a C++11 binary on RHEL 9 using default settings, it will **not run on RHEL 7** due to glibc incompatibility:

- RHEL 9 uses glibc 2.34+
- RHEL 7 uses glibc 2.17
- Binaries built on RHEL 9 will reference newer glibc symbols that don't exist on RHEL 7

## Project Structure

```text
.
├── .devcontainer/          # VS Code devcontainer configuration
│   ├── devcontainer.json   # Devcontainer settings
│   ├── docker-compose.yml  # Multi-container setup
│   └── Dockerfile          # RHEL 9 build environment
├── src/
│   └── main.cpp            # Sample C++11 application
├── build-naive.sh          # Build script (run in devcontainer)
└── test-on-rhel7.sh        # Test script (run on host)
```

## Getting Started

### 1. Open in VS Code DevContainer

1. Open this folder in VS Code
2. When prompted, click "Reopen in Container" (or use Command Palette: "Dev Containers: Reopen in Container")
3. VS Code will build the RHEL 9 development environment

### 2. Build the Application (in devcontainer)

Inside the devcontainer terminal, run:

```bash
./build-naive.sh
```

This builds the C++11 app with both g++/ld and clang++/lld, showing the glibc symbols required.

### 3. Test on RHEL 7 (on host)

Exit the devcontainer and run from your host machine:

```bash
./test-on-rhel7.sh
```

This script:

- Starts a RHEL 7 (CentOS 7) container
- Attempts to run both binaries
- Shows the incompatibility errors
- Cleans up automatically

Expected result: Both binaries **fail** with errors like:

```text
./app-gcc-ld: /lib64/libc.so.6: version `GLIBC_2.XX' not found
```

This proves that binaries built on RHEL 9 with default settings are incompatible with RHEL 7.

## What This Demonstrates

1. **The incompatibility problem**: RHEL 9 binaries won't run on RHEL 7
2. **lld availability**: lld works on RHEL 9 for building binaries
3. **Next step needed**: Cross-compilation with proper RHEL 7 compatibility (to be implemented)

## Next Steps

Future additions to this PoC will show:

- How to properly cross-compile for RHEL 7 compatibility
- Link time comparison between ld and lld
- Successfully running RHEL 7-compatible binaries

## Requirements

- Docker
- VS Code with Dev Containers extension
- Or manually: RHEL 9 / UBI 9 container with build tools
