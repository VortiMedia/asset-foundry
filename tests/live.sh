#!/usr/bin/env bash
# Live readback of find.sh against the real free photo libraries. It makes no paid call.
# Needs UNSPLASH_ACCESS_KEY or PEXELS_API_KEY in the environment or in .env. Run it by hand after a change to find.sh.
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
if [[ -f $repo/.env ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$repo/.env"
  set +a
fi
if [[ -z ${UNSPLASH_ACCESS_KEY:-} && -z ${PEXELS_API_KEY:-} ]]; then
  echo "no library key set; nothing to read back" >&2
  exit 78
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp "$repo/find.sh" "$work/"
printf 'live-check\t3:2\t-\tlive readback\n' > "$work/assets.tsv"
cd "$work"

./find.sh live-check quiet street dusk
candidates=out/candidates/live-check/candidates.tsv
[[ -s $candidates ]] || { echo "FAIL: no candidates came back" >&2; exit 1; }
pick=$(cut -f1 "$candidates" | head -n 1)
./find.sh --take live-check "$pick"
[[ $(wc -c < out/live-check.jpg) -gt 10000 && $(head -c 3 out/live-check.jpg | od -An -tx1 | tr -d " \n") == ffd8ff ]] || { echo "FAIL: the taken photo is not a real JPEG" >&2; exit 1; }
grep -q '^credit' out/live-check.credit.tsv || { echo "FAIL: no credit line" >&2; exit 1; }
echo "live readback passed with $pick"
