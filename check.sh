#!/bin/sh
# Checks that every local anchor in index.html has exactly one target, and that
# CNAME and the canonical link name the exact domain. Exits non-zero on failure.
set -eu
cd "$(dirname "$0")"

domain=saga.copperlight.net

fail() {
    echo "FAIL: $1" >&2
    exit 1
}

anchors=$(grep -o 'href="#[^"]*"' index.html | cut -d'"' -f2 | cut -c2- | sort -u)
[ -n "$anchors" ] || fail "index.html has no local anchors"
for name in $anchors; do
    count=$(grep -oF " id=\"$name\"" index.html | wc -l)
    [ "$count" -eq 1 ] || fail "#$name has $count targets in index.html, expected 1"
done

printf '%s\n' "$domain" | cmp -s - CNAME || fail "CNAME is not exactly $domain"
grep -qF "<link rel=\"canonical\" href=\"https://$domain/\">" index.html ||
    fail "the canonical link in index.html is not https://$domain/"

echo "OK: local anchors and domain"
