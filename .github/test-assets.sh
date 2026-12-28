#!/usr/bin/env bash
# test-assets.sh: fixtures for assets.sh. objdump and readelf are stubs
# that print the files they are given. ASSETS_SH overrides the script
# under test (mutation controls).
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
ash=${ASSETS_SH:-$here/assets.sh}
w=$(mktemp -d)
trap 'rm -rf "$w"' EXIT
fails=0
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1: $2"; fails=$((fails + 1)); }

# expect NAME WANT CMD...: CMD prints WANT; "!TEXT" means it fails with an
# error holding TEXT.
expect() {
  local name=$1 want=$2 got rc=0
  shift 2
  got=$("$@" 2> "$w/err") || rc=$?
  if [ "${want:0:1}" = "!" ]; then
    if [ "$rc" != 0 ] && grep '^::error::' "$w/err" | grep -qF -- "${want:1}"; then ok "$name"; else bad "$name" "want failure '${want:1}', got rc=$rc '$got' $(cat "$w/err")"; fi
  elif [ "$rc" = 0 ] && [ "$got" = "$want" ]; then ok "$name"
  else bad "$name" "want '$want', got rc=$rc '$got' $(cat "$w/err")"
  fi
}

N=2.1.0.26.4
tools='rustc 1.95.0, clang 18.1.8'
d=$w/assets
# built PLATFORM...: a complete build of these platforms in $d.
built() {
  local p b f
  rm -rf "$d" "$d.tools"
  mkdir -p "$d"
  for p in "$@"; do for b in node qclient; do
    f=$b-$N-$p
    echo "$f" > "$d/$f"
    (cd "$d" && sha256sum "$f" > "$f.sha256")
    [[ "$p" != linux-* ]] || echo "$tools" > "$d/$f.tools"
  done; done
}
main() { bash "$ash" check "$d" "$N" linux-amd64; }
mac() { BINS=$1 bash "$ash" check "$d" "$N" darwin-arm64; }
arm() { bash "$ash" check "$d" "$N" linux-arm64; }

built linux-amd64
expect "check: a release of linux-amd64 alone" "$tools" main
expect "check: its 4 assets stay, no tools file" 4 bash -c 'ls "$1" | grep -vc tools' _ "$d"
built linux-arm64
expect "check: the linux-arm64 files" "$tools" arm
expect "check: their 4 assets stay, no tools file" 4 bash -c 'ls "$1" | grep -vc tools' _ "$d"
built darwin-arm64
expect "check: no linux platform, no tools line" "" mac "node qclient"
expect "check: a second darwin binary beside the one asked" "!expected 2 assets, got 4" mac node
rm "$d/qclient-$N-darwin-arm64" "$d/qclient-$N-darwin-arm64.sha256"
expect "check: one darwin binary alone" "" mac node
expect "check: the darwin binary not built" "!qclient-$N-darwin-arm64 is missing" mac qclient

for f in node-$N-linux-arm64 qclient-$N-linux-arm64 node-$N-linux-arm64.sha256 qclient-$N-linux-arm64.tools; do
  built linux-arm64
  rm "$d/$f"
  expect "check: $f missing" "!$f is missing or empty" arm
done
built linux-arm64
: > "$d/node-$N-linux-arm64"
expect "check: an empty binary" "!node-$N-linux-arm64 is missing or empty" arm
built linux-arm64
echo changed >> "$d/node-$N-linux-arm64"
expect "check: a binary that is not its checksum's" "!does not match its .sha256" arm
built linux-arm64
cp "$d/node-$N-linux-arm64.sha256" "$d/qclient-$N-linux-arm64.sha256"
expect "check: a checksum of another file" "!is not one line naming qclient" arm
built linux-amd64 linux-arm64 darwin-arm64
expect "check: a file of another platform" "!expected 4 assets, got 14" main
built linux-arm64
echo 'rustc 1.95.0, clang 14.0.0' | tee "$d/node-$N-linux-arm64.tools" > "$d/qclient-$N-linux-arm64.tools"
expect "check: clang 14 builds" "!tools lines differ or are malformed" arm
built linux-arm64
echo 'rustc 1.95.0, clang 18.1.3' > "$d/node-$N-linux-arm64.tools"
expect "check: builds by two clangs" "!tools lines differ or are malformed" arm
expect "check: no platform" "!usage" bash "$ash" check "$d" "$N"

mkdir "$w/bin"
printf '#!/usr/bin/env bash\ncat "$2"\n' > "$w/bin/objdump"
printf '#!/usr/bin/env bash\ncat "$3"\n' > "$w/bin/readelf"
chmod +x "$w/bin/objdump" "$w/bin/readelf"
# elf GLIBC... -- COMMENT...: assets.sh elf on a binary with these symbol
# versions and an archive with these compiler strings.
elf() {
  : > "$w/sym"; : > "$w/comment"
  while [ "$1" != -- ]; do echo "0000 DF *UND* 0000 ($1) f" >> "$w/sym"; shift; done
  shift
  for c in "$@"; do echo "  [ 1] $c" >> "$w/comment"; done
  PATH="$w/bin:$PATH" bash "$ash" elf "$w/sym" "$w/comment"
}
c18='Ubuntu clang version 18.1.8 (++20240731024944)'
expect "elf: glibc 2.35, clang 18" "highest GLIBC_2.35; lattice C by clang version 18.1.8" elf GLIBC_2.17 GLIBC_2.35 GLIBC_2.4 -- "$c18" "$c18"
expect "elf: an older floor" "highest GLIBC_2.34; lattice C by clang version 18.1.8" elf GLIBC_2.9 GLIBC_2.34 -- "$c18"
expect "elf: glibc 2.38" "!needs GLIBC_2.38, newer" elf GLIBC_2.35 GLIBC_2.38 -- "$c18"
expect "elf: no symbol versions" "!no GLIBC symbol version read" elf -- "$c18"
expect "elf: clang 14" "!not compiled by clang 18" elf GLIBC_2.35 -- 'Ubuntu clang version 14.0.0-1ubuntu1.1'
expect "elf: two clangs" "!not compiled by clang 18" elf GLIBC_2.35 -- "$c18" 'Ubuntu clang version 14.0.0-1ubuntu1.1'
expect "elf: gcc" "!no clang version read" elf GLIBC_2.35 -- 'GCC: (Ubuntu 11.4.0-1ubuntu1) 11.4.0'

[ "$fails" = 0 ] || { echo "$fails failed"; exit 1; }
echo "all passed"
