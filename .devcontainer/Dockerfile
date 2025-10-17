# Stage 1: Extract RHEL 7 sysroot
FROM centos:7 AS rhel7-sysroot

# CentOS 7 is EOL, update repos to vault.centos.org
RUN sed -i 's/mirrorlist/#mirrorlist/g' /etc/yum.repos.d/CentOS-* && \
    sed -i 's|#baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g' /etc/yum.repos.d/CentOS-*

# Install development packages to get headers and libraries
RUN yum install -y \
    glibc-devel \
    libstdc++-devel \
    && yum clean all

# Stage 2: Build environment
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

# Copy RHEL 7 sysroot from stage 1
COPY --from=rhel7-sysroot /lib64 /opt/rhel7-sysroot/lib64
COPY --from=rhel7-sysroot /usr/lib64 /opt/rhel7-sysroot/usr/lib64
COPY --from=rhel7-sysroot /usr/include /opt/rhel7-sysroot/usr/include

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
