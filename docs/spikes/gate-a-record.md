# Phase 1 spike record

**Status:** Not started. No spike has run.

Each spike answers one question with evidence. A result is only recorded as **Pass** when the evidence column holds something another person could check: a transaction hash, a document reference or a dated written reply.

## Rules for every spike

- Team wallets and team funds only. No participant is involved.
- Amounts under one US dollar unless a provider's minimum forces more (Morapay: 20 GHS).
- The founder authorises each live transaction before it is sent.
- Spike code is throwaway. It lives in `spikes/` on its own branch, is never merged into product code and never ships.
- Secrets used in a spike come from the secrets manager or the developer's local environment. They are never committed.
- A failed check is recorded as **Fail** with what happened. It is not retried quietly until it passes.

---

## S1. Privy wallet on a real iPhone (Gate A)

**Question:** can a user-owned Privy wallet do everything the app needs on Stellar from native Swift, and is it safe against our own server and against a stolen inbox?

| # | Check | Evidence | Result | Date |
|---|---|---|---|---|
| 1 | Create a Stellar wallet whose only owner is the user, with no additional signers. Read the configuration back from Privy. | | | |
| 2 | Sign a USDC payment on the phone; the network accepts it. | | | |
| 3 | Sign a smart-contract call (DeFindex deposit); the network accepts it. | | | |
| 4 | Sponsored account creation, sponsored USDC trustline and a fee-bumped transaction all succeed with the user holding no XLM. | | | |
| 5 | Sign in on a second, freshly reset iPhone and sign a payment. | | | |
| 6 | Export the key and send a payment from an independent Stellar wallet. | | | |
| 7 | **Negative.** With every backend secret available, attempt to sign without the user. Must fail. | | | |
| 8 | **Negative.** With control of the user's email inbox only, attempt to sign in and sign. Must fail. | | | |
| 9 | The app decodes the transaction, shows its contents and computes the hash that Privy is asked to sign. A tampered transaction from the server is rejected. | | | |

**Pass:** all nine. **If any fail** and Privy gives no dated written fix: Privy remains for sign-in only; signing moves to a key created on the phone, with recovery split between the user's iCloud Keychain and Moolahub. Recorded as a new decision.

**Gate A outcome:** _pending_

---

## S2. DeFindex savings

**Question:** is there a USDC vault we can responsibly point pilot funds at, and can a user always get out?

| # | Check | Evidence | Result | Date |
|---|---|---|---|---|
| 1 | Deposit one dollar of USDC from a team wallet; shares received match the quote. | | | |
| 2 | Withdraw through the DeFindex API. | | | |
| 3 | Withdraw by calling the vault contract directly, without the API. | | | |
| 4 | Vault address, Manager and Emergency Manager identified. Manager is a multisig, or the vault is not upgradable. | | | |
| 5 | Underlying pool identified. Backstop status and withdrawable liquidity recorded on the day. | | | |
| 6 | Audit covering the deployed vault and strategy code identified, with date and scope. | | | |

**Pass:** all six. **If any fail:** Goals launch holding plain USDC with yield switched off, labelled honestly.

---

## S3. Soroswap swaps

**Question:** for each pair we want to list, does a quoted swap execute as quoted?

| # | Check | Evidence | Result | Date |
|---|---|---|---|---|
| 1 | Quote, build, verify on the phone (router, assets, recipient, minimum received), sign, submit. One row per pair. | | | |
| 2 | Received amount is at or above the minimum shown. | | | |
| 3 | A tampered build (different recipient or lower minimum) is rejected on the phone. | | | |
| 4 | Routing venues used by the quote are on our allowlist. | | | |

**If a pair fails:** it is not listed.

---

## S4. SODAX stock tokens

**Question:** can a Ghana resident lawfully buy and sell a stock token to and from their own Stellar wallet, and what happens when it goes wrong?

| # | Check | Evidence | Result | Date |
|---|---|---|---|---|
| 1 | Counsel's written view on offering these tokens to pilot participants in Ghana. | | | |
| 2 | Written confirmation that Ghana residents are eligible, with the restricted-jurisdictions list. | | | |
| 3 | Buy one token with USDC; it arrives in the same wallet as the exact expected asset and issuer. | | | |
| 4 | Sell it back to USDC. | | | |
| 5 | Trigger an expiry or refund and observe the funds return. | | | |
| 6 | Issuer account, its signers and any published reserve evidence recorded. | | | |

**Pass:** all six. **If any fail:** stock tokens are compiled out of the pilot build.

---

## S5. Morapay cash-in and cash-out

**Question:** does a small real cedi round trip settle correctly on both sides, and who is the regulated party?

| # | Check | Evidence | Result | Date |
|---|---|---|---|---|
| 1 | Merchant account verified for live use. | | | |
| 2 | Licensed entity behind the service identified in writing; counsel has seen it. | | | |
| 3 | Cash-in: 20 GHS by Mobile Money; USDC arrives at the team wallet from the expected source. | | | |
| 4 | Cash-out: USDC sent to the given address; cedis arrive on Mobile Money. | | | |
| 5 | Both legs reconcile: amounts, fees and references match on the provider side and on the ledger. | | | |
| 6 | Duplicate and late webhooks observed and handled without a double credit. | | | |
| 7 | Behaviour when the wallet has no USDC trustline recorded. | | | |

**Pass:** all seven. **If it stalls or fails:** assess SeevCash, then Chipper Cash. No participant joins until one ramp passes.

---

## S6. Identity verification

**Question:** can we verify a Ghana resident from an iPhone in a way the national identity rules allow?

| # | Check | Evidence | Result | Date |
|---|---|---|---|---|
| 1 | Vendor confirms in writing that its workflow verifies biometrically against the national database and is permitted under the current rules. | | | |
| 2 | A real verification completes from an iPhone. | | | |
| 3 | No image of the Ghana Card is captured or stored by us. We hold only a reference, a result, a tier and a date. | | | |
| 4 | Sanctions and politically-exposed-person screening returns a result for the same person. | | | |

**Pass:** all four. **If it fails:** assess the next vendor. No participant is onboarded without a passing workflow.
