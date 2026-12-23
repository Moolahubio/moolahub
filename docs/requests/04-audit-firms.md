# Request 04: Audit firms

**Status:** Draft. Not sent. · **Send during Phase 3**, once the contracts are feature-complete on Base Sepolia, to three firms for comparable quotes. The audit itself happens after the pilot (decision 15), but lead times were six to eight weeks at the time of research, so the slot is booked early.

---

**Subject:** Audit quote request: savings-circle contracts on Base (Solidity)

Hello,

We would like a quote and your earliest availability for a security review.

**Scope**

- Four Solidity contracts on Base:
  - a rotating savings circle (fixed contributions pulled from members each period; one member claims each round);
  - a group savings pot that deposits USDC into an ERC-4626 lending vault and tracks each member's share;
  - a factory that creates instances of both as minimal clones and holds bounded settings;
  - a small post-trade balance check.
- No upgradeability. Admin powers are limited to bounded settings for future instances, and a pause that cannot block claims or exits.
- Size: [lines of code, filled in when sent]. Test suite includes unit, fuzz, invariant and fork tests; coverage report available.
- External dependencies: USDC, one Morpho vault, standard library contracts.

**What we would like reviewed**

1. That no party other than the designated member can receive a round's payout, and that no admin, organiser or third party can withdraw or redirect funds.
2. Accounting under missed payments, late payments and debts.
3. Behaviour when a single member's transfer fails or their address is frozen by the token issuer.
4. Share accounting and rounding in the pot, including vault loss and illiquidity.
5. Pause and grace-extension powers: that they are bounded as intended.
6. Deterministic instance addresses and initialisation of clones.
7. The admin setup: Safe, timelock, roles.

**Questions**

- Earliest start date and duration.
- Fixed price, and what a re-check of fixes costs.
- Who would perform the review and their experience with ERC-4626 integrations.
- Whether the report can be published.

Thank you.

---

## Notes

- Budget guide from research: $15,000 to $40,000 for a codebase of this size.
- A public contest platform is an alternative or a supplement after the private review.
- The off-chain relay and the iOS transaction-checking module are reviewed separately (internal review before the pilot; external penetration test before public launch).
