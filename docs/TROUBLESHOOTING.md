# Troubleshooting

## `error while loading shared libraries: libcudart.so.12`

Run the binary from the extracted `cuda-12.8/` directory, or use its `.run` wrapper (for example `./qwen38.run`).
The plain binaries expect `lib/libcudart.so.12` next to them (`$ORIGIN/lib` RUNPATH).

Quick check:

```bash
cd cuda-12.8
ls -l lib/libcudart.so.12
readelf -d qwen38 | grep RUNPATH
```

## `no CUDA-capable device is detected` / CUDA init fails

Check the driver and GPU:

```bash
nvidia-smi
```

This build targets CUDA 12.8 and needs an NVIDIA driver >= 570.15.

## `no kernel image is available for execution`

The fatbin does not contain a build for your GPU architecture.

Check what the binary contains:

```bash
strings backend_cuda.o | grep -oE 'sm_[0-9]{2}' | sort -u
```

Expected: `sm_80 sm_86 sm_89 sm_90 sm_120` (plus `compute_120` PTX for newer cards).

Not included: `sm_75` (Turing) and `sm_100` (B200 datacenter). Those need a custom build.

If only `deepseek_v4` fails, also check `backend_cuda_dsv4.o` (it has a separate CUDA build path).

## Permission denied

```bash
chmod +x qwen38 qwen38.run coli coli.run
```

## Wrong arch / `Exec format error`

This release is x86-64 Linux only (`*-amd64.tar.gz`). There is no arm64 build published.

## Build fails in GitHub Actions

Common causes:

- Upstream `JustVugg/colibri` tag/branch layout changed.
- CUDA base image tag removed or changed on Docker Hub.
- Upstream build requirements changed (new deps, changed Make target).

Check the failed job log:

```bash
gh run list -R michauMiau/colibri-cuda-build --limit 5
gh run view <run-id> -R michauMiau/colibri-cuda-build --log-failed
```

Manual rebuild of the current upstream release:

```bash
gh workflow run "Build Colibri with CUDA" -R michauMiau/colibri-cuda-build -f force_build=true
```
