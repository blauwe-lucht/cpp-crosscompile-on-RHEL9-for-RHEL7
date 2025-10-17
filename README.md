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
├── build-naive.sh          # Build script demonstrating the problem
├── test-on-rhel7.sh        # Test script using docker-compose
└── test-on-rhel7-simple.sh # Simplified test script (standalone)
```

## Getting Started

### 1. Open in VS Code DevContainer

1. Open this folder in VS Code
2. When prompted, click "Reopen in Container" (or use Command Palette: "Dev Containers: Reopen in Container")
3. VS Code will build the RHEL 9 development environment

### 2. Build the Application (Demonstrating the Problem)

Inside the devcontainer, run:

```bash
./build-naive.sh
```

This script:

- Builds the C++11 app with g++ using the default linker (ld)
- Builds the C++11 app with clang++ using lld
- Shows the glibc symbols required by each binary

Expected output shows both binaries require glibc > 2.17.

### 3. Test on RHEL 7 (Proving the Incompatibility)

**Option A - From inside devcontainer (recommended):**

The devcontainer mounts the host's Docker socket, allowing you to run Docker commands:

```bash
./test-on-rhel7-simple.sh
```

**Option B - From host machine:**

You can also run the test from your host (outside the devcontainer):

```bash
./test-on-rhel7-simple.sh
```

Both scripts:

- Start a RHEL 7 (CentOS 7) container
- Attempt to run both binaries
- Show the glibc version error
- Clean up automatically

Expected result: Both binaries will **fail** with an error like:

```text
./app-gcc-ld: /lib64/libc.so.6: version `GLIBC_2.XX' not found
```

This proves that binaries built on RHEL 9 with default settings are incompatible with RHEL 7.

**Note on Docker-in-Docker:**
The devcontainer configuration mounts `/var/run/docker.sock` from the host, allowing Docker commands to run inside the container. This means containers started from within the devcontainer actually run on the host Docker daemon (sibling containers, not nested).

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
