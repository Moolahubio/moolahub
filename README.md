# Moolahub

Native iOS savings app on Base mainnet: save toward goals, save together in circles, buy assets in Market, and hold it all in a wallet you own.

**Status:** Phase 0 (foundations). No product code yet. Nothing here has been audited.

## Layout

| Path | Contents |
|---|---|
| `ios/` | Swift and SwiftUI app |
| `api/` | TypeScript API: intents, relay, read models |
| `workers/` | Indexer, reconciliation, keeper, notifications, pricing |
| `contracts/` | Solidity contracts for circles |
| `shared/` | API contract and the pinned asset and contract registry |
| `infra/` | Infrastructure definitions |
| `docs/` | Architecture, plan, decisions, security, proofs, requests |

## Start here

- `docs/architecture/base-architecture.md`: the complete design
- `docs/plan/execution-plan.md`: phases and gates
- `docs/proofs/proof-record.md`: what must be proven before code depends on it
- `docs/security/threat-model.md`: what we defend and how
- `docs/security/key-ceremony.md`: how admin keys are created and used
- `CLAUDE.md`: rules that apply to every change

## Before your first commit

```sh
brew install gitleaks
git config core.hooksPath .githooks
```

The hook blocks commits that contain secrets. CI runs the same scan on every push and pull request.
