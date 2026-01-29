# Building C++ for RHEL 7 from Modern Systems

This project demonstrates how to build C++ applications on modern Linux (RHEL 9) that run on RHEL 7.

## The Problem

When you build a C++ binary on RHEL 9 using default settings, it will **not run on RHEL 7** due to library incompatibility:

- RHEL 9 uses glibc 2.34+ and libstdc++ from GCC 11+
- RHEL 7 uses glibc 2.17 and libstdc++ from GCC 4.8.5
- Binaries built on RHEL 9 reference newer symbols that don't exist on RHEL 7

## The Solution: Static Linking

Static linking embeds the required libraries directly into the binary, removing runtime dependencies on system libraries.

### Trade-offs

| Approach | Binary Size | Portability | Security Updates |
|----------|-------------|-------------|------------------|
| Dynamic (default) | Small (~20KB) | Fails on older systems | Automatic |
| Fully static | Large (~2-3MB) | Works everywhere | Requires rebuild |
| Partial static | Medium (~1-2MB) | Depends on glibc version | Mixed |

### Why Not Cross-Compilation?

Cross-compilation using a sysroot (copying RHEL 7 libraries and using `--sysroot`) is fragile. The host compiler's runtime libraries (`libgcc`) may have hard dependencies on modern glibc features (like `_dl_find_object` added in glibc 2.35). When the host system updates, cross-compilation can silently break.

Static linking avoids this problem entirely.

## Project Structure

```text
.
├── .devcontainer/          # VS Code devcontainer (RHEL 9 build environment)
├── src/
│   └── main.cpp            # Sample C++ application
├── build-naive.sh          # Demonstrates the incompatibility problem
├── build-static.sh         # Static linking (recommended)
├── test-dynamic-on-rhel7.sh    # Test naive builds on RHEL 7
└── test-static-on-rhel7.sh     # Test static builds on RHEL 7
```

## Getting Started

### 1. Open in VS Code DevContainer

1. Open this folder in VS Code
2. Click "Reopen in Container"
3. VS Code will build the RHEL 9 development environment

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

### 3. Build with Static Linking

Inside the devcontainer:

```bash
./build-static.sh
```

This creates four binaries with different linking strategies:

- `app-gcc-ld-static` - Fully static with GCC
- `app-clang-lld-static` - Fully static with Clang/LLD
- `app-gcc-ld-partial` - Static C++ runtime, dynamic glibc
- `app-clang-lld-partial` - Static C++ runtime, dynamic glibc

Then on your host:

```bash
./test-static-on-rhel7.sh
```

Result: Fully static binaries work on RHEL 7.

## Static Linking Options

### Fully Static (`-static`)

```bash
g++ -static -o app src/main.cpp
```

- Embeds everything (glibc, libstdc++, libgcc)
- Maximum portability
- Largest binary size
- NSS functions (DNS, user lookup) may not work correctly

### Partial Static (`-static-libstdc++ -static-libgcc`)

```bash
g++ -static-libstdc++ -static-libgcc -o app src/main.cpp
```

- Embeds C++ runtime only
- Still depends on system glibc
- Smaller than fully static
- NSS functions work normally

## Requirements

- Docker
- VS Code with Dev Containers extension

## Limitations

- Fully static binaries cannot use [NSS (Name Service Switch)](https://www.gnu.org/software/libc/manual/html_node/Name-Service-Switch.html) correctly—DNS resolution and user lookups may fail in some environments
- Partial static linking (`-static-libgcc`) can cause issues when [loading shared libraries that throw exceptions](https://gcc.gnu.org/onlinedocs/gcc/Link-Options.html#index-static-libgcc) (not a problem for fully static binaries)
- Binary size is significantly larger
- Security updates require rebuilding
