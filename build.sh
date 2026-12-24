#!/usr/bin/env bash
# Builds the standard and -l4 Caddy binaries with xcaddy. Used by CI and locally.
#
#   ./build.sh                                      # latest Caddy, this machine
#   CADDY_VERSION=2.11.9 GOOS=linux GOARCH=arm64 ./build.sh
#
# Output: dist/<os>_<arch>/caddy[-l4][.exe]
set -euo pipefail
cd "$(dirname "$0")"

GOOS="${GOOS:-$(go env GOOS)}"
GOARCH="${GOARCH:-$(go env GOARCH)}"
export GOOS GOARCH

version="${CADDY_VERSION:-latest}"
[[ "$version" == latest ]] || version="v${version#v}"

ext=""
[[ "$GOOS" != windows ]] || ext=".exe"

build() {
  local output="$PWD/dist/${GOOS}_${GOARCH}/$1${ext}"
  shift

  local args=() plugin
  while read -r plugin; do
    args+=(--with "$plugin")
  done < <(sed -e 's/#.*//' -e 's/[[:space:]]//g' -e '/^$/d' "$@")

  mkdir -p "$(dirname "$output")"
  echo "==> ${output#"$PWD"/} (caddy $version)"
  xcaddy build "$version" --output "$output" "${args[@]}"
}

build caddy plugins.txt
build caddy-l4 plugins.txt plugins-l4.txt
