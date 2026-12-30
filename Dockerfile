FROM debian:bookworm-slim

ARG ZIG_VERSION=0.17.1
ARG TARGETARCH

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    xz-utils \
    build-essential \
    binutils \
    grub-common \
    grub-pc-bin \
    xorriso \
    mtools \
    qemu-system-x86 \
    gdb-multiarch \
    && rm -rf /var/lib/apt/lists/*

RUN case "${TARGETARCH:-amd64}" in \
        arm64) ZARCH=aarch64 ;; \
        *)     ZARCH=x86_64 ;; \
    esac \
    && curl -fsSL "https://ziglang.org/download/${ZIG_VERSION}/zig-${ZARCH}-linux-${ZIG_VERSION}.tar.xz" \
       | tar -xJ -C /opt \
    && ln -s "/opt/zig-${ZARCH}-linux-${ZIG_VERSION}/zig" /usr/local/bin/zig

WORKDIR /root/env

CMD ["bash"]
