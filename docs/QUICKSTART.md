# Quick Start

## Requirements

- NVIDIA GPU, compute capability 8.0+
- NVIDIA driver 570.15+ (for CUDA 12.8)
- Linux x86-64

No CUDA toolkit needed. `libcudart.so.12` is bundled in the release tarball.

## Download

```bash
TAG=$(curl -fsSL https://api.github.com/repos/michauMiau/colibri-cuda-build/releases/latest | jq -r .tag_name)
wget "https://github.com/michauMiau/colibri-cuda-build/releases/download/${TAG}/colibri-${TAG}-cuda-12.8-amd64.tar.gz"
tar -xzf "colibri-${TAG}-cuda-12.8-amd64.tar.gz"
cd cuda-12.8
```

## Run

```bash
./qwen38 --help
./glm53 --help
./colibri --help
./coli info
```

Each engine binary has RUNPATH set to `$ORIGIN/lib`, so it finds the bundled CUDA runtime when run from the extracted directory.

If you move a binary out of that layout, use its wrapper:

```bash
./qwen38.run --help
```

## Verify the bundle

```bash
readelf -d qwen38 | grep RUNPATH
# should contain: $ORIGIN/lib

strings backend_cuda.o | grep -oE 'sm_[0-9]{2}' | sort -u
# should include: sm_80 sm_86 sm_89 sm_90 sm_120
```
