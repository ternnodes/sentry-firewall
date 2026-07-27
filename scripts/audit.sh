#!/usr/bin/env bash
set -uo pipefail
fail=0
p=$(nft list ruleset | grep -c 'policy drop')
[ "$p" -ge 2 ] || { echo "FAIL: default policy not drop"; fail=1; }
nft list ruleset | grep -q '0\.0\.0\.0/0' && { echo "FAIL: /0 mask present"; fail=1; }
if nft list ruleset | grep -q 'dport 26656' && ! nft list ruleset | grep -q 'saddr @sentry_nets'; then
  echo "FAIL: signer accepts peers from anywhere"
  fail=1
fi
[ $fail -eq 0 ] && echo "OK"
exit $fail
