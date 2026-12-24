# Threat model

**Date:** 20 December 2026 · **Design:** `docs/architecture/base-architecture.md` · Replaces the Stellar threat model.

Reviewed whenever a change touches signing, money movement, contracts, admin roles or the asset registry. A control marked **(to prove)** depends on a proof in `docs/proofs/proof-record.md` and is not relied on until that proof passes.

## 1. What we protect

1. **User funds:** USDC and other assets in user wallets, in the savings vault, and in circle contracts.
2. **User signing authority:** the ability to sign as a user.
3. **Admin authority:** the ability to change settings or pause.
4. **Moolahub's own funds:** fees in the Treasury Safe, gas credits, the keeper's balance.
5. **Personal data:** sign-in identifiers, circle membership, activity.
6. **Truthfulness of the app:** what a user is shown is what is true and what they sign.

## 2. Who is trusted for what

| Party | Trusted for | Not trusted for |
|---|---|---|
| The user's phone and our app binary | Checking what is signed | — |
| Privy | Holding key shares; signing only on the user's authorisation | Deciding what is signed |
| Moolahub API | Building requests; relaying; read models | Moving money. A fully compromised API must not be able to. |
| Circle contracts | Holding circle funds by fixed rules | — |
| Admin Safe and timelock | Settings for future circles | Touching member funds (no such function exists) |
| Morpho vault, 0x, card provider, Circle, Base | Their own function | Anything else. Each has a failure row below. |

## 3. Threats and controls

### A. User accounts and signing

| # | Threat | Controls | What remains |
|---|---|---|---|
| A1 | Attacker takes over the user's email or Apple/Google account and signs in. | Passkey MFA required before any money move. No SMS. Email code only with MFA. **(to prove, 3)** | A user who loses both sign-in and passkey device needs recovery; recovery must not be weaker than MFA. |
| A2 | Our backend or a leaked Privy app secret signs as a user. | User is sole wallet owner; no additional signers; no quorum including us. Wallet configuration read at activation and on a schedule; alert on any signer. **(to prove, 3)** | Trust in Privy's enclave. |
| A3 | Our backend, or someone who has taken it over, uses the app secret with a user's live access token to get that user's signing key from Privy (`/v1/wallets/authenticate`). | MFA is mandatory before the first money move; Privy then also demands an MFA token. Backend never stores or logs access tokens. Money actions use a per-request authorisation signature made on the phone. **(to prove, 3)** | **A user without MFA is exposed.** They must not hold funds: the app shows no deposit address until MFA is on. |
| A4 | Stolen unlocked phone. | Face ID before every money action; passcode fallback disabled for money actions where the system allows; session expiry. | Coerced use. |
| A5 | User exports their key and loses it or imports it into a malicious wallet. | Export is behind MFA and a plain warning. Privy's own export site stays off unless it is shown to demand MFA **(to prove, 4)**. We cannot protect an exported key and say so. | Accepted. |
| A6 | The user's address is re-pointed to malicious account code (EIP-7702). | Only Privy's enclave signs delegation, and only to its audited account implementation. Our app never requests a delegation signature. Monitor each wallet's code for change. | Trust in Privy. An exported key can be mis-delegated by another wallet (A5). |
| A7 | Privy is unavailable. | Read-only mode. Export path proven before anyone else holds funds. **(to prove, 4)** | Users cannot move funds during an outage. Accepted (architecture 17). |
| A8 | Privy staff or our dashboard users freeze or delete a user. | Dashboard access restricted, hardware-key login, actions logged and alerted. | Trust in Privy. |

### B. The relay and backend

| # | Threat | Controls | What remains |
|---|---|---|---|
| B1 | API sends the phone a request that differs from what the user asked. | The phone decodes every call and checks target, function and arguments against the compiled-in registry. The confirmation screen is built from the decoded calls. Anything unrecognised is refused. | A bug in the checking module. It is the most tested code in the app. |
| B2 | API alters a request after the user approves it. | The authorisation signature covers the exact request body. Privy rejects a changed body. **(to prove, 1)** | — |
| B3 | Request replayed, or sent on another network. | Chain fixed in the signed body and checked on the phone. Idempotency key and short expiry, both inside the signed payload so the relay cannot drop them. **(to prove, 1)** | Privy keeps idempotency keys for 24 hours. No protection is documented for a request without one. |
| B4 | Sponsored gas drained by abuse. | Client-initiated sponsorship off; only our intent templates are relayed; per-user daily limits; Apple app attestation; alert on spend rate; prepaid credits bound the loss. | Cost up to the prepaid balance. |
| B5 | Forged webhook from "Privy" or a provider. | Signatures verified. Webhooks are hints only; state changes come from the chain. | — |
| B6 | Database or cloud account compromise. | No keys or tokens that move user money exist there. Private network, least privilege, audit logs, hardware-key login. | Personal data exposure; false read models until rebuilt from chain. |
| B7 | A node provider returns false data. | Two independent providers; disagreement raises an alert and holds *settled* status. | — |
| B8 | A reorganisation reverses something we showed. | Pending, settled and final are distinct. Nothing irreversible off-chain happens before final. | — |
| B9 | Double submission from retries. | Idempotency keys; one relay per intent. | — |
| B10 | Malicious dependency. | Exact pins and lockfiles; automated alerts; minimal dependencies in the checking module and contracts. | — |
| B11 | Secret committed to the repository. | Pre-commit and CI scanning; secrets only in the cloud secret store. | — |
| B12 | Keeper key stolen. | It can only call functions anyone can call. It holds only its own gas money. | Loss of that gas money. |
| B13 | Staff console misuse. | Read-only for funds; every action logged. | — |

### C. The app

| # | Threat | Controls | What remains |
|---|---|---|---|
| C1 | Fake circle address supplied to the phone. | The phone recomputes a circle's address from the compiled-in factory, implementation and the circle's terms. An address that does not match is refused. | — |
| C2 | Fake token shown as a real asset. | Assets are identified by compiled-in contract address. Remote configuration can remove an asset, never add one. | — |
| C3 | Unlimited or stray token approvals. | Approvals are exact: the trade amount, or a circle's total commitment. The app shows and can revoke open approvals. | — |
| C4 | Address poisoning or mistyped recipient. | Full address shown; first-time recipient warning; internal sends by verified handle; no copying from activity history without the same check. | User error. |
| C5 | Phishing through fake invite links. | Links open only on our own domain association; terms are read from the chain, not from the link. | Fake apps outside the App Store. |
| C6 | Tampered app or jailbroken device. | App attestation on API calls; no secrets in the binary. | A modified client can still only sign with its own user's approval. |
| C7 | Sensitive data shown or logged. | Balances hidden in the app switcher; no amounts in lock-screen notifications; error reports stripped of personal and financial data. | — |
| C8 | Release build pointed at a test network or a different contract set. | Network and addresses compiled in; release builds refuse anything else. | — |

### D. Contracts

| # | Threat | Controls | What remains |
|---|---|---|---|
| D1 | Bug lets funds be taken or stuck. | Small contracts; no upgrades; isolated instance per circle; unit, randomised, invariant and fork tests; internal review before pilot; external audit before public launch. | **Unaudited during the pilot, with no limit in code. Accepted (decision 0004).** Loss is bounded only by what the team and its invitees put in. |
| D2 | Admin or organiser withdraws or redirects funds. | No such function. Recipient per round is fixed at start. | — |
| D3 | Re-entrancy or call-order tricks. | State updated before transfers; guards on every external entry; USDC and the vault are the only external calls. | — |
| D4 | Accounting skewed by tokens sent directly to a circle. | Internal accounting; balances are never used as the record. | Stray tokens stay unclaimed. |
| D5 | One failing wallet blocks collection or payout. | Collection handles each member separately and continues on failure. Payouts are claimed, not pushed. | — |
| D6 | Pause used to trap funds. | Pause stops new circles, joins and collections only. Claims, refunds and exits always work. | — |
| D7 | Fee raised on a running circle, or above reason. | Fee fixed at creation. Hard maximum in code. Changes through the timelock. | — |
| D8 | Rounding or share-price manipulation in the group pot. | Members' holdings are recorded in vault shares; rounding always favours the pot; minimum first deposit. | — |
| D9 | Schedule manipulated. | Clock time, with periods of days; the network's small timestamp tolerance is irrelevant at that scale. | — |
| D10 | Member revokes their approval or empties their wallet. | Treated as a missed payment: debt recorded, flag raised. | The round's recipient is short. Accepted (trust only). |
| D11 | The USDC issuer freezes a circle contract's address. | None possible. | Funds in that circle are stuck. Accepted; inherent to USDC. |
| D12 | The vault loses value or cannot pay out at once. | Claims settle against what is there; members can take vault shares directly. Vault chosen for conservative collateral. | Loss of principal is possible and disclosed. |
| D13 | Trade returns less than shown. | Exact approval to 0x's fixed spending contract; on-chain minimum-balance check in the same atomic batch. | Slippage within the shown bound. |
| D14 | Wrong 0x contract approved. | Spending contract address compiled in; the swap contract itself is never approved. | — |
| D15 | Malicious factory settings. | Settings change only through the 48-hour timelock, are bounded by hard maximums, and affect new circles only. | — |
| D16 | Deployer key retains power. | Deployer is given no role; verified by reading the chain after deployment. | — |
| D17 | Trailing Builder Code data changes behaviour. | Contracts ignore trailing data; tested. | — |

### E. Admin and operations

| # | Threat | Controls | What remains |
|---|---|---|---|
| E1 | One admin key stolen. | 2-of-3 Safe; devices from two manufacturers in three places. | — |
| E2 | Two admin keys stolen, or the founder coerced. | 48-hour timelock, alerts on every queued action, Guardian pause. Admin cannot reach member funds in any case. | Hostile settings for future circles after 48 hours if unnoticed. |
| E3 | Safe signing screen shows one thing and signs another. | Hash recomputed with an independent tool on a second device; simulated; compared with the hardware wallet's screen. Delegate-calls refused unless individually justified. | — |
| E4 | A Safe add-on module grants hidden powers. | No modules or guards installed. Checked on-chain on a schedule. | — |
| E5 | Guardian key stolen. | It can pause and extend a grace period within a fixed bound. It cannot un-pause, change settings or touch funds. Admin un-pauses and replaces it. | Nuisance pauses. |
| E6 | Founder unavailable (sole key holder). | Written recovery instructions; Guardian can pause; running circles need no admin to complete. | No settings changes or un-pause until resolved. **Closed before public launch.** |
| E7 | Treasury drained. | 2-of-3 Safe. Holds fees only, never user funds. | Loss of fees. |
| E8 | Vendor dashboard takeover (Privy, cloud, on-ramp, GitHub, Apple, domain). | Hardware-key login everywhere; minimal seats; alerts on configuration change. Domain: registrar lock and DNSSEC, since the domain anchors passkeys and links. | — |
| E9 | Privy's fee wallet for Goals is controlled by the app secret alone. | An authorisation key is added to it; swept to the Treasury Safe. **(to prove, 5)** | — |

### F. Third parties and the network

| # | Threat | Controls | What remains |
|---|---|---|---|
| F1 | Base stalls. | Read-only mode; clock-based schedules; bounded grace extension by the Guardian. | Delay. |
| F2 | Base is upgraded with no delay in a harmful way. | None in our control. Monitor announcements. | Accepted; inherent to Base. |
| F3 | USDC paused or a user's address frozen. | Pull claims isolate the effect to that address. | That user's funds are frozen by the issuer. |
| F4 | Card provider fails after taking payment. | Balance credited only on arrival on-chain; order status shown; the provider's support path linked. | Dispute is between user and provider. |
| F5 | Card fraud and chargebacks. | The provider is the merchant and carries its own checks. | Provider may ban a user. |
| F6 | 0x returns a hostile route. | D13 bounds any route. | — |
| F7 | Price feed wrong or stale. | Display only, with its time. Trades use the live quote and on-chain minimum. | — |
| F8 | Sponsorship provider down. | Actions queue with a clear message; nothing is half-done because batches are atomic. | Delay. |

### G. People and circles

| # | Threat | Controls | What remains |
|---|---|---|---|
| G1 | A member takes an early payout and stops paying. | Invite-only; automatic collection; new members last; debts recorded; account flagged and barred. | **The shorted member carries the loss. Accepted (trust only, no identity checks).** |
| G2 | The same person returns under a new account. | New accounts go last in any circle. | With no identity checks, flags can be shed. Accepted. |
| G3 | Fake accounts built up with small completed circles to earn early slots. | Completion counts weighted by amount is a later option. | Accepted during the pilot. |
| G4 | Strangers recruited into circles by a scammer. | No public directory; warning at joining; the organiser has no special access to money. | Social engineering. |
| G5 | Users believe Moolahub guarantees payouts or returns. | Plain statements at joining and at deposit; no promises in copy. | — |

### H. Rules and privacy

| # | Threat | Controls | What remains |
|---|---|---|---|
| H1 | Service reaches a blocked country or a sanctioned person. | App Store availability; API location checks; wallet sanctions screening; the card provider's own rules. | Location can be disguised. |
| H2 | Operating or promoting without a required licence. | Counsel's written view before the pilot and before each launch country; private invitations only. | **Open until counsel answers.** |
| H3 | Money laundering through sends and circles. | Sanctions screening, monitoring of unusual flows. | No identity checks of our own. For counsel. |
| H4 | Personal data misuse or breach. | Collect the minimum; retention rules; deletion in-app; processors listed. | Privy holds identifiers in the US. |
| H5 | Public chain reveals a user's activity. | Never publish the link between a person and an address; handles resolve only for signed-in users. | Anyone who learns an address can see its history. |

## 4. Accepted risks

D1, D11, D12, E6 (until public launch), F2, G1, G2, G3, A7 and H2 (until counsel answers) are accepted knowingly. They are listed with their reasons in section 17 of the architecture.

## 5. When something goes wrong

1. **Pause** new activity if contracts may be involved (Guardian).
2. **Tell users** in the app and on the status page what is known.
3. **Investigate** from chain data and logs; preserve evidence.
4. **Fix**, review, and for contracts deploy a new implementation for new circles.
5. **Un-pause** (Admin), then write up what happened and what changed.

Report a vulnerability: `SECURITY.md`.
