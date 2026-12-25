#!/usr/bin/env bash
# Creates or updates the GitHub release for a Caddy version from dist/.
#
#   ./release.sh <version> <is latest: true|false>
#
# Set DRY_RUN=1 to only write release/ without touching GitHub.
set -euo pipefail
cd "$(dirname "$0")"

version="${1#v}"
latest="$2"
tag="v$version"
image="${IMAGE:-alexandzors/caddy}"

# Asset names are kept stable for anyone downloading them by URL.
rm -rf release
mkdir -p release
for variant in "" -l4; do
  cp "dist/linux_amd64/caddy$variant" "release/caddy$variant"
  cp "dist/linux_arm64/caddy$variant" "release/caddy_arm64$variant"
  cp "dist/darwin_arm64/caddy$variant" "release/caddy_darwin$variant"
  cp "dist/windows_amd64/caddy$variant.exe" "release/caddy$variant.exe"
done
(cd release && shasum -a 256 -- * >../checksums.tmp && mv ../checksums.tmp checksums.txt)

plugins="$(sed -e 's/#.*//' -e 's/[[:space:]]//g' -e 's/@.*//' -e '/^$/d' plugins.txt plugins-l4.txt)"
{
  echo "**[Caddy $tag release notes](https://github.com/caddyserver/caddy/releases/tag/$tag)**"
  echo
  # Drop the @ from mentions so contributors are not pinged from here.
  gh release view "$tag" --repo caddyserver/caddy --json body --jq .body \
    | tr -d '\r' | sed -E 's/@([a-zA-Z0-9_-]+)/\1/g'
  printf '\n---\n\n## Docker images\n\n'
  # shellcheck disable=SC2016 # literal Markdown backticks
  printf -- '- `docker pull %s:%s`\n' "$image" "$version" "$image" "$version-l4"
  printf '\n## Plugin versions\n\n| Module | Version |\n|---|---|\n'
  go version -m release/caddy-l4 | awk '$1 == "dep" { print $2, $3 }' \
    | while read -r module resolved; do
        while read -r plugin; do
          if [[ "$plugin/" == "$module/"* ]]; then
            echo "| $module | \`$resolved\` |"
            break
          fi
        done <<<"$plugins"
      done
} >release-notes.tmp
mv release-notes.tmp release/notes.md

if [[ -n "${DRY_RUN:-}" ]]; then
  echo "Dry run: wrote release/"
  exit 0
fi

assets=()
for file in release/*; do
  [[ "$file" == release/notes.md ]] || assets+=("$file")
done

if gh release view "$tag" >/dev/null 2>&1; then
  gh release edit "$tag" --title "Caddy $version" --notes-file release/notes.md
  gh release upload "$tag" --clobber "${assets[@]}"
else
  gh release create "$tag" --title "Caddy $version" --notes-file release/notes.md \
    --target "$GITHUB_SHA" --latest="$latest" "${assets[@]}"
fi
