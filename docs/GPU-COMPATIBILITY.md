# GPU Compatibility

## Supported by this build

Built with `CUDA_ARCH=portable` (see `JustVugg/colibri` `c/Makefile`).

| Compute capability | Examples | Status |
|---|---|---|
| 8.0 | A100 | SASS |
| 8.6 | RTX 3050/3060/3070/3080/3090, A2000/A4000/A5000/A6000 | SASS |
| 8.9 | RTX 4050/4060/4070/4080/4090, L4, L40/L40S | SASS |
| 9.0 | H100/H200/GH200 | SASS |
| 12.0 | RTX 5000 / RTX PRO Blackwell | SASS |
| >12.0 (future, same major PTX path) | newer Blackwell-family cards supported by CUDA 12.8 PTX JIT | PTX fallback (`compute_120`) |

## Not included

| Compute capability | Examples | Why |
|---|---|---|
| 7.5 | RTX 2060/2070/2080, T4, GTX 16xx | not in Colibri's portable arch list (starts at sm_80) |
| 10.0 | B100/B200/GB200 | not in the current portable list |
| <7.5 | older GPUs | not supported |

Need one of those? Build from source with a custom `CUDA_ARCH` / gencode list.

## Driver

- CUDA 12.8 runtime: NVIDIA driver **570.15+** (Linux)

Check:

```bash
nvidia-smi --query-gpu=name,compute_cap,driver_version --format=csv
```

## Verify the artifact

```bash
strings backend_cuda.o | grep -oE 'sm_[0-9]{2}' | sort -u
readelf -d qwen38 | grep RUNPATH
```

Expected archs: `sm_80 sm_86 sm_89 sm_90 sm_120`.
Expected RUNPATH: `$ORIGIN/lib`.
