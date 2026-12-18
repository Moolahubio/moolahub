# Moolahub

Native iOS savings app on Stellar mainnet: save alone toward goals, save together in circles, cash in and out with Mobile Money.

**Status:** Phase 0 (foundations). No product code yet. Nothing here has been audited.

## Layout

| Path | Contents |
|---|---|
| `ios/` | Swift and SwiftUI app |
| `api/` | TypeScript API |
| `workers/` | Ledger ingestion, settlement, reconciliation, push |
| `contracts/` | Soroban contracts for savings circles |
| `shared/` | API contract and the pinned asset and contract registry |
| `infra/` | Infrastructure definitions |
| `docs/` | Plan, decisions, security, spike records |

## Start here

- `docs/plan/execution-plan.md`: scope, phases and gates
- `docs/security/threat-model.md`: what we defend and how
- `docs/security/key-ceremony.md`: how admin keys are created and used
- `CLAUDE.md`: rules that apply to every change

## Before your first commit

```sh
brew install gitleaks
git config core.hooksPath .githooks
```

The hook blocks commits that contain secrets. CI runs the same scan on every push and pull request.
