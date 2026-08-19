# sentry-firewall

nftables rulesets that keep a validator signer off the public path. Sentries
hold the peer connections; the signer only ever sees inbound from the sentry
subnet and outbound to its RPC.

## Zones

| zone | who | ports |
|---|---|---|
| `pub` | internet | 26656 on sentries only |
| `dmz` | sentry <-> signer | 26656/26657 both ways |
| `mgmt` | bastion | 22, node_exporter |

The signer node has no `pub` interface rule at all. Nothing reaches it unless
it came from `dmz`.

## Rules

`rules/sentry.nft` and `rules/signer.nft` are applied by
`scripts/apply.sh <role>`. Both start with a default-drop policy and an
explicit allow list.

## Verification

```
scripts/audit.sh
```

Checks that: default policy is drop, no rule references a `/0` mask, the
signer has zero public listeners, and `node_exporter` is bound to the mgmt
address only.

### Notes

`ct state established,related accept` sits above the drop so long-lived peer
sessions survive a ruleset reload. A reload during consensus is safe; a flush
is not, so `apply.sh` uses `nft -f` on a full ruleset, never incremental deletes.

## Reload safety

`nft -c` dry run runs before every apply. A bad ruleset fails validation and
leaves the running one untouched.
