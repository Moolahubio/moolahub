# Threat model

**Version:** 1 · **Date:** 18 December 2026 · **Owner:** founder

Reviewed whenever a money-moving flow, a signing path, a contract, a provider or the asset registry changes, and before each gate in the execution plan.

## 1. What we protect

| # | Asset | Why it matters |
|---|---|---|
| A1 | User funds in wallets, vault shares and circles | Loss is irreversible. Stellar transactions cannot be rolled back. |
| A2 | User signing authority (Privy wallet, sign-in methods) | Whoever can authorise a signature can move A1. |
| A3 | Team funds: treasury, sponsor and fee accounts | Pilot money and operating float. |
| A4 | Admin authority over contracts and configuration | Misuse could freeze activity or raise limits. |
| A5 | Identity data and verification results | Legal duty of care; harm to users if leaked. |
| A6 | Integrity of what the user sees | A wrong balance or a misleading confirmation causes real loss. |
| A7 | The build and release pipeline | A poisoned build reaches every user. |

## 2. Who we defend against

| Actor | Capability assumed |
|---|---|
| Remote attacker | Can call any public API, replay or forge webhooks, run phishing, register many accounts. |
| Account-takeover attacker | Controls a user's email inbox or phone number, or has their unlocked phone for a short time. |
| Malicious or compromised server | Our API returns whatever the attacker wants, including crafted transactions. |
| Compromised vendor | A provider's API returns hostile data, or its infrastructure is breached. |
| Insider or compromised laptop | Has repository write access, a staff login or a developer machine. |
| Malicious circle member or host | Uses the product's own rules to take more than their share. |
| Supply-chain attacker | Publishes a malicious dependency version or GitHub Action. |

We do not claim to defend a user whose unlocked phone and face are under an attacker's control, or against a failure of the Stellar network itself.

## 3. Trust boundaries

1. **Phone ↔ Moolahub API.** The phone does not trust the API for anything it signs.
2. **Moolahub API ↔ providers** (Privy, DeFindex, Soroswap, SODAX, Morapay, identity vendor). Provider responses are untrusted input.
3. **Moolahub services ↔ Stellar network.** Only confirmed ledger state counts.
4. **Hot services ↔ admin keys.** Admin keys never touch a networked server.
5. **Development ↔ production.** Separate cloud projects, credentials and provider keys.

## 4. Threats and controls

Status: **Planned** until the control is built and its check has run; then **In place**, with the evidence linked.

### Signing and user keys

| ID | Threat | Control | Checked by | Status |
|---|---|---|---|---|
| T1 | Server sends a transaction that differs from what the user asked for (extra operation, other destination, larger amount). | App decodes the transaction itself, renders the confirmation from the decoded contents, enforces a per-intent template of allowed operations, and computes the hash locally. | Unit tests with hostile transactions for every intent type; spike S1. | Planned |
| T2 | Transaction adds a signer or changes thresholds on the user's account. | Operation types outside the intent template are rejected on the phone and again on the server. Account signers are monitored; any change raises an alert. | Hostile-transaction tests; monitor test. | Planned |
| T3 | Backend, or someone with all backend secrets, signs for a user. | User is the sole owner of the Privy wallet. No additional signers or quorums. Ownership is checked at activation and on a schedule. | S1 negative test 7. | Planned |
| T4 | Attacker with the user's email inbox signs in and moves funds. | Passkey MFA on the wallet. Email code alone never unlocks signing. No SMS. | S1 negative test 8. | Planned |
| T5 | Attacker signs in on a new device with stolen credentials. | 48-hour reduced limits on a new device; alerts to the previous device and email. | End-to-end test. | Planned |
| T6 | Signature replayed on another network or reused later. | Mainnet passphrase compiled in; short validity window on every transaction; one intent, one transaction. | Unit tests. | Planned |
| T7 | Unknown or look-alike asset or contract is presented as a known one. | Registry of issuers and contract IDs compiled into the app. Remote configuration can only disable. Assets never matched by ticker. | Registry tests; release checklist. | Planned |
| T8 | User sends to a look-alike address or to an exchange that needs a memo. | Full-address confirmation with grouped characters, warning on first-time recipients, memo-required detection. | UI tests. | Planned |
| T9 | Vendor lock-in or outage strands funds. | Independent exit proven before any participant joins. | S1 check 6; S2 direct exit. | Planned |

### Backend and providers

| ID | Threat | Control | Checked by | Status |
|---|---|---|---|---|
| T10 | Forged or replayed Morapay webhook credits a user or marks a payout complete. | Signature verified over raw bytes, duplicates dropped, then order status re-read through a signed request. Spendable balance changes only on confirmed ledger credit. | Replay and forgery tests; S5. | Planned |
| T11 | Double spend through retries or ambiguous submission. | Idempotency key on every money action. On an ambiguous result, look up the original hash before building anything new. | Fault-injection tests. | Planned |
| T12 | One user reads or acts on another user's goals, orders or circles. | Object-level authorisation on every route; ownership bound into quotes and intents. | Authorisation test suite; penetration test. | Planned |
| T13 | Fee payer or sponsor account drained by abuse. | Fee payer only wraps transactions that match a recorded intent. Accounts sponsored only after identity verification, one per person. Small balances, daily limits, alerts. | Abuse tests; balance monitors. | Planned |
| T14 | Hostile provider response (wrong asset, wrong recipient, worse rate). | Every provider-built transaction is checked against the quote the user approved: router, asset, recipient, minimum received. | Adapter tests with tampered responses. | Planned |
| T15 | Displayed balance is wrong or stale and the user acts on it. | Ledger is the source of truth; reconciliation compares views to chain state; stale values are labelled with their time. | Reconciliation tests; drift alerts. | Planned |
| T16 | Identity data leaks through logs, error reports or support tools. | Separate store with narrow access; allow-listed fields to Sentry; no card images captured or kept. | Captured-event review before the pilot. | Planned |
| T17 | Staff tool or compromised staff login moves money. | Staff tools have no send function. Staff MFA with hardware keys. Audit log. | Design review; penetration test. | Planned |

### Contracts

| ID | Threat | Control | Checked by | Status |
|---|---|---|---|---|
| T18 | Host or member withdraws more than their entitlement. | No host withdrawal. Payouts follow a fixed schedule. Invariant: entitlements always equal the balance held. | Property and fuzz tests; independent review. | Planned |
| T19 | Admin key steals or locks funds. | No admin withdrawal and no upgrade function. Pause affects new deposits only. | Code review; tests that claims work while paused. | Planned |
| T20 | A bug drains more than the pilot can afford. | Caps on-chain per contribution, per circle and globally. One contract instance per circle. | Cap tests; deployment check. | Planned |
| T21 | Contract storage expires and funds become unreachable. | Lifetime extended on every interaction and by a worker; restore path tested. | Expiry tests on a local ledger. | Planned |
| T22 | Known vulnerable library version. | Dependencies pinned to versions that include the 2026 fixes; advisories monitored. | Dependency audit in CI. | Planned |
| T23 | Deployed code differs from reviewed code. | Reproducible build; hash recorded and compared before the multisig signs the deployment. | Deployment checklist. | Planned |

### Admin keys, pipeline and accounts

| ID | Threat | Control | Checked by | Status |
|---|---|---|---|---|
| T24 | One stolen device or laptop gives admin control. | 2-of-3 multisig on hardware wallets in three places. Guardian key can only pause. | Key ceremony pair tests. | Planned |
| T25 | Secret committed to the repository. | Pre-commit hook and CI scan with a rule for Stellar seeds. | CI on every push. | **In place** |
| T26 | Malicious GitHub Action or dependency. | Only GitHub-owned actions allowed; pinned to commit; workflow token read-only; binaries verified by checksum. | Repository settings; CI. | **In place** for CI. Planned for app and API dependencies. |
| T27 | Unreviewed change reaches main. | Protected branch with required checks and review. | Repository settings. | **Blocked:** needs a paid GitHub plan. See lock-down checklist. |
| T28 | Takeover of GitHub, Apple, cloud, domain or email account. | Hardware security keys, no SMS fallback, registrar lock. | Lock-down checklist. | Founder action pending. |
| T29 | CI or a developer machine submits a live transaction. | Only the production service can submit. Live validation needs explicit founder authorisation. | Pipeline review. | Planned |
| T30 | Leftover credentials from the archived projects are still valid. | Revoke and rotate every secret from the old deployments. | Lock-down checklist. | Founder action pending. |

## 5. Risks accepted for the pilot

Recorded in section 7 of the execution plan: Privy as the root of trust for user keys, yield from a venue with 2026 incidents, wrapped stock tokens, an unconfirmed ramp licence, contracts unaudited until after the pilot, and a single admin key holder. Each has a gate or a cap. None is accepted for public launch.

Outside our control: the USDC issuer can freeze a holder, and network validators can freeze an account. Both are disclosed to participants.

## 6. Open questions

1. Can Privy enforce passkey MFA on Stellar wallet signing? (S1)
2. Does the hardware wallet show enough detail for contract calls, or only a hash? (Key ceremony rehearsal)
3. Which entity is the regulated party in the Morapay flow? (Counsel, Morapay)
4. Is the chosen DeFindex vault upgradable, and who is its Manager? (S2)
