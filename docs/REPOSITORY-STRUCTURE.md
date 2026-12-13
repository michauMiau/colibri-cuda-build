# Repository Structure

```
colibri-cuda-build/
├── .github/
│   ├── ISSUE_TEMPLATE/
│   │   ├── bug_report.md
│   │   └── feature_request.md
│   └── workflows/
│       └── build-cuda.yml      # daily check + build + release
├── docs/
│   ├── GPU-COMPATIBILITY.md
│   ├── QUICKSTART.md
│   ├── REPOSITORY-STRUCTURE.md
│   └── TROUBLESHOOTING.md
├── scripts/
│   ├── check-releases.sh       # compare upstream vs latest built release
│   ├── run-with-bundled-cuda.sh# wrapper template embedded into releases
│   └── test-build.sh           # local Docker build smoke test
├── CONTRIBUTING.md
├── LICENSE
└── README.md
```

## Workflow

`build-cuda.yml`:

1. `check-release` — fetches latest `JustVugg/colibri` release (authenticated GitHub API), resolves the tag to a commit, skips if the tag is already built (unless `force_build` is set).
2. `build` — builds all CUDA engine binaries in `nvidia/cuda:12.8.1-cudnn-devel-ubuntu22.04` with `CUDA=1 CUDA_ARCH=portable ARCH=x86-64-v2`, stages `libcudart.so.12`, rewrites RUNPATH to `$ORIGIN/lib` for every engine, verifies fatbins are not single-arch stubs, packages a tarball.
3. `release` — publishes the tarball as a GitHub release named after the upstream tag.

## Maintenance notes

- Keep `CUDA_ARCH=portable` (or an explicit multi-arch gencode list). A runner has no GPU; without this nvcc can emit a single default arch.
- Keep the RUNPATH rewrite and the `$ORIGIN/lib` check. Without it the binary depends on a system CUDA toolkit.
- Keep the fatbin smoke check (`sm_80..sm_120` present, no `sm_52`).
- Release tag = upstream Colibri tag. The workflow does not push commits to `main`.
