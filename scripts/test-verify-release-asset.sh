#!/bin/sh
# Offline exercise of the committed-formula parser and checksum verifier.
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
scratch=$(mktemp -d "${TMPDIR:-/tmp}/xplanet-release-pin-test.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
trap 'exit 1' HUP INT TERM
cd "$scratch"
git init -q
git config user.name Fixture
git config user.email fixture@example.invalid
git config commit.gpgsign false
mkdir scripts
cp "$here/verify-release-asset.sh" scripts/
printf 'source fixture\n' > source
hash=$(shasum -a 256 < source)
hash=${hash%% *}
for name in xplanet xplanet2 xplanet2-cspice; do
    case "$name" in
        xplanet) url=https://github.com/blogabe/xplanet-legacy/releases/download/v1.6.2/xplanet-1.6.2.tar.gz; version=1.6.2 ;;
        *) url=https://github.com/blogabe/xplanet-renderer/releases/download/v2.0.2/xplanet-2.0.2-source.tar.gz; version=2.0.2 ;;
    esac
    printf '  url "%s"\n  version "%s"\n  sha256 "%s"\n' "$url" "$version" "$hash" > "$name.rb"
done
git add '*.rb'
git commit -qm fixture
base=$(git rev-parse HEAD)
verify() { sh scripts/verify-release-asset.sh "$@"; }
fail_if_ok()
{
    if "$@" >stdout 2>stderr; then
        printf 'Unexpected success: %s\n' "$*" >&2
        exit 1
    fi
}
verify "$base" source | grep -qx 'verified_source=local copy only'
verify --formula xplanet2 "$base" source | grep -qx 'formula=xplanet2'
verify --formula xplanet2-cspice "$base" source | grep -qx 'formula=xplanet2-cspice'
verify --paired-v2 "$base" source | grep -qx 'formula=paired-v2'
printf 'changed asset\n' > other
fail_if_ok verify --paired-v2 "$base" other
grep -q 'archive SHA-256 does not match' stderr
fail_if_ok verify --formula unknown "$base" source
fail_if_ok verify --paired-v2 HEAD source
printf '  sha256 "%s"\n' "$hash" >> xplanet2-cspice.rb
git add xplanet2-cspice.rb
git commit -qm duplicate
fail_if_ok verify --paired-v2 "$(git rev-parse HEAD)" source
grep -q 'exactly one SHA-256' stderr
git checkout "$base" -- xplanet2-cspice.rb
other=$(shasum -a 256 < other)
sed "s/$hash/${other%% *}/" xplanet2-cspice.rb > changed
mv changed xplanet2-cspice.rb
git add xplanet2-cspice.rb
git commit -qm disagree
fail_if_ok verify --paired-v2 "$(git rev-parse HEAD)" source
grep -q 'formulas pin different source archives' stderr
git checkout "$base" -- xplanet2-cspice.rb
sed 's|https://github.com/|https://example.invalid/|' xplanet2-cspice.rb > changed
mv changed xplanet2-cspice.rb
git add xplanet2-cspice.rb
git commit -qm 'invalid URL'
fail_if_ok verify --paired-v2 "$(git rev-parse HEAD)" source
grep -q 'URL is not its named release tarball' stderr
# The release cutover removes the variant while historical commits stay verifiable.
git rm -q xplanet2-cspice.rb
git commit -qm 'canonical formula only'
canonical=$(git rev-parse HEAD)
verify --formula xplanet2 "$canonical" source | grep -qx 'formula=xplanet2'
fail_if_ok verify --formula xplanet2-cspice "$canonical" source
grep -q 'no xplanet2-cspice.rb' stderr
verify --paired-v2 "$base" source | grep -qx 'formula=paired-v2'
printf 'Release pin fixtures passed.\n'
