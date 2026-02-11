# syntax=docker/dockerfile:1
#
# RISC-V GNU Compiler Toolchain — multi-arch Docker image
#
# Builds both Newlib (bare-metal) and Linux (glibc) toolchains with multilib
# and QEMU system emulation support.
#
# Usage:
#   docker buildx build --platform linux/amd64,linux/arm64 -t riscv-toolchain .
#   docker buildx build --build-arg JOBS=4 -t riscv-toolchain .
#   docker buildx build --build-arg TOOLCHAIN_REF=2024.04.12 -t riscv-toolchain .

# ── Build arguments ──────────────────────────────────────────────────────────

ARG RISCV_PREFIX=/opt/riscv
ARG TOOLCHAIN_REPO=https://github.com/riscv/riscv-gnu-toolchain
ARG TOOLCHAIN_REF=

# ── Stage 1: Builder ─────────────────────────────────────────────────────────

FROM ubuntu:24.04 AS builder

ARG JOBS
ARG RISCV_PREFIX
ARG TOOLCHAIN_REPO
ARG TOOLCHAIN_REF

RUN apt-get update && apt-get install -y --no-install-recommends \
    autoconf \
    automake \
    autotools-dev \
    bc \
    bison \
    build-essential \
    cmake \
    curl \
    flex \
    gawk \
    git \
    gperf \
    libexpat-dev \
    libglib2.0-dev \
    libgmp-dev \
    libmpc-dev \
    libmpfr-dev \
    libncurses-dev \
    libpixman-1-dev \
    libslirp-dev \
    libtool \
    ninja-build \
    patchutils \
    python3 \
    python3-pip \
    python3-tomli \
    texinfo \
    zlib1g-dev \
  && rm -rf /var/lib/apt/lists/*

# Clone, configure, build both toolchains, then remove source tree — all in a
# single RUN so the ~7 GB clone does not persist as a Docker layer.
RUN set -eux; \
    cd /tmp; \
    if [ -n "${TOOLCHAIN_REF}" ]; then \
      git clone --depth=1 --branch "${TOOLCHAIN_REF}" "${TOOLCHAIN_REPO}" riscv-gnu-toolchain; \
    else \
      git clone --depth=1 "${TOOLCHAIN_REPO}" riscv-gnu-toolchain; \
    fi; \
    cd riscv-gnu-toolchain; \
    ./configure \
      --prefix="${RISCV_PREFIX}" \
      --enable-multilib \
      --enable-qemu-system \
      --enable-strip; \
    make -j"${JOBS:-$(nproc)}"; \
    make -j"${JOBS:-$(nproc)}" linux; \
    make -j"${JOBS:-$(nproc)}" build-sim SIM=qemu; \
    rm -rf /tmp/riscv-gnu-toolchain

# ── Stage 2: Runtime ─────────────────────────────────────────────────────────

FROM ubuntu:24.04

ARG RISCV_PREFIX

# Runtime shared libraries only — no -dev packages.
#   GCC/binutils : libgmp10 libmpfr6 libmpc3 zlib1g
#   QEMU         : libglib2.0-0t64 libslirp0 libpixman-1-0 libzstd1
#   GDB          : libexpat1 libncursesw6 libtinfo6 python3
RUN apt-get update && apt-get install -y --no-install-recommends \
    libexpat1 \
    libglib2.0-0t64 \
    libgmp10 \
    libmpc3 \
    libmpfr6 \
    libncursesw6 \
    libpixman-1-0 \
    libslirp0 \
    libtinfo6 \
    libzstd1 \
    python3 \
    zlib1g \
  && rm -rf /var/lib/apt/lists/*

COPY --from=builder ${RISCV_PREFIX} ${RISCV_PREFIX}

ENV PATH="${RISCV_PREFIX}/bin:${PATH}"

WORKDIR /work
