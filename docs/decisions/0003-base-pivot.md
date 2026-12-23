# 0003: Build on Base

**Date:** 20 December 2026 · **Status:** Decided · **Supersedes** rows 3 to 7 and 9 of record 0001.

## Context

On 19 December 2026 the founder decided that Stellar is not the right network for Moolahub at this stage and that the product is built on Base mainnet first. The design was redone from the beginning and approved on 20 December 2026 (`docs/architecture/base-architecture.md`).

## Decisions

| # | Topic | Decision | Recommended alternative that was not chosen |
|---|---|---|---|
| 1 | Network | Base mainnet only. No layer for other chains. | — |
| 2 | Starting point | Still a blank slate. The archived repository's earlier Base work is not reused. | — |
| 3 | Account layer | Privy, with Privy gas sponsorship. User is sole wallet owner. | — |
| 4 | Contract ownership | Safe multisigs behind a timelock; separate pause-only Guardian Safe. | — |
| 5 | Attribution | Base Builder Code on every transaction from the first. | — |
| 6 | Features | Goals, Circles, Market, Wallet. | — |
| 7 | First users and funding | Diaspora first. Card, Apple Pay and Google Pay everywhere except the US, the EU and sanctioned countries. | — |
| 8 | Goals yield | Gauntlet USDC Prime (Morpho) through Privy Earn. | — |
| 9 | Circle types | Rotating circle and pooled group pot. | — |
| 10 | Circle protection | Trust only; no deposits. | A deposit from each member. |
| 11 | Payout order | Agreed order, signed by every member; new members after established ones. | — |
| 12 | Market | Crypto only at launch. Stocks and ETFs later. | Coinbase tokenised stocks, liquid names only, per country after legal clearance. |
| 13 | Fees | 15% of interest; 1% of each rotating payout; 0.5% per trade; card fees passed through; gas and transfers free. | — |
| 14 | Identity | No identity check by Moolahub. Sanctions screening and the card provider's checks only. | Identity required to create or join a circle. |
| 15 | Rollout | Team-funded invite-only pilot, then external audit, then public launch. | Audit before any user. |
| 16 | Admin keys | Founder alone for now, 2-of-3 on hardware wallets. More holders before public launch. | Three separate key holders. |
| 17 | Collection | Contributions are collected automatically by the circle contract from an approval given at joining. Approved as part of the architecture. | — |

## Consequences

Decisions 10 and 14 together mean a circle member who takes an early payout and stops paying cannot be made to pay, and can return under a new account. The design limits this (architecture 6.3) but does not remove it. It is recorded as an accepted risk.

Decision 15 means real users before an external audit. On-chain size limits and company-only funds bound the loss.

Decision 7 allows the UK, which restricts promoting crypto to consumers, and the company may be operating from Ghana, whose law covers services offered from Ghana. Both are with counsel (`docs/requests/02-counsel.md`) and block Gate C until answered.

## Still open

Pilot limits, cloud provider, GitHub plan, bundle identifier and link domain, pilot countries, future key holders. Listed in section 14 of the execution plan.

## How to change a decision

Add a new numbered record that supersedes the relevant row. Do not edit this one.
