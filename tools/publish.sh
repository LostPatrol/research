#!/usr/bin/env bash
# Publish the current main snapshot with a verified FreeTSA receipt attached before locking.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
repo=LostPatrol/research
dry=false
if [[ ${1:-} == --check ]]; then dry=true; shift; fi
tag=${1:?Usage: tools/publish.sh [--check] TAG [NOTES]}
git check-ref-format "refs/tags/$tag"
[[ $tag != -* ]] || { echo 'Use a tag without a leading hyphen.' >&2; exit 1; }
if [[ -n $(git status --porcelain) ]]; then
    echo "Commit or move uncommitted files before publishing." >&2
    exit 1
fi
commit=$(git rev-parse HEAD)
if [[ $(gh api "repos/$repo/commits/main" --jq .sha) != "$commit" ]]; then
    echo "HEAD differs from the published main branch." >&2
    exit 1
fi
if [[ $(gh api "repos/$repo/immutable-releases" --jq .enabled) != true ]]; then
    echo "Enable immutable releases before publishing." >&2
    exit 1
fi
existing=$(git ls-remote --refs "https://github.com/$repo.git" "refs/tags/$tag")
if [[ -n $existing ]]; then
    echo "This tag already exists. Choose a new version." >&2
    exit 1
fi
proof=$(mktemp -d)
trap 'rm -rf -- "$proof"' EXIT
tools/timestamp.sh "$commit" "$proof"
sha256sum --check --quiet "$proof/SHA256SUMS"
if [[ $dry == true ]]; then
    echo "Verified $commit. No tag or release created."
    exit 0
fi
gh release create "$tag" "$proof/SHA256SUMS" "$proof/timestamp.tsr" \
    --repo "$repo" --target "$commit" --title "$tag" --notes "${2:-Research snapshot $commit}"
