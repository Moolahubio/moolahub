# Proof record

**Date opened:** 20 December 2026 · Replaces the Stellar spike record.

Each proof is a short test with our own accounts. A proof passes only when every check is ticked and the evidence (transaction links, screenshots of settings, vendor replies) is recorded here. Nothing depends on a vendor behaviour until its proof has passed.

Rules for every proof:

- Throwaway code in a branch that is never merged into product code.
- Base Sepolia first. Mainnet only where stated, with the smallest workable amount, and only on the founder's go-ahead for that transaction.
- No secret appears in this file. Record identifiers and public addresses only.
- Before wiring anything, read the vendor's current documentation and note the page and date.

**Gate A** = proofs 1, 2 and 3. **Gate B** = proof 4.

---

## Proof 1: Sponsored, batched transaction from Swift through our relay

**Why:** Privy's Swift SDK cannot send sponsored or batched transactions itself. The whole money path depends on the relay pattern working, and on the relay being unable to alter what the user approved.

**Set-up:** Privy development app with gas sponsorship on for Base Sepolia; a minimal Swift app; a minimal relay.

- [ ] 1.1 User signs in and a wallet is created with the user as sole owner.
- [ ] 1.2 The Swift app produces an authorisation signature over a request containing two calls (approve test USDC, then a call to a test contract).
- [ ] 1.3 The relay forwards it with sponsorship on. Both calls execute in one transaction, or neither does.
- [ ] 1.4 The wallet held no ETH before or after.
- [ ] 1.5 The relay changes one byte of the request body and resends: Privy rejects it.
- [ ] 1.6 The relay replays the unchanged request: it is not executed twice. The idempotency key and expiry are inside the signed payload, and removing either makes Privy reject the request. Record what happens to a signed request that has no key.
- [ ] 1.7 The final transaction hash is obtained (webhook and polling both tried) and the indexer sees the same transaction.
- [ ] 1.8 The user's address is unchanged after sponsorship is first used. Record what code is at the address.
- [ ] 1.9 "Allow transactions from the client" is off, and a sponsored request made without our relay fails.

**If it fails:** build the sponsored operation ourselves (backend builds it, a paymaster sponsors it, the phone signs its hash), following Privy's documented native-mobile pattern. Re-run 1.2 to 1.7 on that path.

**Result:** not run · **Evidence:**

---

## Proof 2: Builder Code attributed

**Why:** attribution must be on every transaction from the first one, and Privy documents suffix support for React only.

**Set-up:** Builder Code registered on Base's dashboard.

- [ ] 2.1 The suffix for our code is generated with the standard library and matches the documented format (ends with the repeating `8021` marker).
- [ ] 2.2 A proof 1 transaction is sent with the suffix in the request the phone signs, using Privy's `experimental_data_suffix` field.
- [ ] 2.3 Base's attribution checker reports our code for that transaction. If the checker does not cover Base Sepolia, decode the operation by hand here and use the checker in 2.6.
- [ ] 2.4 The suffix is in the right place: at the end of the outer operation's data, not inside an inner call.
- [ ] 2.5 A contract call with the suffix behaves identically to one without.
- [ ] 2.6 One mainnet transaction confirms the same, and it appears in the attribution data we will report from.

**If it fails:** ask Privy for suffix support on the sponsored REST path (request 01). If not available, use the self-built path, where we control the outer data. That path is not settled (architecture, section 4) and is designed first. Re-run 2.2 to 2.6.

**Result:** not run · **Evidence:**

---

## Proof 3: Only the user can sign

**Why:** this is the property the whole design rests on. If it fails, the account layer is reconsidered.

- [ ] 3.1 Reading the wallet from Privy shows the user as owner and no additional signers. The owner field is a key quorum: read that quorum too, and confirm the user is its only member.
- [ ] 3.2 With the app secret alone, the server asks Privy to sign for the wallet: refused.
- [ ] 3.3 With the app secret and a stale or forged authorisation signature: refused.
- [ ] 3.3a With the app secret and a **live access token** of a user **without** MFA, ask Privy for the user's signing key. Expected to succeed. Record it: this is why MFA comes before any deposit.
- [ ] 3.3b The same for a user **with** MFA: refused. **If this succeeds, proof 3 fails.**
- [ ] 3.4 MFA is enrolled (passkey). A fresh sign-in by email code alone, on a new device, cannot sign: MFA is demanded.
- [ ] 3.5 Record exactly when MFA is re-demanded (the window after a successful check) and design around it.
- [ ] 3.6 From the Privy dashboard, try to add a signer to the user's wallet without the user: not possible. Record what the dashboard *can* do to a user.
- [ ] 3.7 Record the recovery path for a user who loses their passkey device, and confirm it is not weaker than MFA. Privy resets MFA only on Enterprise plans, so each user enrols two methods (passkey and authenticator app). Never email: a stolen inbox would then pass both checks.

**If it fails:** stop. Bring the result to the founder.

**Result:** not run · **Evidence:**

---

## Proof 4: Exit

**Why:** users must be able to leave with their funds without our app.

- [ ] 4.1 The hosted export page, opened from the Swift app, reveals the key only after MFA. Check whether Privy Home's own export does too; if not, it is switched off.
- [ ] 4.2 The key imported into an independent wallet controls the same address.
- [ ] 4.3 From that wallet, with its own gas, a USDC transfer succeeds.
- [ ] 4.4 From that wallet, a withdrawal from the savings vault succeeds without Privy (run with proof 5).
- [ ] 4.5 From that wallet, a circle claim succeeds without our backend (run once contracts exist).
- [ ] 4.6 Record what the address's delegated account code means for an independent wallet, and whether delegation can be removed.
- [ ] 4.7 The export page does not load third-party scripts and is served only from our domain.

**If it fails:** stop until Privy provides a working exit.

**Result:** not run · **Evidence:**

---

## Proof 5: Goals through Privy Earn

**Why:** most user funds will sit here.

**Where:** mainnet, a few dollars.

- [ ] 5.1 Record the exact vault address Privy uses for "Gauntlet USDC Prime" on Base and confirm it against the curator's own published address.
- [ ] 5.2 Deposit from the Swift flow through the relay: sponsored, single confirmation.
- [ ] 5.3 The position and accrued interest can be read directly from the chain and match what Privy reports.
- [ ] 5.4 Withdraw part, then all.
- [ ] 5.5 The 15% share is taken from interest only, never from principal. Record how and when it is paid.
- [ ] 5.6 Where the fee is paid: can it be the Treasury Safe? If it must be a Privy-created wallet, an authorisation key is added and a sweep to the Treasury Safe works.
- [ ] 5.7 The fee percentage cannot be changed later without the user-visible terms changing. Record what Privy allows.
- [ ] 5.8 Privy's written confirmation that its fee wrapper is audited, with the report.
- [ ] 5.9 Withdrawal directly from the contracts with an exported key (proof 4.4).

**If it fails:** Aave through Privy; or Goals hold plain USDC with no interest until resolved.

**Result:** not run · **Evidence:**

---

## Proof 6: A trade

**Where:** mainnet, a few dollars. USDC to cbBTC and back; USDC to ETH and back.

- [ ] 6.1 Quote requested with our 0.5% fee paid to the Treasury Safe.
- [ ] 6.2 Batch of three: exact approval to 0x's fixed spending contract, the swap, the balance check.
- [ ] 6.3 The phone verifies the first and third calls and the swap's target address.
- [ ] 6.4 The fee arrives at the Treasury Safe.
- [ ] 6.5 With the minimum set above what the swap returns, the whole batch reverts and no approval remains.
- [ ] 6.6 No allowance is left open after a successful trade.
- [ ] 6.7 The Builder Code is attributed on the trade.

**If it fails:** the fallback router, with the same three-call shape.

**Result:** not run · **Evidence:**

---

## Proof 7: Card funding

**Where:** mainnet; smallest purchase allowed; from a country inside the allowed area.

- [ ] 7.1 The checkout opens in a secure browser sheet with the destination address and asset fixed by our server and not editable.
- [ ] 7.2 Apple Pay is offered and works. Record whether Google Pay is offered in Safari.
- [ ] 7.3 USDC arrives on Base at the user's address. Record the time taken.
- [ ] 7.4 Record every fee and the rate, and compare with what was shown before paying.
- [ ] 7.5 Record what identity checks the provider ran, and at what amounts they increase.
- [ ] 7.6 Record the provider's country list against our allowed area.
- [ ] 7.7 Order status reaches our backend by signed webhook; the balance is credited only on arrival on-chain.
- [ ] 7.8 The provider accepts an address that has delegated account code.

**If it fails:** the other provider.

**Result:** not run · **Evidence:**

---

## Proof 8: Safes and timelock

**Where:** Base Sepolia rehearsal, then mainnet at Phase 4. Steps are in `docs/security/key-ceremony.md`.

- [ ] 8.1 All devices set up and each has signed once.
- [ ] 8.2 Admin, Treasury and Guardian Safes created; owners, threshold, and absence of modules and guards read from the chain.
- [ ] 8.3 Timelock deployed; roles read from the chain; deployer has none.
- [ ] 8.4 Admin queues, waits and executes one action; queues and cancels another.
- [ ] 8.5 Guardian pauses; Guardian cannot un-pause; Admin un-pauses.
- [ ] 8.6 Independent hash check performed for each signature and matched the device screen.
- [ ] 8.7 One signer replaced in a Safe.

**Result:** not run · **Evidence:**
