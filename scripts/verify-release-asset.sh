#!/bin/sh
# Read an exact committed formula without loading Ruby or running Homebrew.
set -eu

fail()
{
    printf 'verify-release-asset: %s\n' "$*" >&2
    exit 1
}

usage()
{
    fail 'usage: verify-release-asset.sh [--formula xplanet|xplanet2|xplanet2-cspice | --paired-v2] TAP_COMMIT [LOCAL_ARCHIVE]'
}

selection=xplanet
case "${1:-}" in
    --formula)
        [ "$#" -ge 2 ] || usage
        selection=$2
        case "$selection" in xplanet|xplanet2|xplanet2-cspice) ;; *) usage ;; esac
        shift 2
        ;;
    --paired-v2)
        selection=paired-v2
        shift
        ;;
esac

[ "$#" -ge 1 ] && [ "$#" -le 2 ] || usage
[ "${#1}" -eq 40 ] && printf '%s\n' "$1" | grep -Eq '^[0-9a-f]{40}$' ||
    fail 'TAP_COMMIT must be a full lowercase Git SHA-1'
tap_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
commit=$(git -C "$tap_root" rev-parse --verify "$1^{commit}") ||
    fail 'tap commit not found'
[ "$commit" = "$1" ] || fail 'expected an exact commit, not a tag object'

read_formula()
{
    name=$1
    formula=$(git -C "$tap_root" show "$commit:$name.rb") ||
        fail "tap commit has no $name.rb"
    version=$(field version)
    url=$(field url)
    expected=$(field sha256)
    case "$version" in *[!0-9.]*|'') fail "$name does not declare exactly one plain release version" ;; esac
    printf '%s\n' "$version" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' ||
        fail "$name does not declare a plain release version"
    case "$name" in
        xplanet) wanted="https://github.com/blogabe/xplanet-legacy/releases/download/v$version/xplanet-$version.tar.gz" ;;
        *) wanted="https://github.com/blogabe/xplanet-renderer/releases/download/v$version/xplanet-$version-source.tar.gz" ;;
    esac
    [ "$url" = "$wanted" ] || fail "$name URL is not its named release tarball"
    [ "${#expected}" -eq 64 ] && printf '%s\n' "$expected" | grep -Eq '^[0-9a-f]{64}$' ||
        fail "$name does not declare exactly one SHA-256"
}
field()
{
    printf '%s\n' "$formula" | sed -n "s/^  $1 \"\([^\"]*\)\"$/\1/p"
}

case "$selection" in
    paired-v2)
        read_formula xplanet2
        first_url=$url
        first_hash=$expected
        read_formula xplanet2-cspice
        [ "$url" = "$first_url" ] && [ "$expected" = "$first_hash" ] ||
            fail 'the standard and CSPICE formulas pin different source archives'
        ;;
    *) read_formula "$selection" ;;
esac

source='named release download'
if [ "$#" -eq 2 ]; then
    archive=$2
    [ -f "$archive" ] || fail 'local archive is not a regular file'
    source='local copy only'
else
    umask 077
    scratch=$(mktemp -d "${TMPDIR:-/tmp}/xplanet-release-asset.XXXXXXXX") ||
        fail 'cannot create temporary download directory'
    trap 'rm -rf -- "$scratch"' EXIT
    trap 'exit 1' HUP INT TERM
    archive="$scratch/${url##*/}"
    curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
        --connect-timeout 15 --max-time 180 --output "$archive" "$url" ||
        fail 'named release archive could not be downloaded'
fi
actual=$(shasum -a 256 < "$archive") || fail 'unable to hash archive'
[ "${actual%% *}" = "$expected" ] || fail "archive SHA-256 does not match tap commit $commit"
printf 'tap_commit=%s\nurl=%s\nsha256=%s\nverified_source=%s\n' "$commit" "$url" "$expected" "$source"
printf 'formula=%s\n' "$selection"
