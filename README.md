# Colibri with CUDA

Prebuilt Colibri binaries with CUDA support. Colibri's own repo
([JustVugg/colibri](https://github.com/JustVugg/colibri)) does not publish Linux
CUDA builds, so this repo builds one for you from each upstream release.

This is a fork of [ai-dock/llama.cpp-cuda](https://github.com/ai-dock/llama.cpp-cuda).
That project's README describes the original llama.cpp build. This workflow
builds Colibri instead, and this file is the accurate one.

## What gets built

CUDA-enabled engine binaries from the upstream `c/` directory:

`colibri`, `olmoe`, `qwen36`, `qwen38`, `qwenimage`, `laya`, `gliner_decide`,
`deepseek_v41`, `mimo`, `inkling`, `glm53`, `kimi_k3`, `deepseek_v4`.

The `coli` launcher is included too. The engines need `libcudart.so.12` at
load time, so that shared library is bundled in the tarball.

Tarball layout:

```
cuda-12.8/
  colibri qwen36 qwen38 glm53 ...   # engine binaries
  *.run                              # wrappers, only needed outside this layout
  coli                               # helper tool, a Python launcher
  lib/
    libcudart.so.12                  # CUDA 12.8 runtime, taken from the build container
  backend_cuda*.o                    # CUDA fatbin objects
  ...                                # upstream Python control plane and tools
```

## GPU support

Built with `CUDA_ARCH=portable`, which emits SASS for:

| Compute capability | Cards |
|---|---|
| 8.0 | A100 |
| 8.6 | RTX 3000 series |
| 8.9 | RTX 4000 series, L4, L40 |
| 9.0 | H100, H200, GH200 |
| 12.0 | RTX 5000 series, RTX Pro |

Plus a `compute_120` PTX payload, so cards newer than the table still JIT to
native code on first run.

Two older generations are deliberately missing. sm_75 (Turing) is not in the
portable list because Colibri's `c/Makefile` starts at sm_80. sm_100 (B200) is
missing because the list does not include it either, even though 12.8 can
target it. If you need either, edit `CUDA_GENCODE` in `c/Makefile` and build it
yourself, or pass your own `CUDA_ARCH`.

A toolkit of 12.9 or newer adds sm_121 (GB10 Spark), because sm_121 cannot be
compiled with 12.8.

## Requirements

- NVIDIA GPU, compute capability 8.0 or newer
- NVIDIA driver 570.15 or newer, for CUDA 12.8
- Linux x86-64
- No CUDA toolkit. The one shared library the binary needs is in the tarball.

## Usage

Grab the tarball from the releases page:

```bash
tar -xzf colibri-v2.4.0-cuda-12.8-amd64.tar.gz
cd cuda-12.8

./qwen38 --help
./glm53 --help
./coli info
```

That is the whole setup. Each engine binary has RUNPATH rewritten to
`$ORIGIN/lib`, so it finds the bundled `libcudart.so.12` on its own. No
wrapper, no `LD_LIBRARY_PATH`, no `CUDA_HOME`.

The `.run` files are only for the case where you move a binary out of this
layout. `qwen38.run` (and the other `*.run` wrappers) sets `LD_LIBRARY_PATH`
to the `lib/` next to it and also exports `CUDA_HOME`. If you have CUDA
installed system-wide and want that instead, a wrapper respects an existing
`LD_LIBRARY_PATH` and appends the bundle to it.

If you would rather use your own runtime, delete `lib/` and let the system one
serve. If you get an error like

```
error while loading shared libraries: libcudart.so.12: cannot open shared object file
```

then the binary is no longer next to its `lib/`, and the `.run` wrapper is what
you want.

## Host architectures

Only `-amd64` (x86-64) is published. The arm64 matrix entry is commented out, so
there is no arm64 tarball to download.

## How the build runs

Daily at 06:17 UTC, and on demand from the Actions tab. The workflow polls
`JustVugg/colibri` for the latest release tag, skips when that tag is already
published here, and otherwise builds it, uploads the tarball, and publishes a
GitHub release under the same upstream tag.

Force a rebuild of an already-built tag with the `force_build` input.

## Verify what you downloaded

The tarball is small because Colibri links statically, not because something is
missing. To confirm the CUDA kernels are really in there:

```bash
# the CUDA fatbin section must exist
readelf -S backend_cuda.o | grep nv_fatbin

# list the architectures it was compiled for
strings backend_cuda.o | grep -oE 'sm_[0-9]{2}' | sort -u
```

If that second command prints only `sm_52`, you have a build from before the
portable-arch fix, and it will fault on the first kernel dispatch. See
[PR #1](https://github.com/michauMiau/colibri-cuda-build/pull/1).

To confirm the bundled runtime is wired up rather than just present:

```bash
# must print $ORIGIN/lib
readelf -d qwen38 | grep RUNPATH

# must not error
./qwen38 --help
./glm53 --help

# and it must stop working if you take the library away, otherwise the
# binary was reading some other copy and the bundle is not what runs it
mv lib/libcudart.so.12 /tmp/ && ./qwen38 --help; mv /tmp/libcudart.so.12 lib/
```

That last command is expected to fail with `cannot open shared object file`.
If it succeeds, the binary is picking up a system CUDA you did not intend to
depend on.

## Build it yourself

```bash
git clone https://github.com/JustVugg/colibri.git
cd colibri/c
CUDA=1 CUDA_ARCH=portable make colibri olmoe qwen36 qwen38 qwenimage laya gliner_decide deepseek_v41 mimo inkling glm53 kimi_k3 deepseek-v4
```

## License

Colibri's license, plus the upstream ai-dock/llama.cpp-cuda license. See
[LICENSE](LICENSE).
