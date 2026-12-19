# Moolahub on Stellar Mainnet: execution plan

**Date:** 18 December 2026 · **Status:** Approved by the founder on 18 December 2026 · Phase 0 in progress.

This plan takes the ChatGPT build plan as the product scope, checks its claims against primary sources as of today, and turns it into an ordered build with hard gates. Where verification contradicted the plan, the correction is listed in section 2.

---

## 1. Where things stand

**Done today**

- `Moolahubio/app` renamed to `app-legacy` and archived (read-only, private). All 30 branches are preserved inside it.
- `Moolahubio/Website` archived (read-only). The existing Vercel deployment keeps serving, but nothing new can be pushed to it.
- No mainnet contracts existed in the old work (Monad testnet and Base Sepolia only), so no funds are affected.

**Your decisions so far**

| Topic | Decision |
|---|---|
| Starting point | Blank slate. No code, docs or layouts carried over. |
| Design | Fresh design from the new brand: Pine `#0A3926`, Mist `#E9F7F1`, the infinity mark, serif wordmark. |
| Wallet | Privy wallets, as in the ChatGPT plan. |
| Savings | DeFindex yield in the pilot, tightly capped. |
| Stocks | SODAX-wrapped stock tokens included in the pilot. |
| GHS ramp | Morapay first. |
| Admin keys | You alone for now: 2-of-3 across three hardware devices, plus a fourth device for the pause-only guardian key. |
| Pilot cap | Not set. Built as a configurable hard cap; you set the figure before Phase 5. |
| In place | Registered company and Apple organisation account, Ghana counsel, Privy/DeFindex/Soroswap accounts. |
| Not in place | Verified Morapay merchant account. |

---

## 2. What verification changed

| ChatGPT plan assumed | What the sources say today | Effect on the plan |
|---|---|---|
| Privy's Swift SDK can do user-authorised Stellar signing | Stellar is Privy "Tier 2". The Swift SDK documents only Ethereum and Solana. Stellar signing is a server-side raw-sign call into Privy's enclave. Key export on iOS is a web view that shows only EVM and Solana. | Phase 1 spike S1 must pass before any product code. Fallback is named in advance. |
| Recovery is a separate step | With Privy, recovery is simply signing in again. The sign-in method is the root of trust for the wallet. | A stolen email inbox must not be enough. Passkey MFA on the wallet is mandatory (S1 proves it). |
| Blend is a sound underlying strategy | Two incidents in 2026: a community pool drained of about $10M in February (oracle misconfiguration), and in August the pool backing every v2 backstop lost about $717K. Backstops are impaired. About $7M of USDC is withdrawable in the main pool. No official post-mortems found. | Vault due-diligence gate (section 5) decides whether yield turns on. Caps are small. |
| DeFindex vault roles are a detail | A vault deployed as upgradable lets its Manager replace the code entirely. | We only use a vault whose Manager is a known multisig, or one that is not upgradable. |
| Soroswap is audited | The AMM and the older aggregator are audited. The Aggregator v3 contract the API uses now is not. Soroswap's own pool is thin (about $1M); it routes through other venues, including the one exploited in August. | Venue allowlist, small trade caps, slippage limits. |
| RWA route might deliver real assets | Stock tokens do arrive on Stellar via SODAX, but as wrapped copies. SODAX's multisig can mint more. No proof of reserves. They are debt instruments with no shareholder rights. Not for US persons. Ghana eligibility not confirmed. The partner must geo-gate. | Stock gate (section 5). Disclosure on every stock screen. |
| Morapay is the lead ramp | The API exists and lists Stellar USDC. No licensed entity is named. Test keys cannot run buys or sells, so it can only be tested with real money. Webhooks have no replay protection. | We add our own replay protection. Counsel must identify the regulated party before participants use it. |
| KYC via Smile ID | L.I. 2523 is enforced since November 2026: no photographing or storing the Ghana Card; verification must be biometric against the NIA database. Smile ID's Ghana page says only "available upon request". | Written confirmation from a vendor connected to the NIA system is required. No card-capture screen. |
| Non-custodial reduces regulatory scope | The Bank of Ghana lists non-custodial wallet providers among those that must register. Application pages are not yet published. A February directive halted public crypto advertising (secondary source). | Pilot recruitment is private invitation only. Counsel list in section 8. |
| Launchtube-style relaying | Launchtube is retired. | Not needed: users hold standard accounts, so a simple fee-bump signer is enough. |

Network facts pinned for the build (re-checked against the issuer's own pages before they are compiled in): Stellar mainnet is on Protocol 30. USDC issuer `GA5ZSEJYB37JRC5AVCIA5MOP4RHTM335X2KGX3IHOJAPP5RE34K4KZVN`, contract `CCW67TSZV3SSS2HXMBQ5JFGCKJNXKZM7UQUWUZPUTHXSTZLEO7SJMI75`. Circle can freeze a holder but cannot claw back. Validators have frozen accounts twice in 2026.

---

## 3. Security design

The rule that everything else follows from: **no single credential, device, vendor login or person-at-a-laptop can move a user's money.**

### 3.1 User keys (Privy)

- Each wallet's only owner is the user. No additional signers, no key quorum that includes Moolahub. The API checks this on every wallet at activation and on a schedule, and alerts if it ever changes.
- **The phone checks what it signs.** Privy signs a 32-byte hash, which is blind by nature. The app therefore decodes the transaction itself, rebuilds the confirmation screen from the decoded contents (never from the server's description), and computes the hash locally with the mainnet passphrase compiled in. It refuses anything that does not match the user's intent exactly: wrong source account, any extra operation (especially one that adds a signer or changes thresholds), a destination or contract not in the pinned registry, an amount that differs, or a validity window longer than a few minutes.
- The asset and contract registry is compiled into the app. Remote configuration can switch things off but can never add an asset, contract or destination.
- Face ID before every money move. Sign-in by Apple, Google or passkey; no SMS codes; email code alone never unlocks the wallet.
- New-device cooling-off: reduced limits for 48 hours after a new device signs in, with an alert to the previous device and email.
- App integrity: Apple App Attest on API calls, certificate pinning, session tokens in the Keychain bound to the device, balances hidden in the app switcher, protection against look-alike recipient addresses.
- No private key, seed or recovery material is ever stored in the app, the database, logs, Sentry or support tools.

### 3.2 Admin keys (you)

| Key | Protects | Where it lives | Can it touch user funds? |
|---|---|---|---|
| Contract admin | Raising caps, un-pausing | 2-of-3 multisig on three hardware wallets stored in three places | No. Circle contracts have no admin withdrawal and no upgrade function. |
| Guardian | Pausing new deposits and joins, fast | One hardware wallet you carry | No. It can only pause. It cannot block claims, refunds or withdrawals. |
| Treasury | Team pilot funds | Separate 2-of-3 multisig | Team funds only. |
| Sponsor | Account reserves for new users | Cloud key service, non-exportable, small balance, topped up from treasury | No. |
| Fee payer | Network fees | Cloud key service, non-exportable, small balance, daily spend limit | No. It only wraps transactions the user already signed and that match a recorded intent. |
| Provider API secrets | Privy, DeFindex, Soroswap, SODAX, Morapay | Secrets manager, production separate from development | No. S1 proves the Privy app secret cannot sign alone. |

- Contract deployments are signed offline by the 2-of-3, from a reproducible build whose hash is recorded.
- GitHub, Apple, cloud, domain registrar and Privy dashboard: hardware security keys, no SMS fallback. GitHub organisation gets enforced two-factor, secret scanning with push protection, protected main branch, signed commits. (Two-factor enforcement and secret scanning are currently off on the organisation.)
- Being the only key holder protects against theft and malware. It does not protect against you being unreachable. Before public launch, a second and third person should each hold a key.

### 3.3 Circle contracts (the only custom code that holds money)

- One isolated contract instance per circle, deployed by a factory from a pinned code hash. No upgrade path over funded circles; fixes ship as a new version and old circles run to completion.
- Hosts can invite and propose terms. Nobody, including the host and Moolahub, can withdraw or redirect a pot. Payouts follow the fixed schedule and anyone can trigger them.
- Caps enforced on-chain: per contribution, per circle, and a global ceiling in the factory equal to the pilot cap.
- Pause stops new risk only. Claims and refunds always work.
- Asset pinned to the exact USDC contract. Storage lifetime is extended on every interaction and by a worker.
- Dependencies pinned to versions that include the 2026 fixes to the Soroban SDK and fixed-point maths library.
- Tests: unit, property-based and fuzz tests, invariant checks (entitlements always equal the balance held), and runs against a snapshot of mainnet state.

### 3.4 Backend

- Every money action follows one path: expiring intent, simulate and build, user approval on the phone, exact-envelope validation on the server, submit, reconcile. Idempotency keys throughout. An acknowledged submission is never treated as settled.
- The Stellar ledger is the source of truth for balances. The database is a rebuildable view with its own durable ingestion cursor.
- No endpoint can send money on its own. Staff tools are read-only for funds, with an audit log.
- Morapay webhooks are treated as hints: signature verified, duplicates dropped, then the order status is re-read through a signed request before anything changes.
- Identity data sits in a separate store with narrow access and a retention schedule. Sentry receives only scrubbed events.

### 3.5 What "mainnet only" means for testing

The release build is pinned to mainnet and rejects any other network at build, signing and submission. Automated tests run on a local in-memory ledger and against mainnet snapshots; these never ship and contain no fake figures in the app. The first live deployment of anything is on mainnet, with team wallets and amounts under one dollar.

---

## 4. Build phases and gates

Durations are estimates and depend mostly on vendors and counsel.

| Phase | What happens | Gate to pass |
|---|---|---|
| **0. Foundations** (about 1 week) | New private repo `moolahub` (iOS, API, workers, contracts, shared schemas, infrastructure). Organisation lock-down. Hardware wallets and security keys ordered. Key ceremony written and rehearsed. Cloud projects and secrets manager. Threat model. Vendor and counsel requests sent (section 8). Grant and audit-programme application started, because audit lead time is two to four months. | Lock-down checklist complete. |
| **1. Proving spikes** (about 2–3 weeks) | Throwaway code, team wallets, dust amounts on mainnet. See section 5. | **Gate A:** S1 passes all nine checks, or the wallet model changes before product code starts. |
| **2. Core platform** | API contract, database, intent engine, ledger ingestion and reconciliation, sponsor and fee services, asset registry. Design system and component library from the new brand. Onboarding, identity verification, wallet activation, Home, Wallet (send, receive, history). | A staff member completes onboarding to first received payment on a real iPhone. |
| **3. Money features** | In this order: Savings and Goals, GHS cash-in and cash-out, crypto swaps, stock tokens, circles (accumulation without yield, then rotation). Each ships only when its Phase 1 spike has passed. | Each feature's round trip works with team funds and reconciles to the cent. |
| **4. Hardening** | Independent review of the circle contracts before any participant funds. API penetration test. Key ceremony performed. Contracts deployed through the multisig. Pause drill, backup restore drill, Sentry scrubbing test. | No open critical or high findings. Drills pass. |
| **5. Internal mainnet readiness** | Staff use the release build with small amounts across every flow. Pilot cap set. | The ChatGPT plan's stage 1 checklist, plus counsel's written approval for the pilot. |
| **6. Invite-only pilot** | Team-funded cohort runs at least one full circle cycle. | Every balance and claim closed out and reconciled. |
| **7. Stabilise, audit, launch** | Fix pilot bugs, freeze a release candidate, external audit, fixes, retest, App Review, public rollout with limits. | Auditor sign-off. Regulatory approvals. Second and third key holders in place. |

---

## 5. Phase 1 spikes: pass or fail, in writing

**S1. Privy wallet on a real iPhone.** All of these must pass:

1. Create a user-owned Stellar wallet with no additional signers.
2. Sign a payment and have the network accept it.
3. Sign a smart-contract call (DeFindex deposit) and have it accepted.
4. Sponsored account creation, USDC trustline and fee-bump all work.
5. Sign in on a second, clean iPhone and sign again.
6. Export the key and use it in an independent Stellar wallet (independent exit).
7. Negative test: the server, holding every secret we have, cannot produce a signature.
8. Negative test: control of the user's email inbox alone cannot produce a signature.
9. The app decodes the transaction, shows its contents and computes the hash itself; a tampered transaction from the server is rejected.

If any fail and Privy cannot fix it in writing with a date: keep Privy for sign-in and move signing to a key created on the phone, with recovery split between the user's iCloud Keychain and Moolahub so neither can act alone.

**S2. DeFindex.** Deposit and withdraw one dollar. Withdraw once directly from the contract without DeFindex's API. Vault due diligence: who the Manager is, whether it is a multisig, whether the vault is upgradable, which pool it uses, whether that pool's backstop is funded, exit liquidity against our cap. *Fail means Goals launch holding plain USDC with yield switched off.*

**S3. Soroswap.** Quote, build, verify on device, swap, for each pair we intend to list. *Fail on a pair means that pair is not listed.*

**S4. SODAX stock tokens.** Buy and sell one token both ways to the same wallet. Trigger and observe a refund. Written confirmation that Ghana residents are eligible. Counsel's written view. *Fail on any means stocks are compiled out of the pilot build, not hidden behind a switch, because Apple rejects hidden features.*

**S5. Morapay.** After merchant verification: a 20 GHS cash-in and a cash-out on MTN, each reconciled on both the Mobile Money and Stellar sides. Late and duplicate webhook behaviour observed. Licensed entity identified. *Fail means SeevCash or Chipper Cash is assessed next; participants do not join until one ramp passes.*

**S6. Identity verification.** A real biometric check against the national database from an iPhone, with nothing retained beyond a reference and result.

---

## 6. The app

- Native Swift 6 and SwiftUI. Four tabs: Home, Save, Trade, Wallet.
- Every figure on screen comes from a live source. A new wallet starts empty. When a source is down, the last verified value is shown with its time, or "unavailable". No sample data, no placeholder charts.
- Confirmation screens show the exact amount, destination, fees, minimum received and expiry, taken from the decoded transaction.
- Dynamic Type, VoiceOver, light and dark appearance built into the component library from the start.
- Pilot builds carry the label "Private pilot · Mainnet · Real funds".
- Copy is calm and plain: sentence case, no hype, no promises about returns.

---

## 7. Risks you have accepted, and what contains them

| Choice | Risk | Containment |
|---|---|---|
| Privy wallets | Undocumented on iOS for Stellar; Privy's infrastructure and the sign-in method are the root of trust. | Gate A. Mandatory passkey MFA. On-device transaction checking. Named fallback. |
| Yield in the pilot | Underlying pool has had two incidents this year; funds could be lost or stuck. | S2 due diligence. Team funds only. Small caps. Tested direct exit. |
| Stock tokens in the pilot | Wrapped debt tokens with issuer mint risk; App Store and securities-law exposure. | S4 gate. Counsel's written view first. Geo-gating. Per-user cap. Full disclosure. |
| Morapay first | Unconfirmed licensing; real-money testing only. | S5 gate. Own replay protection. Fallback providers assessed in parallel if S5 stalls. |
| Pilot before external audit | Custom contracts hold real money unaudited. | Independent contract review in Phase 4. On-chain caps. Team funds only. No upgrade path. |
| Sole key holder | No one else can pause or recover if you are unavailable. | Guardian pause key. Documented procedure. More holders before public launch. |

---

## 8. What I need from you

**To start Phase 0**

1. Approval of this plan, or changes.
2. Logo files as vectors (SVG or PDF) and the name and licence of the wordmark typeface.
3. The app's bundle identifier. (Repo created as `Moolahubio/moolahub`, private.)
4. Four hardware wallets (three for the multisig, one for the guardian) and two hardware security keys ordered.
5. Choice of cloud provider, or my recommendation accepted in Phase 0.

**Requests only you can send (I will draft each one)**

- **Privy:** written confirmation of Swift signing, wallet MFA and key export for Stellar.
- **Morapay:** start business verification; ask which licensed entity stands behind the service, and for address and memo rules.
- **DeFindex:** the exact USDC vault address, its Manager, and whether it is upgradable.
- **SODAX:** integrator key; written eligibility for Ghana residents; the restricted-jurisdictions list.
- **Identity vendor:** written confirmation of a workflow connected to the national verification system that works from an iPhone.
- **Counsel:** registration under the virtual asset law for a non-custodial wallet; treatment of yield, rotating savings and stock tokens; whether a private invitation breaches the advertising directive; data protection registration; who the regulated party is in the Morapay flow.

**Before Phase 5**

- The pilot cap, cohort size and per-participant allowance.

---

## 9. Next step

On your approval I start Phase 0: create the empty private repo, lock down the organisation, write the key ceremony and threat model, and draft the six requests above. No mainnet transaction is sent in Phase 0.
