#!/usr/bin/env bash
# assets.sh: check built release files.
#
#   check DIR NAME PLATFORM...   DIR holds, for node and qclient on each
#       PLATFORM, the binary <bin>-<NAME>-<platform> and its .sha256, plus
#       a .tools file per linux binary, and nothing else. Moves the .tools
#       files to DIR.tools (they are no release assets) and prints their
#       one line, "rustc X, clang 18.Y"; prints nothing without a linux
#       platform. BINS="node" (or qclient) checks that binary alone.
#   elf BINARY LATTICE_ARCHIVE   BINARY needs no GLIBC symbol newer than
#       2.35 (ubuntu 22.04, the oldest system the linux builds run on), and
#       clang 18 compiled the lattice archive's C.
set -euo pipefail

die() { echo "::error::$*" >&2; exit 1; }

check() {
  local dir name=$2 b p f n=0 tools files
  dir=$(cd "$1" && pwd)
  shift 2
  cd "$dir"
  for p in "$@"; do for b in ${BINS:-node qclient}; do
    f=$b-$name-$p
    [ -s "$f" ] || die "$f is missing or empty"
    [ -s "$f.sha256" ] || die "$f.sha256 is missing or empty"
    [[ "$(cat "$f.sha256")" =~ ^[0-9a-f]{64}\ [\ *]"$f"$ ]] || die "$f.sha256 is not one line naming $f"
    sha256sum -c --quiet -- "$f.sha256" >&2 || die "$f does not match its .sha256"
    n=$((n + 2))
    if [[ "$p" == linux-* ]]; then
      [ -s "$f.tools" ] || die "$f.tools is missing or empty"
      mkdir -p "$dir.tools"
      mv -- "$f.tools" "$dir.tools/"
    fi
  done; done
  shopt -s nullglob dotglob
  files=(*)
  [ "${#files[@]}" = "$n" ] || die "expected $n assets, got ${#files[@]}: ${files[*]}"
  [ -d "$dir.tools" ] || return 0
  tools=$(sort -u "$dir.tools"/*.tools)
  [[ "$tools" =~ ^rustc\ [0-9][0-9.]*,\ clang\ 18\.[0-9.]+$ ]] || die "the linux builds' tools lines differ or are malformed: $tools"
  echo "$tools"
}

elf() {
  local bin=$1 archive=$2 glibc clang
  glibc=$(objdump -T "$bin" | grep -o 'GLIBC_[0-9][0-9.]*' | sort -uV | tail -n 1) || die "$bin: no GLIBC symbol version read"
  [ "$(printf '%s\n' "$glibc" GLIBC_2.35 | sort -V | tail -n 1)" = GLIBC_2.35 ] || die "$bin needs $glibc, newer than GLIBC_2.35"
  clang=$(readelf -p .comment "$archive" | grep -o 'clang version [0-9][0-9.]*' | sort -u) || die "$archive: no clang version read"
  [[ "$clang" =~ ^clang\ version\ 18\.[0-9.]+$ ]] || die "$archive was not compiled by clang 18: $clang"
  echo "highest $glibc; lattice C by $clang"
}

case ${1:-}:$# in
  check:[4-9] | elf:3) "$@" ;;
  *) die "usage: assets.sh check DIR NAME PLATFORM... | elf BINARY LATTICE_ARCHIVE" ;;
esac
