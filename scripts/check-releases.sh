#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}colibri-cuda-build release check${NC}"
echo "=================================="
echo

UPSTREAM=$(curl -fsSL https://api.github.com/repos/JustVugg/colibri/releases/latest)
UPSTREAM_TAG=$(printf '%s' "$UPSTREAM" | jq -r '.tag_name')
UPSTREAM_DATE=$(printf '%s' "$UPSTREAM" | jq -r '.published_at')

echo -e "Upstream (JustVugg/colibri): ${GREEN}${UPSTREAM_TAG}${NC}  (${UPSTREAM_DATE})"

OUR_TAG=$(curl -fsSL https://api.github.com/repos/michauMiau/colibri-cuda-build/releases/latest | jq -r '.tag_name // "none"' 2>/dev/null || echo "none")
echo -e "Built (michauMiau/colibri-cuda-build): ${GREEN}${OUR_TAG}${NC}"
echo

if [ "$UPSTREAM_TAG" = "$OUR_TAG" ]; then
  echo -e "${GREEN}Up to date.${NC}"
else
  echo -e "${YELLOW}Update available or build missing.${NC}"
  echo "A scheduled/manual GitHub Actions run will build ${UPSTREAM_TAG}."
fi

echo
echo "Upstream: https://github.com/JustVugg/colibri/releases/tag/${UPSTREAM_TAG}"
echo "Builds:   https://github.com/michauMiau/colibri-cuda-build/releases"
