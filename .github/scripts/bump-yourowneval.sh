#!/usr/bin/env bash
# Moves Formula/yourowneval.rb to the latest release of soulesidibe/yourowneval when that release
# is newer.
#
# Each release has its own formula, made by dist. This script downloads that formula, the
# release's sha256.sum and the four Homebrew archives. It checks each archive against sha256.sum,
# against its url and sha256 lines in the formula, and against its build provenance attestation
# from the release workflow. Then it commits the formula.
#
# Needs gh with GH_TOKEN set, git, curl and ruby. DRY_RUN=1 replaces the formula but does not
# commit or push.
set -euo pipefail

REPO="soulesidibe/yourowneval"
SIGNER_WORKFLOW="$REPO/.github/workflows/release.yml"
FORMULA="${FORMULA:-Formula/yourowneval.rb}"
TARGETS="aarch64-apple-darwin x86_64-apple-darwin aarch64-unknown-linux-gnu x86_64-unknown-linux-gnu"
SEMVER='^[0-9]+\.[0-9]+\.[0-9]+$'

die() {
  echo "bump-yourowneval: $*" >&2
  exit 1
}

say() {
  echo "bump-yourowneval: $*"
}

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

# Exit status 0 when version $1 is greater than version $2, both MAJOR.MINOR.PATCH.
version_gt() {
  local a1 a2 a3 b1 b2 b3
  IFS=. read -r a1 a2 a3 <<<"$1"
  IFS=. read -r b1 b2 b3 <<<"$2"
  ((10#$a1 != 10#$b1)) && { ((10#$a1 > 10#$b1)); return; }
  ((10#$a2 != 10#$b2)) && { ((10#$a2 > 10#$b2)); return; }
  ((10#$a3 > 10#$b3))
}

# Checks $1 against its attestation. The tap's GITHUB_TOKEN may not read another
# repository's attestations, so on failure the bundle is fetched from the public API
# without a token and checked against the same signer.
verify_attestation() {
  local file="$1" digest="$2" bundle
  local flags=(--repo "$REPO" --signer-workflow "$SIGNER_WORKFLOW" --deny-self-hosted-runners)
  if gh attestation verify "$file" "${flags[@]}" >/dev/null 2>"$tmp/attest.err"; then
    say "$(basename "$file") attestation checked"
    return
  fi
  say "gh attestation verify failed for $(basename "$file"), trying the public bundle: $(head -c 300 "$tmp/attest.err")"
  bundle="$tmp/$(basename "$file").jsonl"
  # shellcheck disable=SC2016 # the single quoted text is Ruby, not shell
  curl -fsSL --retry 2 -H "Accept: application/vnd.github+json" \
    "https://api.github.com/repos/$REPO/attestations/sha256:$digest" |
    ruby -rjson -e 'JSON.parse($stdin.read).fetch("attestations").each { |a| puts JSON.generate(a.fetch("bundle")) }' \
      >"$bundle" || die "could not fetch the attestation bundle of $(basename "$file")"
  [ -s "$bundle" ] || die "no attestation found for $(basename "$file")"
  gh attestation verify "$file" "${flags[@]}" --bundle "$bundle" >/dev/null ||
    die "$(basename "$file") does not match an attestation of $SIGNER_WORKFLOW"
  say "$(basename "$file") attestation checked from the public bundle"
}

[ -f "$FORMULA" ] || die "$FORMULA not found"

tag="$(gh api "repos/$REPO/releases/latest" --jq .tag_name)"
latest="${tag#v}"
[ "$tag" = "v$latest" ] && [[ "$latest" =~ $SEMVER ]] || die "latest release tag '$tag' is not vMAJOR.MINOR.PATCH"

current="$(sed -n 's/^  version "\(.*\)"$/\1/p' "$FORMULA")"
[[ "$current" =~ $SEMVER ]] || die "formula version '$current' is not MAJOR.MINOR.PATCH"

if ! version_gt "$latest" "$current"; then
  say "formula is at $current, latest release is $latest, nothing to do"
  exit 0
fi
say "moving the formula from $current to $latest"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

gh release download "$tag" --repo "$REPO" --dir "$tmp" --pattern sha256.sum --pattern yourowneval.rb ||
  die "release $tag has no sha256.sum or no yourowneval.rb"
new="$tmp/yourowneval.rb"
ruby -c "$new" >/dev/null || die "the new formula is not valid Ruby"
grep -qx "  version \"$latest\"" "$new" || die "the new formula does not have version $latest"
[ "$(grep -cE '^[[:space:]]*url ' "$new")" = 4 ] || die "the new formula does not have four urls"
[ "$(grep -cE '^[[:space:]]*sha256 ' "$new")" = 4 ] || die "the new formula does not have four sha256 values"

# The formula is Ruby that runs on the computer of the user. Apart from the version, the urls and
# the sha256 values, it must be the formula of the tap. Any other change needs a person.
plain() {
  sed -E -e 's/^  version ".*"$/  version/' -e 's/^([[:space:]]*)(url|sha256) ".*"$/\1\2/' "$1"
}
if ! diff <(plain "$FORMULA") <(plain "$new"); then
  die "the new formula has other changes than its version, urls and sha256 values: check it and commit it by hand"
fi

for target in $TARGETS; do
  asset="yourowneval-$target.tar.xz"
  gh release download "$tag" --repo "$REPO" --dir "$tmp" --pattern "$asset" || die "release $tag has no $asset"
  expected="$(awk -v f="$asset" '$2 == f || $2 == "*" f {print $1}' "$tmp/sha256.sum")"
  [[ "$expected" =~ ^[0-9a-f]{64}$ ]] || die "sha256.sum of $tag has no single SHA-256 for $asset"
  actual="$(sha256_of "$tmp/$asset")"
  [ "$actual" = "$expected" ] || die "$asset does not match sha256.sum: expected $expected, got $actual"
  url="https://github.com/$REPO/releases/download/$tag/$asset"
  [ "$(grep -A1 -F "url \"$url\"" "$new" | grep -cF "sha256 \"$actual\"")" = 1 ] ||
    die "the new formula does not have the url and the sha256 of $asset"
  say "$asset matches sha256.sum and the formula"
  verify_attestation "$tmp/$asset" "$actual"
done

cp "$new" "$FORMULA"
git --no-pager diff -- "$FORMULA"

if [ "${DRY_RUN:-0}" = 1 ]; then
  say "DRY_RUN=1, not committing"
  exit 0
fi

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git add -- "$FORMULA"
git diff --cached --quiet && die "the new formula changed nothing"
git commit -m "yourowneval $latest"
git push origin HEAD:main
say "committed yourowneval $latest"
