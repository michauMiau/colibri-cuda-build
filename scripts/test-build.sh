#!/usr/bin/env bash
# Local smoke build of colibri + CUDA, mirroring the GitHub Actions workflow.
# Usage: ./scripts/test-build.sh [cuda_tag] [colibri_tag]
# Example: ./scripts/test-build.sh 12.8.1-cudnn-devel-ubuntu22.04 v2.4.0
set -euo pipefail

CUDA_TAG=${1:-"12.8.1-cudnn-devel-ubuntu22.04"}
COLIBRI_TAG=${2:-"latest"}

if [ "$COLIBRI_TAG" = "latest" ]; then
  COLIBRI_TAG=$(curl -fsSL https://api.github.com/repos/JustVugg/colibri/releases/latest | jq -r '.tag_name')
fi

echo "CUDA image: nvidia/cuda:${CUDA_TAG}"
echo "Colibri tag: ${COLIBRI_TAG}"
echo

rm -rf binaries
mkdir -p binaries/cuda-12.8

docker run --rm -v "$PWD:/workspace" "nvidia/cuda:${CUDA_TAG}" bash -lc "
  set -euo pipefail
  apt-get update -qq
  apt-get install -y --no-install-recommends git make build-essential libssl-dev ca-certificates
  cd /workspace
  git clone --depth 1 --branch '${COLIBRI_TAG}' https://github.com/JustVugg/colibri.git colibri
  cd colibri
  export LIBRARY_PATH=\"/usr/local/cuda/lib64/stubs\${LIBRARY_PATH:+:\$LIBRARY_PATH}\"
  ln -sf /usr/local/cuda/lib64/stubs/libcuda.so /usr/local/cuda/lib64/stubs/libcuda.so.1
  set -o pipefail
  CUDA=1 CUDA_ARCH=portable ARCH=x86-64-v2 make -C c qwen38 2>&1 | tee /tmp/build.log
  cd /workspace
  mkdir -p binaries/cuda-12.8
  rm -fr colibri/c/*.c colibri/c/*.h colibri/c/tests colibri/c/shaders colibri/c/*.cmd colibri/c/*.ps1 colibri/c/Makefile* colibri/c/*.cu colibri/c/*.mm colibri/c/.gitignore
  cp -r colibri/c/* binaries/cuda-12.8/
  mkdir -p /workspace/cuda-runtime
  cp -L /usr/local/cuda/lib64/libcudart.so.12.* /workspace/cuda-runtime/libcudart.so.12
  ls -lh binaries/cuda-12.8/
"

echo
echo "Built files are in binaries/cuda-12.8/"
echo "Note: to run qwen38 you also need the bundled libcudart next to it (see workflow's bundle step)."
