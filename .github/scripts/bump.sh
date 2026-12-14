#!/usr/bin/env bash
# Moves Formula/loop.rb to the latest release of soulesidibe/Loop when that release is newer.
#
# Reads the latest release (not a draft, not a prerelease), downloads its SHA256SUMS and the
# four platform archives, checks each archive against its line in SHA256SUMS and against its
# build provenance attestation from Loop's release workflow, then rewrites the four url and
# sha256 lines and commits. A release without all four platform archives is refused.
#
# Needs gh with GH_TOKEN set, git, curl and ruby. DRY_RUN=1 rewrites the formula but does
# not commit or push.
set -euo pipefail

REPO="soulesidibe/Loop"
SIGNER_WORKFLOW="soulesidibe/Loop/.github/workflows/release.yml"
FORMULA="${FORMULA:-Formula/loop.rb}"
PLATFORMS="macos-arm64 macos-x64 linux-arm64 linux-x64"
SEMVER='^[0-9]+\.[0-9]+\.[0-9]+$'

die() {
  echo "bump: $*" >&2
  exit 1
}

say() {
  echo "bump: $*"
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
# without a token and checked offline against the same signer.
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

latest="$(gh api "repos/$REPO/releases/latest" --jq .tag_name)"
[[ "$latest" =~ $SEMVER ]] || die "latest release tag '$latest' is not MAJOR.MINOR.PATCH"

current="$(sed -n 's|.*/releases/download/\([^/]*\)/loop-.*|\1|p' "$FORMULA" | sort -u)"
[ "$(printf '%s\n' "$current" | wc -l | tr -d ' ')" = 1 ] || die "the formula's urls do not share one version: $current"
[[ "$current" =~ $SEMVER ]] || die "formula version '$current' is not MAJOR.MINOR.PATCH"

if ! version_gt "$latest" "$current"; then
  say "formula is at $current, latest release is $latest, nothing to do"
  exit 0
fi
say "moving the formula from $current to $latest"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

gh release download "$latest" --repo "$REPO" --dir "$tmp" --pattern SHA256SUMS ||
  die "release $latest has no SHA256SUMS"

# Each line of the rewrite: platform, new url, new sha256.
plan="$tmp/plan"
: >"$plan"
for platform in $PLATFORMS; do
  asset="loop-$latest-$platform.tar.gz"
  gh release download "$latest" --repo "$REPO" --dir "$tmp" --pattern "$asset" ||
    die "release $latest has no $asset"
  expected="$(awk -v f="$asset" '$2 == f || $2 == "*" f {print $1}' "$tmp/SHA256SUMS")"
  [ "$(printf '%s' "$expected" | grep -c '')" = 1 ] || die "SHA256SUMS of $latest has no single line for $asset"
  [[ "$expected" =~ ^[0-9a-f]{64}$ ]] || die "SHA256SUMS of $latest holds no SHA-256 for $asset"
  actual="$(sha256_of "$tmp/$asset")"
  [ "$actual" = "$expected" ] || die "$asset does not match SHA256SUMS: expected $expected, got $actual"
  say "$asset matches SHA256SUMS"
  verify_attestation "$tmp/$asset" "$actual"
  echo "$platform https://github.com/$REPO/releases/download/$latest/$asset $actual" >>"$plan"
done

# Rewrites each platform's url line and the sha256 line right after it.
awk -v plan="$plan" '
  BEGIN { while ((getline line < plan) > 0) { split(line, f, " "); url[f[1]] = f[2]; sha[f[1]] = f[3] } }
  pending != "" && /^[[:space:]]*sha256 "/ {
    sub(/"[^"]*"/, "\"" sha[pending] "\""); done[pending]++; pending = ""; print; next
  }
  /^[[:space:]]*url "https:\/\/github\.com\/soulesidibe\/Loop\/releases\/download\// {
    for (p in url) {
      if (index($0, "-" p ".tar.gz\"") > 0) { sub(/"[^"]*"/, "\"" url[p] "\""); pending = p; break }
    }
  }
  { print }
  END { for (p in url) if (done[p] != 1) { print "platform " p " rewritten " done[p] + 0 " times" > "/dev/stderr"; exit 1 } }
' "$FORMULA" >"$tmp/loop.rb" || die "could not rewrite $FORMULA"

while read -r platform new_url new_sha; do
  [ "$(grep -cF "url \"$new_url\"" "$tmp/loop.rb")" = 1 ] || die "$platform url not rewritten once"
  [ "$(grep -cF "sha256 \"$new_sha\"" "$tmp/loop.rb")" = 1 ] || die "$platform sha256 not rewritten once"
done <"$plan"
if grep -qF "/download/$current/" "$tmp/loop.rb"; then die "a url still names $current"; fi
ruby -c "$tmp/loop.rb" >/dev/null || die "the rewritten formula is not valid Ruby"

cp "$tmp/loop.rb" "$FORMULA"
git diff --quiet -- "$FORMULA" && die "the rewrite changed nothing in $FORMULA"
git --no-pager diff -- "$FORMULA"

if [ "${DRY_RUN:-0}" = 1 ]; then
  say "DRY_RUN=1, not committing"
  exit 0
fi

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git add -- "$FORMULA"
git commit -m "loop $latest"
git push origin HEAD:main
say "committed loop $latest"
