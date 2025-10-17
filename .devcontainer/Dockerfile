FROM redhat/ubi9:latest

# Install development tools and Docker CLI
RUN dnf install -y \
    gcc-c++ \
    clang \
    llvm \
    lld \
    make \
    cmake \
    git \
    gdb \
    file \
    binutils \
    docker \
    && dnf clean all

# Create a non-root user
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=$USER_UID

RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    && dnf install -y sudo \
    && echo $USERNAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME \
    && usermod -aG docker $USERNAME 2>/dev/null || true

USER $USERNAME
WORKDIR /workspace
