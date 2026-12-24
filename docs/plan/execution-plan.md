# Moolahub on Base: execution plan

**Date:** 20 December 2026 · **Status:** Draft for founder sign-off · **Built on** `docs/architecture/base-architecture.md` (approved 20 December 2026). This replaces the Stellar plan.

The architecture says what is built. This says in what order, what must be true before each step, and who does it. There are no calendar dates here: each phase ends at a gate, and a gate passes on evidence, not on time.

---

## 1. Rules of the plan

1. **Proof before product.** Nothing is built on a vendor behaviour until it has been seen working with our own accounts and recorded in `docs/proofs/proof-record.md`.
2. **Testnet before mainnet, tiny before real.** Everything runs on Base Sepolia first. The first mainnet use of anything is with a few cents.
3. **The founder authorises every live transaction.** I prepare and explain; you sign. CI never submits to mainnet.
4. **A feature whose gate has not passed is left out of the build.** It is not hidden behind a switch.
5. **No sample data, ever.** Screens are built against real testnet state.
6. **Each phase ends with a written record:** what was checked, what failed, what was changed.

---

## 2. Gates

| Gate | Passes when | Unlocks |
|---|---|---|
| **A: Account layer** | Proofs 1, 2 and 3 pass (sponsored send from Swift, Builder Code attributed, server cannot sign for a user). Proofs 1 and 2 may pass on either the Privy-sponsored path or the self-built path. | Any product code |
| **B: Exit** | Proof 4 passes (key export, then a payment from an independent wallet). | Anyone other than the founder holding funds |
| **Goals** | Proof 5 passes, including Privy's written answer on the fee wrapper. | Goals in a build |
| **Market** | Proof 6 passes. | Market in a build |
| **Funding** | Proof 7 passes with one provider. | Card funding in a build |
| **Admin** | Proof 8 passes on Base Sepolia, then mainnet. | Mainnet contract deployment |
| **C: Pilot** | Section 8 checklist complete. | The team-funded pilot |
| **D: Public** | Section 10 checklist complete. | App Store release |

If proof 3 or proof 4 fails, work stops and the account layer is reconsidered with you. Every other proof has a named fallback in the proof record.

---

## 3. Phase 0: Foundations (in progress)

**Done:** old repositories archived; new private repository; organisation and repository lock-down; secret scanning in hook and CI; Xcode licence accepted; request drafts in `docs/requests/`; project scaffolding (contract workspace with pinned compiler and libraries, API skeleton with a health check only, Swift package, CI for each).

**Still open (yours)** — details in `docs/security/lockdown-checklist.md`:

- Two-factor with hardware keys on GitHub, Apple, domain registrar and company email; require it for the organisation.
- Restrict the "claude" GitHub App to this repository.
- Shut down the old deployments and rotate their credentials.
- Order four hardware wallets (two manufacturers) and two security keys.
- Create the Google Cloud staging and production projects, with billing alerts (`docs/decisions/0002-cloud-provider.md`).
- Send me: vector logo files, the wordmark typeface and its licence, the bundle identifier, the domain to use for links. **The bundle identifier blocks proof 1. The domain blocks the passkey checks in proof 3.** So does a paid Apple membership in the company's name, if there is not one already.

**New for Base (yours; step-by-step notes in `docs/setup/accounts.md`)**

| Account | Purpose |
|---|---|
| Privy: two apps, development and production | Account layer. Production app created now, left unused until Gate C. |
| Base dashboard | Register the Builder Code. |
| ~~Coinbase Developer Platform~~ | Skipped (founder, 23 December 2026). Only needed if Privy's sponsored path fails proof 1 or 2; attribution is reported from our own indexer instead. |
| Two node providers | Independent reads for the indexer. |
| 0x | Swap quotes. |
| MoonPay | Card funding. Allows buying in Ghana, Nigeria and Kenya, but not in Côte d'Ivoire, Senegal or Uganda (checked 23 December 2026). |
| Transak | On hold. Its country list does not include Ghana, Nigeria or Kenya, so it is not a working fallback there. Ask in writing first. |
| Safe | No account needed; created at the key procedure. |

**Mine**

- Done: send-ready drafts in `docs/requests/` (Privy, counsel, on-ramp providers, audit firms).
- Done: project scaffolding that needs no vendor: Swift package layout, contract workspace, API skeleton with no money endpoints, CI for build and tests.
- Done: step-by-step notes for each account in the table above (`docs/setup/accounts.md`).

**Exit:** accounts exist, requests sent, hardware ordered.

---

## 4. Phase 1: Proofs

Order matters. Each proof is small, uses throwaway code, and is recorded with evidence.

| Order | Proof | Where |
|---|---|---|
| 1 | Sponsored, batched transaction from a Swift test app through a relay | Base Sepolia |
| 2 | Builder Code attributed on that transaction | Base Sepolia, then one mainnet transaction |
| 3 | Server cannot sign without the user; stolen inbox alone cannot sign; wallet has no signers | Base Sepolia |
| 4 | Key export through the hosted page; payment from an independent wallet | Base Sepolia, then mainnet with cents |
| 8 | Safes and timelock created and exercised | Base Sepolia (mainnet at Phase 4) |
| 5 | Privy Earn deposit and withdrawal with the fee share | Mainnet with a few dollars (the vault is mainnet only) |
| 6 | 0x trade with fee and balance check, both directions | Mainnet with a few dollars |
| 7 | Card purchase delivering USDC on Base, with Apple Pay | Mainnet, smallest amount the provider allows |

Proofs 5 to 7 need mainnet because the vault, the liquidity and the card providers are not on testnet in a meaningful form. Each is your transaction, with your go-ahead.

**Exit:** Gate A and Gate B passed. Feature gates may pass later, each before its feature is built in.

---

## 5. Phase 2: Core

Built in parallel once Gate A passes.

**Contracts**

- Rotating circle, group pot, factory, balance check.
- Tests written first for the rules in the architecture: order signing, new-members-last, collection with a failing wallet, shortfall and debt, pull claims, pause behaviour, fee maximums, clock-based schedules.
- Invariant tests: a circle's records always equal the money it holds; no call sequence lets anyone but the recipient receive a round.
- Tests against the real USDC and vault code on a fork of Base.
- Static analysis in CI. Public verification scripted.

**Backend**

- API with sign-in verification, the intent and relay path, idempotency, per-user sponsorship limits.
- Indexer with two node providers, durable position, reorganisation handling.
- Reconciliation and alerts. Keeper. Eligibility (location and sanctions screening).

**iOS**

- Design system from the brand.
- Onboarding: sign-in, passkey MFA, wallet creation, consent.
- The transaction-checking module, tested with hostile inputs.
- Wallet: receive, send, activity.

**Web:** domain association for passkeys and links, key-export page, legal pages, status page.

**Exit:** on Base Sepolia, a new user can sign up, receive test USDC, send it, and see it settle; every action carries the Builder Code; the full contract test suite is green.

---

## 6. Phase 3: Features

Each is added only after its gate.

| Feature | Needs | Built |
|---|---|---|
| Goals | Goals gate | Deposit, withdraw, goal labels, interest shown from the vault |
| Circles | Phase 2 contracts | Create, invite, accept and sign order, collection, claim, debts and flags, group pots |
| Market | Market gate | Quote, confirm, trade, holdings |
| Card funding | Funding gate | Hosted checkout, order tracking, credit on arrival |

Also in this phase: notifications, support flow, statements, scam warnings, account deletion, local currency display, read-only mode.

**During this phase the audit is booked.** Lead times at busy firms were six to eight weeks at the time of research, so the booking is made here even though the audit happens after the pilot.

**Exit:** every feature works end to end on Base Sepolia (and on mainnet with tiny amounts where testnet cannot show it), in a TestFlight build used by the founder.

---

## 7. Phase 4: Mainnet readiness

1. **Key procedure** (`docs/security/key-ceremony.md`): rehearsed on Base Sepolia, then performed on mainnet. Admin, Treasury and Guardian Safes and the timelock exist and have been exercised.
2. **Deployment:** contracts deployed from a one-time key, verified publicly, roles handed to the timelock and Guardian, deployer left with nothing. Checked by reading the chain, not the deployment output.
3. **First circle on mainnet:** the founder's own wallets, one-dollar rounds, run to completion, including a deliberately missed payment.
4. **Monitoring live:** alerts for admin actions, unusual flows, wallet signer changes, gas credit, indexer lag, record mismatches.
5. **Incident drill:** pause, announce, investigate, un-pause, on mainnet with the test circle.
6. **Internal security review** of contracts, relay and the transaction-checking module, with findings fixed or recorded as accepted.
7. **Restore drill** for the database.

---

## 8. Gate C: before the pilot

- [ ] Gates A and B passed; each pilot feature's own gate passed.
- [ ] Phase 4 items 1 to 7 complete and recorded.
- [ ] The team's own pilot rules written down (section 12). Nothing in code enforces them.
- [ ] Counsel has answered, in writing, at least: whether the pilot may run from Ghana with users abroad, and what may be said to invitees.
- [ ] Privy's written answers received (convenience fee, limits, exit path).
- [ ] Terms, risk disclosures and privacy notice in the app, with consent recorded.
- [ ] Support inbox staffed and the circle dispute policy written.
- [ ] The app states plainly that the contracts have not been externally audited.

---

## 9. Phase 5: Team-funded pilot

- Invite-only, through TestFlight. Team members and people the team knows.
- No limits in contracts or code. The team keeps to its own rules (section 12) and carries any loss.
- A weekly written review: defaults, failed actions, support requests, reconciliation differences, gas spend, attribution coverage.
- Any loss-of-funds bug, or any unexplained reconciliation difference, pauses new circles until understood.

**Exit:** at least one rotating circle and one group pot completed by people other than the founder; no unresolved money discrepancy; pilot review written.

---

## 10. Phase 6: Audit and public launch (Gate D)

- [ ] External audit complete; every high and medium finding fixed and re-checked.
- [ ] Fixed contracts deployed as a new implementation for new circles. Pilot circles run to completion on the old one.
- [ ] Second and third key holders in place; no single person can act as Admin. Their identities are not recorded here.
- [ ] Bug bounty published.
- [ ] Counsel's written view for each launch country.
- [ ] App Store review passed, with availability limited to cleared countries.
- [ ] Incident procedure rehearsed with the new key holders.

---

## 11. Later

Stocks and ETFs in Market, cedi Mobile Money, automatic saving, priced payout slots. Each starts with its own proof and, where regulated, counsel's view.

---

## 12. Pilot rules (the team's own; not in code)

Decided on 21 December 2026: there are no pilot limits in the contracts, the API or the app. The contracts behave in the pilot exactly as they will after launch, so what is tested is what ships. The team limits the pilot itself and carries any loss from bugs.

What that means in practice:

- Nothing in code stops an invitee from creating a large circle or depositing a large amount. The only controls are who is invited and what they are asked to do.
- A bug in an unaudited contract can lose everything in the affected circle or pot. That loss is the team's.
- An invitee who exports their key can act outside the app regardless.

What is still written down before Gate C, because it costs nothing and is how the team "limits it ourselves":

1. Who is invited, and that each has been told the contracts are unaudited and that the team, not Moolahub's users, is funding the test.
2. The amounts the team intends to use, as a guideline for invitees.
3. Who covers an invitee if their own money is lost to a bug.

One limit stays in the contract because it is a product rule, not a pilot limit: a circle has 3 to 12 members, so that collection always fits in one transaction.

---

## 13. Who does what

| You | Me |
|---|---|
| Create vendor accounts; hold every credential | Step-by-step notes for each; I never see passwords or secrets |
| Buy and hold hardware wallets; sign every Safe transaction | Prepare each transaction, the independent check, and a plain explanation of what it does |
| Send requests to Privy, counsel, providers and auditors | Drafts, and reading the answers against the design |
| Authorise each live transaction | Everything on testnet; all code, tests and documents |
| Product and legal decisions | Options with a recommendation, and the consequence of each |

---

## 14. Decisions

**Made on 21 December 2026** (recorded in `docs/decisions/0004-pilot-and-operations.md`):

| Topic | Decision |
|---|---|
| Pilot limits | None in contracts or code. The team limits the pilot itself and accepts any loss. |
| Cloud provider | Google Cloud. |
| GitHub plan | Free plan. Main branch is protected by convention only. |
| Pilot countries | Any country that is not sanctioned, except the US and all of Europe (the EU, the UK, Switzerland and the rest of the continent). Confirmed 22 December 2026. |
| Future key holders | Not disclosed. Never recorded in this repository. |

**Still needed from you**

1. Bundle identifier (blocks proof 1) and link domain (blocks the passkey checks in proof 3). Both block Gate A.
2. Whether the company already has a paid Apple Developer membership as an organisation. Proof 3 needs one.
