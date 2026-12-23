# 0001: Founder decisions for the Stellar rebuild

**Date:** 18 December 2026 · **Status:** Partly superseded by record 0003 (20 December 2026). Rows 1, 2, 8 and 10 still stand. Rows 3 to 7 and 9 are replaced. The documents this record points to were removed with the Stellar design.

## Context

Moolahub restarts from a blank slate as a native iOS app on Stellar mainnet, with Ghana as the first market. The product scope comes from the "MoolaHub iOS Build Plan and Architecture" document. Its vendor claims were checked against primary sources on 18 December 2026; the results are in section 2 of `docs/plan/execution-plan.md`.

## Decisions

| # | Topic | Decision | Recommended alternative that was not chosen |
|---|---|---|---|
| 1 | Starting point | Blank slate. Old repositories archived; no code, documents or layouts carried over. | — |
| 2 | Design | New design from the Pine and Mist brand and the infinity mark. | — |
| 3 | Network | Stellar mainnet only. Release builds reject any other network. | — |
| 4 | User wallets | Privy wallets, with the user as sole owner. | Key created on the phone, with recovery split between the user's iCloud Keychain and Moolahub. |
| 5 | Savings yield | DeFindex yield in the pilot, tightly capped. | No yield until a vault passes review. |
| 6 | Stocks | SODAX-wrapped stock tokens in the pilot. | Later phase, after counsel's view. |
| 7 | GHS ramp | Morapay first. | Provider-neutral build with three providers pursued in parallel. |
| 8 | Admin keys | Founder alone: 2-of-3 on three hardware wallets, plus a pause-only guardian device. | Three separate key holders. |
| 9 | Pilot cap | Not yet set. Enforced on-chain; figure decided before Phase 5. | — |
| 10 | Repository | One private monorepo, `Moolahubio/moolahub`. | — |

## Consequences

Decisions 4 to 7 follow the original document rather than the safer alternative. Each is therefore tied to a pass-or-fail spike in Phase 1, with the fallback named in advance (`docs/spikes/gate-a-record.md`). A failed spike triggers the fallback without reopening this record.

Decision 8 leaves a gap if the founder is unavailable. It must be closed before public launch (`docs/security/key-ceremony.md`, section 6).

## How to change a decision

Add a new numbered record that supersedes the relevant row. Do not edit this one.
