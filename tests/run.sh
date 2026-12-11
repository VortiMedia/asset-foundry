#!/usr/bin/env bash
# Offline tests of the argument and manifest checks in find.sh and gen.sh. They call the real scripts.
# Nothing here reaches a network or stands in for one; the live search is tests/live.sh.
set -uo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

passed=0
failed=0
check() {
  local label=$1
  shift
  if "$@"; then
    passed=$((passed + 1))
  else
    failed=$((failed + 1))
    echo "FAIL: $label" >&2
  fi
}

mkdir -p "$work/repo"
cp "$repo/find.sh" "$repo/gen.sh" "$work/repo/"
printf '# name\tratio\trefs\tprompt\nstreet-hero\t16:9\t-\tQuiet suburban street at dusk\nodd-ratio\t7:3\t-\tNo such ratio\n' > "$work/repo/assets.tsv"
cd "$work/repo" || exit 1

run() { env -u UNSPLASH_ACCESS_KEY -u PEXELS_API_KEY -u AI_GATEWAY_API_KEY "$@" > "$work/stdout" 2> "$work/stderr"; }
has() { grep -q -- "$2" "$1"; }

run ./find.sh
check "find with no arguments exits 64" test $? -eq 64
run ./find.sh street-hero
check "find with no query exits 64" test $? -eq 64
run ./find.sh nope street
check "find unknown asset exits 64" test $? -eq 64
check "find unknown asset is named" has "$work/stderr" "unknown asset 'nope'"
run ./find.sh odd-ratio street
check "find unsupported ratio exits 65" test $? -eq 65
run ./find.sh street-hero street
check "find with no keys exits 78" test $? -eq 78
run ./find.sh --take street-hero pick-1
check "take before search exits 66" test $? -eq 66
run ./find.sh --take street-hero
check "take with a missing pick exits 64" test $? -eq 64

run ./gen.sh
check "gen with no arguments exits 64" test $? -eq 64
run ./gen.sh --all street-hero
check "gen --all with a name exits 64" test $? -eq 64
run ./gen.sh nope
check "gen unknown asset exits 64" test $? -eq 64
run ./gen.sh street-hero
check "gen with no gateway key exits 78" test $? -eq 78

echo "$passed passed, $failed failed"
(( failed == 0 ))
