#!/usr/bin/env bash
set -euo pipefail

CHART="chart/sched-extender"
IMAGE="${IMAGE:-registry.site.internal:5000/sched-extender:1.0.0}"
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

mkdir -p "$OUT"
echo "==> helm package"
helm package "$CHART" -d "$OUT" >/dev/null

echo "==> docker build"
docker build -t "$IMAGE" -f Dockerfile . >/dev/null

echo "==> docker save"
docker save "$IMAGE" -o "$OUT/sched-extender-image.tar"

echo "==> manifest"
( cd "$OUT" && sha256sum sched-extender-*.tgz sched-extender-image.tar > SHA256SUMS )

echo "==> tarball"
tar -C "$OUT" -czf "$BUNDLE" sched-extender-*.tgz sched-extender-image.tar SHA256SUMS
echo "built $BUNDLE"
sha256sum "$BUNDLE"
