# Contributing

## Reporting build problems

Open an issue with:

- GPU model and compute capability (`nvidia-smi --query-gpu=name,compute_cap --format=csv`)
- NVIDIA driver version
- The release tag / tarball you downloaded
- Full command and full error output

For CUDA/driver compatibility, also check [docs/GPU-COMPATIBILITY.md](docs/GPU-COMPATIBILITY.md) and [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md).

## Local smoke build

Requires Docker and an NVIDIA-capable host is not required for compilation (the build uses stubs).

```bash
./scripts/test-build.sh
# or
./scripts/test-build.sh 12.8.1-cudnn-devel-ubuntu22.04 v2.4.0
```

## Workflow changes

Main build logic: `.github/workflows/build-cuda.yml`.

Before changing CUDA arch flags, keep these invariants:

- build must pass `CUDA_ARCH=portable` (or an explicit multi-arch list)
- resulting `backend_cuda.o` must contain real GPU arches, not only `sm_52`
- `qwen38` RUNPATH must be `$ORIGIN/lib`
- `lib/libcudart.so.12` must be bundled in the tarball

## Release process

Automated:

1. Daily scheduled check for new `JustVugg/colibri` release.
2. Build on native `ubuntu-latest` in `nvidia/cuda:12.8.1-cudnn-devel-ubuntu22.04`.
3. Publish `colibri-<tag>-cuda-12.8-amd64.tar.gz` as a GitHub release.

Manual:

- Actions -> "Build Colibri with CUDA" -> Run workflow
- set `force_build=true` to rebuild an existing tag

## Scope

This repo builds and packages Colibri binaries. Bugs in Colibri itself belong upstream: https://github.com/JustVugg/colibri/issues
