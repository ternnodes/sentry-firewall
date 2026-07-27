#!/usr/bin/env bash
set -euo pipefail
role="${1:?usage: apply.sh <sentry|signer>}"
case "$role" in
  sentry) f=rules/sentry.nft ;;
  signer) f=rules/signer.nft ;;
  *) echo "unknown role $role" >&2; exit 1 ;;
esac
nft -c -f "$f"
nft -f "$f"
echo "applied $role ruleset"
