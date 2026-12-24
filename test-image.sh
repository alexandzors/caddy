#!/usr/bin/env bash
# Smoke-tests a built image.
#
#   ./test-image.sh <image> <caddy version> <plugin list>...
set -euo pipefail
cd "$(dirname "$0")"

image="$1"
version="v${2#v}"
shift 2

run() { docker run --rm "$image" "$@"; }
fail() { echo "FAIL: $*" >&2; exit 1; }

actual="$(run caddy version | cut -d' ' -f1)"
[[ "$actual" == "$version" ]] || fail "expected caddy $version, got $actual"

# The base image must match the image's architecture, not the build host's.
arch="$(docker image inspect --format '{{.Architecture}}' "$image")"
apk_arch="$(run cat /etc/apk/arch)"
case "$arch/$apk_arch" in
  amd64/x86_64 | arm64/aarch64) ;;
  *) fail "image is $arch but its Alpine base is $apk_arch" ;;
esac

modules="$(run caddy build-info | awk '$1 == "dep" { print $2 }')"
while read -r plugin; do
  path="${plugin%@*}"
  found=""
  while read -r module; do
    if [[ "$path/" == "$module/"* ]]; then found=1; break; fi
  done <<<"$modules"
  [[ -n "$found" ]] || fail "missing plugin $path"
done < <(sed -e 's/#.*//' -e 's/[[:space:]]//g' -e '/^$/d' "$@")

run caddy validate --config /etc/caddy/Caddyfile >/dev/null 2>&1 \
  || fail "default Caddyfile does not validate"

echo "OK: $image ($version, $arch)"
