#!/usr/bin/env bash
set -euo pipefail

CHART="chart/sched-extender"
IMAGE="${IMAGE:-registry.site.internal:5000/sched-extender:1.0.0}"
PLATFORM="${PLATFORM:-linux/arm64}"
OUT="dist"
BUNDLE="$OUT/bundle.tar.gz"

if [[ "${1:-}" == "verify" ]]; then
  [[ -f "$BUNDLE" ]] || { echo "no bundle at $BUNDLE"; exit 1; }
  TMP="$(mktemp -d)"
  tar -C "$TMP" -xzf "$BUNDLE"
  ( cd "$TMP" && sha256sum -c SHA256SUMS )
  echo "verified OK"
  exit 0
fi

rm -rf "$OUT"
mkdir -p "$OUT"
echo "==> helm package"
helm package "$CHART" -d "$OUT" >/dev/null

echo "==> docker build ($PLATFORM, single-platform, no attestation)"
docker build \
  --platform "$PLATFORM" \
  --provenance=false \
  --sbom=false \
  -t "$IMAGE" \
  -f Dockerfile . >/dev/null

echo "==> docker save"
docker save "$IMAGE" -o "$OUT/sched-extender-image.tar"

echo "==> manifest"
( cd "$OUT" && sha256sum sched-extender-*.tgz sched-extender-image.tar > SHA256SUMS )

echo "==> tarball"
( cd "$OUT" && tar -czf bundle.tar.gz sched-extender-*.tgz sched-extender-image.tar SHA256SUMS )

echo "built $BUNDLE"
sha256sum "$BUNDLE"
