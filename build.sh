#!/usr/bin/env bash
# Build the image (and optionally push it to ghcr.io).
# Usage: ./build.sh [branch] [--push] (default branch: dev). Override PHP_VERSION / PHP_MIN_VERSION / IMAGE via env.
# --push builds linux/amd64 + linux/arm64 like CI; needs `docker login ghcr.io` first.
set -euo pipefail

BRANCH="dev"
PUSH=""
for arg in "$@"; do
  case "$arg" in
    --push) PUSH=1 ;;
    *) BRANCH="$arg" ;;
  esac
done
WEBSERVER="${WEBSERVER:-nginx}"
IMAGE="${IMAGE:-ghcr.io/tchoupinax/docker-pixelfed}"
cd "$(dirname "$0")"

if [ -n "$PUSH" ]; then
  OUTPUT=(--platform linux/amd64,linux/arm64 --push)
else
  OUTPUT=(--load)
fi

docker buildx build \
  --build-arg BRANCH="$BRANCH" \
  --build-arg PHP_VERSION="${PHP_VERSION:-8.6}" \
  --build-arg PHP_MIN_VERSION="${PHP_MIN_VERSION:-8.6.1}" \
  -f "Dockerfile.$WEBSERVER" \
  -t "$IMAGE:$BRANCH-$WEBSERVER" \
  "${OUTPUT[@]}" \
  .
