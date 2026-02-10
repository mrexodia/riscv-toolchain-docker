# RISC-V GNU Toolchain Docker Image

Multi-arch Docker image (`linux/amd64`, `linux/arm64`) containing the [RISC-V GNU Compiler Toolchain](https://github.com/riscv/riscv-gnu-toolchain) with:

- **Newlib** (bare-metal) toolchain: `riscv64-unknown-elf-*`
- **Linux** (glibc) toolchain: `riscv64-unknown-linux-gnu-*`
- **Multilib** support for RV32/RV64 ISA variants
- **QEMU** system emulation: `qemu-system-riscv32`, `qemu-system-riscv64`
- **GDB** debugger

## Usage

### As a base image

```dockerfile
FROM ghcr.io/mrexodia/riscv-toolchain-docker/riscv-gnu-toolchain:latest

COPY src/ /work/src/
RUN riscv64-unknown-elf-gcc -march=rv32imac -mabi=ilp32 -o /work/firmware.elf /work/src/main.c
```

### As a Dev Container

This repository includes a [Dev Container](https://containers.dev/) configuration. Open it in VS Code or any editor that supports Dev Containers and you'll get a shell with the full toolchain on `PATH`.

To use it in your own project, copy `.devcontainer/devcontainer.json` or reference the image directly:

```json
{
  "name": "RISC-V",
  "image": "ghcr.io/mrexodia/riscv-toolchain-docker/riscv-gnu-toolchain:latest"
}
```

### Interactive

```bash
docker run --rm -it -v "$PWD":/work ghcr.io/mrexodia/riscv-toolchain-docker/riscv-gnu-toolchain:latest
```

## Get the latest toolchain version

```bash
TAG=$(./latest-tag.sh)
echo "$TAG"
```

## Build

Single-platform (native, fastest):

```bash
TAG=$(./latest-tag.sh)
REPO=ghcr.io/mrexodia/riscv-toolchain-docker/riscv-gnu-toolchain
docker buildx build \
  --build-arg TOOLCHAIN_REF="$TAG" \
  --build-arg JOBS=8 \
  -t "$REPO":"$TAG" -t "$REPO":latest .
```

Multi-arch:

```bash
TAG=$(./latest-tag.sh)
REPO=ghcr.io/mrexodia/riscv-toolchain-docker/riscv-gnu-toolchain
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  --build-arg TOOLCHAIN_REF="$TAG" \
  --build-arg JOBS=8 \
  -t "$REPO":"$TAG" -t "$REPO":latest .
```

> **Note:** Cross-architecture builds run under QEMU emulation and are significantly slower (~6 hours for amd64 on an ARM Mac vs ~28 minutes native). You may want to build each platform separately first to isolate failures, then combine.

### Build arguments

| Argument | Default | Description |
|----------|---------|-------------|
| `TOOLCHAIN_REF` | HEAD | Toolchain release tag (e.g. `2026.01.23`) |
| `JOBS` | `$(nproc)` | Make parallelism — reduce if RAM-constrained |
| `RISCV_PREFIX` | `/opt/riscv` | Install prefix inside the image |
| `TOOLCHAIN_REPO` | `https://github.com/riscv/riscv-gnu-toolchain` | Git repository URL (to use a fork) |

### Resource requirements

The GCC build is memory-intensive. With `JOBS=8`, expect ~16 GB RAM usage. If Docker runs out of memory, reduce `JOBS`.

## Verify

```bash
REPO=ghcr.io/mrexodia/riscv-toolchain-docker/riscv-gnu-toolchain
docker run --rm "$REPO":latest riscv64-unknown-elf-gcc --version
docker run --rm "$REPO":latest riscv64-unknown-linux-gnu-gcc --version
docker run --rm "$REPO":latest riscv64-unknown-elf-gcc --print-multi-lib
docker run --rm "$REPO":latest qemu-system-riscv64 --version
```

## Push to GHCR

```bash
REPO=ghcr.io/mrexodia/riscv-toolchain-docker/riscv-gnu-toolchain
docker push "$REPO":"$(./latest-tag.sh)"
docker push "$REPO":latest
```
