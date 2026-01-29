# RHEL 9 build environment for static linking
FROM redhat/ubi9:latest

# Install development tools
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
    glibc-static \
    libstdc++-static \
    && dnf clean all

# Create a non-root user
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=$USER_UID

RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    && dnf install -y sudo \
    && echo $USERNAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME

# Add shell alias for ll
RUN echo "alias ll='ls -al --color=auto'" >> /home/$USERNAME/.bashrc

USER $USERNAME
WORKDIR /workspace
