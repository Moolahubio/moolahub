# Request to DeFindex

**Send to:** DeFindex team (PaltaLabs) · **Status:** Draft, not sent

**Subject:** Choosing a mainnet USDC vault for a small pilot: roles, upgradability and audits

Hello,

Moolahub is building a savings app on Stellar mainnet. Users will deposit USDC into a DeFindex vault from their own wallets, with our backend requesting unsigned transactions from your API. We are selecting one vault for a small, capped pilot and need to complete our review first.

**The vault**

1. Which mainnet USDC vault do you recommend for a consumer savings product? Please share its contract address.
2. Who holds the Manager, Emergency Manager, Rebalance Manager and Fee Receiver roles for that vault? Are they multisig accounts, and who are the signers?
3. Was the vault deployed as upgradable? If so, who can upgrade it and is there any delay or notice?
4. Which strategies does it use, and which underlying pool or pools? What share of funds sits in each today?

**Risk**

5. Given the incidents in February and August 2026, what is the current backstop status of the underlying Blend pool, and how would a shortfall be shared among vault depositors?
6. How much can be withdrawn immediately today, and what happens to a withdrawal when liquidity is short?
7. Which audits cover the code that is deployed now (vault, factory, strategies)? Please include the commit or code hash each audit covered.
8. Is there a bug bounty?

**Integration**

9. Can we deploy our own vault with our multisig as Manager, non-upgradable, using your audited code? What would that involve?
10. Can a user always withdraw by calling the vault contract directly if your API is unavailable?
11. API rate limits for a mainnet key, and fee terms.

Thank you,
[your name and title]
Moolahub
