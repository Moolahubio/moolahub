# Moolahub: rules for every change

Real money on Stellar mainnet. Read `docs/plan/execution-plan.md` and `docs/security/threat-model.md` before changing anything that moves money.

## Non-negotiables

1. **No single credential moves user money.** No backend key, vendor login, staff tool or admin key can sign for a user or withdraw from a circle.
2. **No key material anywhere we control.** No private keys, seeds or recovery material in the app's storage, the database, logs, Sentry, tests, fixtures or this repository.
3. **The phone verifies what it signs.** Confirmation screens are rendered from the decoded transaction, never from a server description. Any operation outside the intent's template is rejected.
4. **Mainnet is pinned.** The network passphrase, asset issuers and contract IDs are compiled in. Remote configuration can disable, never add.
5. **No fake data in the app.** Every figure comes from a live source. Unknown is shown as unavailable, with the time of the last verified value. No sample balances, demo accounts or mocked provider responses in any build that ships.
6. **The ledger is the source of truth.** Database balances are rebuildable views. A submission acknowledgement is never treated as settled.
7. **Money is integers.** Amounts are integer base units, serialised as strings. Never floating point.
8. **Assets are identified by issuer or contract ID.** Never by ticker.
9. **Circle contracts cannot be upgraded and have no admin withdrawal.** Pause stops new deposits only; claims and refunds always work.
10. **Live transactions need explicit founder authorisation.** CI never submits to mainnet.
11. **A feature whose gate has not passed is compiled out.** It is not hidden behind a flag.

## Gates

No product code before Gate A (spike S1) is recorded as passed in `docs/spikes/gate-a-record.md`. Each money feature ships only after its own spike passes.

## Working practice

- Pin every dependency and every GitHub Action to an exact version or commit.
- Verify vendor behaviour against current official documentation before wiring it. Record the source and date.
- Copy is sentence case, plain and calm. No promises about returns.
- Commits never include secrets. The pre-commit hook and CI enforce this.
