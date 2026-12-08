#!/bin/sh
# grep/test.sh — runs on the Solaris 7 VM after pkgadd of SSTgrep.
# Exit 0 = pass; non-zero = fail.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"
GREP=${SST_PREFIX}/bin/grep

[ -x "$GREP" ] || { echo "FAIL: $GREP not executable"; exit 1; }
file "$GREP" | grep -qi sparc \
    || { echo "FAIL: $GREP is not SPARC ELF: $(file $GREP)"; exit 1; }

$GREP --version | head -1

tmp=/tmp/sst-grep-test.$$
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/sub"
printf 'alpha\nbeta\ngamma\ndelta\n' > "$tmp/a.txt"
printf 'beta-second\nother\n'       > "$tmp/sub/b.txt"

# Basic match
result=$(printf 'alpha\nbeta\ngamma\n' | $GREP 'beta')
[ "$result" = "beta" ] || { echo "FAIL: basic match"; exit 1; }

# Inverted match
count=$(printf 'alpha\nbeta\ngamma\n' | $GREP -v 'beta' | wc -l | tr -d ' \t')
[ "$count" = "2" ] || { echo "FAIL: inverted match count ($count != 2)"; exit 1; }

# Extended regex
result=$(printf 'a1b2c3\n' | $GREP -oE '[0-9]' | tr '\n' ' ')
[ "$result" = "1 2 3 " ] || { echo "FAIL: extended regex ($result)"; exit 1; }

# Recursive grep — -r / -R
count=$($GREP -r 'beta' "$tmp" | wc -l | tr -d ' \t')
[ "$count" = "2" ] || { echo "FAIL: recursive grep count ($count != 2)"; exit 1; }

# Case-insensitive
result=$(printf 'HELLO\n' | $GREP -i 'hello')
[ "$result" = "HELLO" ] || { echo "FAIL: case-insensitive match"; exit 1; }

echo "PASS: grep smoke test"
