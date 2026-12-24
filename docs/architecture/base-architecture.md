# Moolahub on Base: architecture

**Date:** 19 December 2026 · **Status:** Approved by the founder on 20 December 2026 · Supersedes the earlier Stellar design.

This is the complete design. The order of work is in `docs/plan/execution-plan.md`. Vendor facts were read from current documentation on 19 December 2026; anything not yet proven is listed in section 16 and must be proven before code depends on it.

---

## 1. Decisions this design is built on

| Topic | Decision |
|---|---|
| Network | Base mainnet (chain 8453) only. Base Sepolia for development. |
| Starting point | Blank slate. Nothing reused from the archived repositories. |
| Account layer | Privy: sign-in, embedded wallet, gas sponsorship. |
| Gas | Sponsored for every in-app action. Users never hold ETH. |
| Contract ownership | Safe multisigs, behind a timelock. No single address owns anything. |
| Attribution | Base Builder Code on every transaction from day one. |
| Features | Goals, Circles, Market, Wallet. |
| Goals yield | Gauntlet USDC Prime (Morpho) through Privy Earn. |
| Circles | Rotating circle and pooled group pot. Two custom contracts. |
| Circle protection | Trust only: no deposits. Payout order agreed and signed by every member. |
| Market | Crypto only at launch. Stocks and ETFs in a later release. |
| Fees | 15% of interest earned; 1% of each rotating payout; 0.5% per trade; card fees passed through; gas and transfers free. |
| Funding | Card, Apple Pay and Google Pay. Available everywhere except the US, Europe (including the UK) and sanctioned countries. |
| Identity | No identity check by Moolahub. Sanctions screening, plus the card provider's own checks. |
| Rollout | Team-funded invite-only pilot, then external audit, then public launch. |
| Pilot limits | None in contracts or code. The team limits the pilot itself and carries any loss from bugs. Contracts behave in the pilot exactly as they will after launch. |
| Admin keys | Founder alone for now: 2-of-3 across three hardware wallets. |

---

## 2. System overview

| Part | What it is | Holds user money? |
|---|---|---|
| iOS app | Native Swift and SwiftUI. Privy Swift SDK for sign-in and signing. | No. Keys are in Privy's enclave under the user's control. |
| Moolahub API | TypeScript service. Builds transactions, relays them to Privy for sponsored sending, serves read models. | No. Cannot sign for a user who has MFA on (section 3). |
| Workers | Indexer, reconciliation, keeper, notifications, pricing. | No. The keeper holds a little ETH for its own gas. |
| Circle contracts | Rotating circle and group pot, deployed per circle by a factory. | **Yes.** The only custom code that holds money. |
| Safes and timelock | Admin, Guardian and Treasury Safes. | Treasury holds Moolahub's fees only. |
| Privy | Wallet infrastructure, gas sponsorship, Earn. | Holds key shares, not funds. |
| Morpho vault | Gauntlet USDC Prime. Where Goals and group pots earn. | Yes (third party, audited). |
| 0x | Swap routing for Market. | No. |
| Card on-ramp | MoonPay or Transak, chosen by a live test. | During purchase only. |

### How any money action flows

1. The user taps an action. The app asks the API for an **intent**: the exact calls to make, with an expiry.
2. The app **checks the calls itself** against addresses and function definitions compiled into the app, and builds the confirmation screen from what it decoded.
3. The user confirms with Face ID. The app produces a Privy **authorisation signature** over the exact request.
4. The API forwards that request to Privy with sponsorship switched on. The API cannot change it, because the signature covers the request body.
5. Privy sends it. The indexer sees it on-chain. The app shows *pending*, then *settled*.

Privy's Swift SDK cannot send a sponsored transaction or batch calls on its own; Privy's documentation says to relay through the server. Steps 2 and 3 are what stop that relay from becoming a point of control over user funds.

---

## 3. Account layer (Privy)

**Sign-in.** Sign in with Apple, Google, or a passkey. Email code is allowed only together with MFA. No SMS.

**Wallet.** One embedded wallet per user, created by the app, owned solely by the user. No additional signers and no key quorum that includes Moolahub. The API reads each wallet's configuration at activation and on a schedule, and alerts if a signer ever appears.

**MFA is mandatory before the first money move.** Privy's own guidance is that account access is wallet access, so a stolen inbox would otherwise be a stolen wallet. Passkey MFA is enrolled during onboarding.

**One address.** Privy's sponsorship upgrades the user's own address in place (EIP-7702). There is no second "smart account" address to confuse deposits.

**Rules for our backend**

- It never asks Privy for a user signing key and never stores a user's access token beyond the request that carried it. This matters: Privy's API returns a user's signing key to anyone holding both our app secret and that user's live access token. Only the user's MFA stops it, which is why MFA is mandatory and why the API must never log or keep a token.
- Access tokens and the app secret are handled by separate services where possible, so one compromise does not yield both.
- It relays only requests carrying the user's authorisation signature.
- "Allow transactions from the client" is off in Privy, so sponsored gas can only be spent through our relay, which only relays our own intent templates.
- Who can freeze or delete users in the Privy dashboard is restricted and logged, since that blocks sign-in.

**Recovery and exit**

- New phone: sign in again and pass MFA.
- Key export is not native on iOS. We host a small web page for it and open it inside the app. It works only while Privy is online. Privy's own site (Privy Home) also offers export and is on by default for apps with email or Google sign-in; whether it demands MFA is not documented, so it stays off unless proof 4 shows that it does.
- If Privy is down, users cannot move funds until it returns. This is a known limit of the design (section 17).

**What Privy cannot do, and what we do instead**

| Privy limit | Design response |
|---|---|
| No scheduler; no weekly spending limits | Recurring contributions are enforced by the circle contract (section 6), not by a server-side signer. |
| A server signer would bypass the user's MFA | We add no server signers. |
| No stocks product; no cedi on-ramp | Separate providers (sections 7 and 8). |
| No documented Builder Code support in Swift. Its REST schema has an `experimental_data_suffix` field, but no page explains it. | We test that field first and must prove where the code lands (section 4). |

---

## 4. Builder Codes

A Builder Code is a short identifier registered on Base's dashboard. Attribution works by appending a fixed suffix to the end of a transaction's data; indexers read it afterwards. Contracts ignore it. It gives analytics and eligibility for future rewards. Today the on-chain registry is paused and there are no payouts, and Base's dashboard shows only trading and lending volume, so we also run our own analytics on the attribution data.

**The open question.** With sponsored sending, Privy wraps our calls inside a larger operation. The suffix must end up at the end of that outer operation to count. Privy documents this for React only. Its published REST schema (read 23 December 2026) lists an `experimental_data_suffix` field on both the single and the batched send, next to `sponsor`, but nothing says where the suffix lands or whether it is supported. The user's signature covers the whole request, so the suffix must be in the request the phone signs; the relay cannot add it afterwards.

**Order of preference**

1. Privy's `experimental_data_suffix` field, if proof 2 shows it works and Privy confirms it is supported. Simplest.
2. If not: we build the sponsored operation ourselves. The backend builds it with the suffix in the right place, a paymaster sponsors it, and the phone signs it. More work, full control. **This path is not settled.** Privy's documented native-mobile pattern uses EntryPoint 0.7 and creates a second address, which breaks the one-address rule in section 3, and Coinbase's paymaster supports EntryPoint 0.6 only. A route that keeps the user's own address looks possible but needs a paymaster that supports 0.7. It is worked out only if the first path fails.

This is the first thing proven on Base Sepolia, before any product code, using Base's attribution checker. Contracts are written to tolerate trailing data.

---

## 5. Goals

**What the user sees.** Named goals with a target and optional date. Money in goals earns interest. A goal date is a target, not a lock.

**How it works**

- Each wallet has one position in the Gauntlet USDC Prime vault, through Privy Earn. Goals are labels over that position, stored in our database and measured in vault shares.
- Deposit and withdraw at any time. Each is a single sponsored transaction the user confirms.
- "Unallocated savings" is whatever is in the vault and not assigned to a goal.
- No custom contract. Funds go from the user's wallet into the vault and back.

**Why this vault.** It lends USDC only against Bitcoin and Ether collateral, has a seven-day delay on risky changes, takes no curator fee, and had no recorded loss in 2025–26. About 4.5% a year at the time of writing, which is roughly 3.8% to the user after Moolahub's 15% share of the interest. Variable, not guaranteed.

**Risks stated to users:** returns vary; withdrawals can queue if the lending market is fully used; the collateral is concentrated in Coinbase-wrapped Bitcoin; the USDC issuer can freeze an address.

**Not at launch:** automatic recurring saving. Reminders and one-tap deposits instead. An on-chain auto-save allowance is a later addition.

---

## 6. Circles

Two products, two contracts. Each circle is its own isolated contract instance, created by a factory from a fixed implementation. Instances cannot be upgraded. Nobody, including the organiser and Moolahub, can withdraw or redirect a circle's money.

### 6.1 Rotating circle

Each round every member contributes the same amount, and one member receives the pot.

**Setting up**

1. The organiser chooses: contribution amount, period (weekly, fortnightly or monthly), members (3 to 12), and the payout order.
2. Every member accepts on-chain. Accepting records agreement to the exact terms and order, and approves the circle to collect that member's total commitment from their wallet over time.
3. The circle starts only when everyone has accepted. If the deadline passes first, it is cancelled. No money has moved, so nothing needs refunding.
4. Members with no completed circle must come after members who have one. The factory keeps the count and enforces this. If everyone is new, any agreed order is allowed.

**Each round**

1. On the due date, anyone can trigger collection. Our keeper does it. The contract pulls each member's contribution from their wallet.
2. A member whose wallet is short has a grace period (three days) to top up. Collection is retried, or they pay manually.
3. The pot, less the 1% fee, becomes claimable by that round's recipient. They claim it, or the keeper delivers it to them. It can only go to the recipient.

**When someone does not pay** (trust only, so there is no deposit to draw on)

- The round pays what was collected. The shortfall is recorded on-chain as a debt from the defaulter to that round's recipient.
- If the defaulter has not yet had their turn, their debts are paid out of their own payout first.
- If they have already had their turn, the recipient carries the loss unless the defaulter pays later. Late payment goes straight to the person who was shorted.
- The defaulter is flagged across Moolahub and cannot join new circles until debts are cleared.
- Moolahub does not guarantee payouts. This is stated at joining.

**Other rules**

- No leaving after the start. Before the start, anyone can decline.
- Schedules use clock time, never block numbers (Base changed block speed in 2026).
- If Base stalls during a grace period, the Guardian can extend that grace by a bounded number of days. This is the only schedule power any admin has.
- A circle has 3 to 12 members. That is a product rule, fixed in the contract so collection always fits in one transaction. There is no cap on contribution amounts.

### 6.2 Group pot

Members save toward a shared target. Each member's money stays their own; it is held together and earns interest.

- Members contribute any amount, any time until the end date. An optional schedule sends reminders.
- The contract places contributions in the same Morpho vault and records each member's share of it.
- At the end date each member claims their own money and interest, less 15% of the interest.
- Leaving early returns what you put in. Interest you had earned stays in the pot for the others. There is no charge on your own money.
- If the vault is short of ready cash, a member can take their vault shares directly instead of waiting, so nobody is stuck behind our contract.
- If the vault has lost value, claims are settled against what is actually there. There is no guarantee of principal.

### 6.3 What protects a circle when there are no deposits and no identity checks

- Circles are invite-only. There is no public directory of circles to join.
- Automatic collection removes forgetfulness, the most common cause of missed payments.
- New members go last.
- Debts and flags follow an account across circles.

This is thin protection against a determined bad actor who is invited into a group. See section 17.

---

## 7. Market

**At launch:** Crypto only. Bitcoin (as cbBTC) and Ether, bought and sold against USDC. Assets are identified by contract address compiled into the app, never by name or ticker; fake look-alike tokens exist on Base.

**How a trade works**

1. The API asks 0x for a quote with our 0.5% fee included.
2. The trade is three calls sent as one, all-or-nothing:
   - approve exactly the amount being sold, to 0x's fixed spending contract;
   - the swap;
   - a balance check that cancels everything if the user ends up with less than the minimum shown.
3. The app can fully check the first and third calls. The swap call in the middle is 0x's own routing data and cannot be read on the phone, so the other two bound it: the most that can leave is the amount approved, and the least that must arrive is enforced on-chain.

The balance check is a third small contract. It holds no money and has no owner.

**Listing rules for adding an asset:** issuer-confirmed address, deep liquidity, no unusual token behaviour, a clean test trade both ways, counsel's view where the asset is a regulated instrument.

**Later: Stocks and ETFs.** Coinbase's tokenised stocks are live on Base; about fifteen names trade well at small sizes. They are trust certificates, not shares, and US persons are excluded. The asset registry already carries a sector field, so adding them is a listing decision plus legal clearance, not a redesign. Nothing about them appears in the app until then.

**Prices shown** come from a licensed market-data feed and on-chain price feeds, labelled with their time. The price used to confirm a trade is always the live quote.

---

## 8. Wallet

**Add money**

- Card, Apple Pay or Google Pay through a hosted checkout from the on-ramp provider, opened in a secure browser sheet. The server fixes the destination to the user's own wallet and the asset to USDC on Base.
- The provider runs its own identity checks and takes its own fee (roughly 3–4.5% on cards), shown before the user pays. We add nothing.
- Balance is credited only when the USDC arrives on-chain.
- Or receive USDC on Base from any wallet or exchange, by address or QR code.
- Google Pay appears only if the provider's checkout offers it in Safari; to be confirmed in the live test.

**Send.** To another Moolahub user by name, or to any Base address. Free. Full-address confirmation and a warning on first-time recipients.

**Cash out.** Send USDC to any address, or sell through the on-ramp provider where it offers that. Cedi Mobile Money cash-out is a later addition and needs a licensed partner; the layer is provider-neutral so one can be added without redesign.

**Where it is available.** Not in the US, Europe (the EU, the UK, Switzerland and the rest of the continent) or sanctioned countries. Enforced three ways: App Store availability by country, location checks at the API, and the card provider's own rules.

**Activity.** Every movement with its status and a link to the public record, and an export for the user's own records.

---

## 9. Fees

| Where | Fee | How it is taken |
|---|---|---|
| Goals | 15% of interest earned | By Privy's fee setting on the vault. Privy pays it to a fee wallet it creates; whether the Treasury Safe can receive it directly is to be confirmed (proof 5). Until then the fee wallet is protected by its own authorisation key and swept to the Treasury Safe. |
| Group pot | 15% of interest earned | By the pot contract when a member claims. |
| Rotating circle | 1% of each payout | By the circle contract at payout. |
| Market | 0.5% per trade | By 0x's fee setting, paid to the Treasury Safe. |
| Card funding | Provider's fee only | Shown at checkout. No Moolahub markup. |
| Gas, sends between users, deposits, withdrawals | Free | Moolahub pays gas. |

**Safeguards**

- Each contract has a hard maximum written into its code that no admin can exceed: 2% for circle payouts, 25% of interest for pots.
- A circle's fee is fixed when it is created. Later changes apply to new circles only.
- Fee changes go through the timelock.
- Fees are on from the pilot, so the mechanism itself is tested.

**What this earns**

| Example | Moolahub earns |
|---|---|
| $500 held in Goals for a year at 4.5% | about $3.40 |
| Ten people in a $50-a-week rotating circle | $5 a week, about $260 a year |
| A $100 trade | $0.50 |

Circles are the main source of income. For comparison, a traditional susu collector keeps about 3.3% a month.

**What it costs to run**

- Gas: a fraction of a cent per action, plus Privy's unpublished convenience fee.
- Privy: free under 500 monthly users, then $299 to $499 a month up to 10,000. Usage billing also starts above 50,000 signatures or $1 million of volume a month, which may bind before the user count does. Webhooks in production need the Enterprise plan, so production relies on polling and our own indexer.
- External audit: typically $15,000 to $40,000 for a codebase this size.
- Market data, hosting, monitoring, error reporting.

---

## 10. Contracts and admin control

**Custom contracts**

| Contract | Purpose | Holds money |
|---|---|---|
| Rotating circle | One instance per circle | Briefly, between collection and claim |
| Group pot | One instance per pot | Yes, as vault shares |
| Factory | Creates instances; holds settings and members' completed-circle counts | No |
| Balance check | Post-trade check for Market | No |

**Design rules**

- No upgradeable contracts. Fixes ship as a new implementation for *new* circles; existing ones run to completion unchanged.
- No function lets any admin take or redirect member funds.
- Pausing stops new circles, new joins and new collections. Claims, refunds and exits always work.
- Payouts are claimed, not pushed, and collection tolerates a single failing wallet, so one frozen address cannot block a circle.
- Time by clock, never by block number. Trailing data tolerated.
- A circle's address is derived from the factory, the implementation and the circle's terms, so the phone can recompute it and never has to trust an address the server supplies.
- Approvals are exact: a member approves a circle for its total commitment and no more.
- Established library code for everything standard, pinned to exact versions.

**Who controls what**

| Role | Held by | Can do | Cannot do |
|---|---|---|---|
| Admin | 2-of-3 Safe → 48-hour timelock | Change fees within the hard maximum, approve a new implementation for future circles | Touch member funds; change a running circle |
| Un-pause | Admin Safe, no delay | Lift a pause | — |
| Guardian | Separate Safe, one signature | Pause; extend a grace period by a bounded amount | Un-pause; change settings; touch funds |
| Treasury | 2-of-3 Safe | Receive fees; fund the keeper and gas credits | — |
| Keeper | Hot key in a cloud key service | Trigger collection and delivery that anyone could trigger | Anything privileged. It holds only its own gas money. |
| Deployer | One-time key | Deploy | Nothing afterwards; it is given no role |

**Safe practice**

- Three hardware wallets from at least two manufacturers, in three places. A fourth for the Guardian.
- Every Safe transaction is checked independently before signing: recompute its hash with a separate tool, simulate it, and compare what the device shows. The largest Safe-related theft came from a compromised signing screen, not from Safe's contracts.
- No add-on modules that delegate permissions to other keys. A reported $6.4M loss in November 2026 came through one.
- All contracts verified publicly on deployment.

**Testing:** unit tests, randomised and invariant tests (a circle's records always equal the money it holds), tests against the real USDC and vault contracts, static analysis, a full run on Base Sepolia, then mainnet with tiny amounts.

---

## 11. Backend

**Services**

- **API:** sign-in verification, intents, relay to Privy, read models for every screen.
- **Indexer:** reads our contracts' events and movements in and out of user wallets from two independent node providers. Keeps its own durable position and handles reorganisations.
- **Reconciliation:** compares our records to chain state and to Privy and provider records; raises an alert on any difference.
- **Keeper:** triggers collections and deliveries on schedule.
- **Pricing, notifications, eligibility** (location and sanctions screening).
- **Staff console:** read-only for anything involving funds, with an audit log.

**Rules**

- The chain is the source of truth. Our database is a view that can be rebuilt.
- Three states are kept distinct: *pending* when first seen, *settled* when safely confirmed, and *final* before anything irreversible off-chain depends on it.
- Money is whole base units, never decimals with rounding.
- Every money action has an idempotency key. A retry can never send twice.
- Sponsored gas has per-user daily limits, and only our own intent templates are relayed.
- No endpoint can move money by itself.

**Data kept:** users and eligibility, wallets, goals and allocations, circles and pots (mirrored from chain), intents and relays, chain events, positions, funding orders, prices, notifications, consent records, staff audit log.

---

## 12. iOS app

- Swift 6, SwiftUI, iOS 17 or later (Privy's minimum). Privy Swift SDK pinned to an exact version.
- Four tabs: Goals, Circles, Market, Wallet. Wallet is the overview: total, split by where the money is, and recent activity.
- A local module that decodes and checks transactions against the compiled-in registry. This is the app's most security-critical code and is tested with deliberately hostile inputs.
- Face ID before every money action. Apple's app attestation on API calls. Session data in the Keychain. Balances hidden in the app switcher.
- Design system built from the brand: Pine and Mist, the infinity mark, the serif wordmark. Dynamic Type, VoiceOver, light and dark.
- Every figure from a live source. A new wallet starts empty. When a source is down the app shows the last verified value with its time, or says it is unavailable.

---

## 13. Security summary

| Threat | Main control |
|---|---|
| Our server sends something the user did not ask for | The phone decodes and checks every call; the user's signature covers the exact request. |
| Our server or its secrets sign for a user | User is sole wallet owner; no server signers; configuration monitored. |
| Stolen email or phone number | Passkey MFA before any money move; no SMS. |
| Admin key stolen | 2-of-3 Safe, timelock, independent hash checks. Admin cannot reach member funds anyway. |
| Contract bug | Small isolated instances, no upgrades, full test suite, external audit before public launch. |
| A trade returns less than shown | On-chain minimum check; exact approval. |
| Fake token | Addresses compiled into the app. |
| Gas budget drained | Relay-only sponsorship, per-user limits, app attestation. |
| Secret committed to the repository | Pre-commit and CI scanning (already in place). |
| Safe signing screen compromised | Independent verification on a second device. |

**Monitoring and response:** alerts on every admin action, large or unusual flows, any wallet gaining a signer, gas credit running low, indexer lag and record mismatches. A written incident procedure: pause, communicate, investigate, un-pause. A read-only mode for when Base or Privy is down.

---

## 14. Rules, eligibility and the App Store

- **Blocked:** US, Europe (including the UK) and sanctioned countries, by App Store availability, API location checks and wallet sanctions screening.
- **Age:** 18 or over, confirmed by the user.
- **Consent:** terms, risk disclosures and privacy notice accepted in-app, with the version and time recorded.
- **Account deletion** in-app, as Apple requires, with funds remaining reachable through export.
- **Referral rewards in crypto are not allowed** by Apple. Invitations carry no reward.
- **Marketing:** private invitation only until counsel confirms what may be said and where.

**Questions for counsel that this design raises**

1. Ghana's virtual asset law covers services offered "within or from Ghana". If the company operates from Ghana, does serving users abroad still need registration?
2. The pilot is open to people in Ghana. Which features need authorisation there before anyone in Ghana uses them, and may we invite them while licensing is not yet open?
3. Does offering access to a lending vault count as an investment or deposit product in each launch country?
4. Is a pooled group pot a collective investment arrangement?
5. Is running rotating circles a regulated activity when the contract, not Moolahub, holds the money?
6. With no identity checks of our own, what are our anti-money-laundering obligations?
7. Apple expects exchange features only where the app is licensed. What can we show for each country?
8. Privacy: registration in Ghana, and Privy storing personal data in the US.

---

## 15. Things you did not list that the product needs

- **Notifications:** contribution reminders, payout received, missed payment, security alerts. No amounts in lock-screen previews.
- **Support:** in-app "report a problem" on every pending or failed action; a support inbox; a clear policy for disputes between circle members, since nobody can reverse an on-chain payout.
- **Scam prevention:** warnings at the points where people get defrauded (joining a circle with strangers, first send to a new address).
- **Statements and export** for users' own records and taxes.
- **Local currency display** alongside dollars, with the rate's time shown.
- **Invite links** that open the app, with a web page behind them for people who do not have it yet.
- **A small web presence:** the page that lets passkeys and invite links work, the key-export page, legal pages and a status page. The old site's repository is archived.
- **Analytics** that respect privacy, plus our own Builder Code reporting.
- **Error reporting** with personal and financial data stripped.
- **Environments:** development and staging on Base Sepolia with a separate Privy app; production on mainnet. Release builds refuse any other network.
- **Backups, restore drills and data retention.**
- **A bug bounty** from public launch.
- **Continuity:** a second and third key holder before public launch; written recovery instructions. Who they are is never recorded in this repository.
- **Later, already allowed for:** auto-save, cedi Mobile Money, stocks and ETFs, priced payout slots, personal names for wallets, more languages.

---

## 16. What must be proven before code depends on it

Each is a short test with tiny amounts, first on Base Sepolia where possible.

| # | Proof | If it fails |
|---|---|---|
| 1 | A sponsored, batched transaction sent from the Swift app through our relay, with the result tracked to completion. | Use the self-built sponsored path (section 4). |
| 2 | The Builder Code is attributed on that transaction. | Ask Privy for suffix support; otherwise the self-built path. |
| 3 | Our server cannot sign without the user. A stolen inbox alone cannot sign. No signers on the wallet. | Stop. The account layer is reconsidered. |
| 4 | Key export through the hosted page, then a payment from an independent wallet with the exported key. | Stop until Privy provides a working exit. |
| 5 | Privy Earn deposit and withdrawal from the Swift flow with the 15% share. Which vault it uses. Withdrawal directly from the contract without Privy. Written confirmation that Privy's fee wrapper is audited. | Use Aave through Privy, or hold plain USDC until resolved. |
| 6 | A 0x trade with our fee and the balance check, both directions. | Try the fallback router. |
| 7 | A real card purchase delivering USDC on Base to the wallet, from an allowed country, with Apple Pay. Fees recorded. | Test the other provider. |
| 8 | Safes and timelock created and exercised on Base Sepolia, then mainnet. | — |

**Written answers needed from Privy:** suffix support on the sponsored path; the size of the sponsorship convenience fee and its spend controls; rate limits; whether policies and webhooks are on the plan we will use; the audit of the Earn fee wrapper; the exit path if Privy is unavailable.

---

## 17. Risks accepted in this design

| Risk | Why it is accepted | What limits it |
|---|---|---|
| Circles have no deposits and no identity checks. A member can take an early payout and stop paying. | Chosen to keep circles like a traditional susu and onboarding fast. | Invite-only, automatic collection, new members last, debts recorded and flagged, no guarantee stated plainly. |
| Privy is the root of trust for every wallet, and users cannot exit while it is down. | Chosen as the account layer. | Sole user ownership, MFA, export path proven before launch, read-only mode. |
| Real users before an external audit, with no limits in code. | Chosen for the pilot. The team accepts any loss from bugs. | The team decides who is invited and how much goes in. Nothing in code enforces that. No upgrade path; full test suite. |
| One person holds all admin keys. | No other key holders yet. | Admin cannot reach member funds; Guardian can pause; more holders before public launch. |
| Vault concentration in wrapped Bitcoin; withdrawals can queue. | It is still the most conservative option found. | Disclosed; direct-withdrawal path; pots can pay out in vault shares. |
| The USDC issuer can freeze an address. | Inherent to USDC. | Claims are pulled, so one frozen address cannot block others. |
| Base had stalls of up to two hours in 2026, and its upgrades take effect without delay. | Inherent to Base. | Grace extensions, read-only mode, clock-based schedules. |
| Apple may reject or restrict a crypto wallet with trading and yield. | Unavoidable for this product. | Organisation account, country restrictions, honest review notes. |
| Legal position in Ghana is unsettled, and the pilot is open to people there. | Rules are still being written. | Counsel's view before any public marketing; private pilot. |

---

## 18. Next

The order of work, gates and owners are in `docs/plan/execution-plan.md`. Nothing is built until proofs 1 to 3 in section 16 pass.
