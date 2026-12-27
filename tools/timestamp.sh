#!/usr/bin/env bash
# Create a verified RFC 3161 receipt for a Git snapshot. Only a digest leaves the machine.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
ref=${1:?Usage: tools/timestamp.sh REF OUTPUT_DIRECTORY}
out=${2:?Missing output directory}
commit=$(git rev-parse --verify --end-of-options "$ref^{commit}")
mkdir -p "$out"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
manifest="$work/SHA256SUMS"
{
    printf '# https://github.com/LostPatrol/research\n# ref %s\n# commit %s\n' "$ref" "$commit"
    git ls-tree -rz --name-only "$commit" | while IFS= read -r -d '' file; do
        if [[ $file == *$'\n'* || $file == *\\* ]]; then
            echo "Unsupported path: $file" >&2
            exit 1
        fi
        digest=$(git cat-file blob "$commit:$file" | sha256sum)
        printf '%s  %s\n' "${digest%% *}" "$file"
    done
} > "$manifest"

# A retry may check an existing receipt but must never replace its timestamp.
if [[ -e $out/timestamp.tsr || -e $out/SHA256SUMS ]]; then
    cmp "$manifest" "$out/SHA256SUMS"
    openssl ts -verify -CAfile tools/freetsa.pem -data "$manifest" -in "$out/timestamp.tsr"
    exit 0
fi
openssl ts -query -data "$manifest" -sha256 -cert -out "$work/query.tsq"
curl --fail --silent --show-error --max-time 60 --retry 3 --retry-delay 4 \
    -H 'Content-Type: application/timestamp-query' --data-binary @"$work/query.tsq" \
    https://freetsa.org/tsr -o "$work/timestamp.tsr"
openssl ts -verify -CAfile tools/freetsa.pem -queryfile "$work/query.tsq" -in "$work/timestamp.tsr"
openssl ts -verify -CAfile tools/freetsa.pem -data "$manifest" -in "$work/timestamp.tsr"
cp "$manifest" "$work/timestamp.tsr" "$out/"
