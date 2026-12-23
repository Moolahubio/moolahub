# 0004: Pilot and operating decisions

**Date:** 21 December 2026 · **Status:** Decided · **Supersedes** row 7 of record 0003 (blocked area), the "still open" list in record 0003, and row 9 of record 0001 (pilot cap).

## Decisions

| # | Topic | Decision | Recommended alternative that was not chosen |
|---|---|---|---|
| 1 | Pilot limits | None in contracts, API or app. The team limits the pilot itself and accepts any bug or loss of funds. Contracts and code work in the pilot as they would on a normal day. | Limits enforced by the factory on-chain. |
| 2 | Cloud provider | Google Cloud. | — |
| 3 | GitHub plan | Stay on the free plan. | Team plan, for a protected main branch. |
| 4 | Bundle identifier and link domain | Not set yet. | — |
| 5 | Where the app is available, pilot included | Any country that is not sanctioned, except the US and all of Europe. | — |
| 6 | Future key holders | Will not be disclosed, for security. Identities are never recorded in this repository, in documents or in chat. | — |

## Consequences

**1.** The loss from a contract bug during the unaudited pilot is no longer bounded by code. It is bounded only by who the team invites and how much goes in. The settable size limits are removed from the factory, which also removes one admin power. The 3-to-12 member range stays as a fixed product rule.

**3.** A protected main branch and GitHub's own secret scanning remain unavailable. Nothing technical prevents a direct or forced push to `main`; account security and the pull-request convention carry the weight.

**4.** The bundle identifier is needed to configure Privy, and the domain is needed for passkeys and links. Proofs 1 and 3 cannot start without them.

**5.** "Europe" is read as the whole continent: the EU and EEA, the UK, Switzerland and the rest. The founder confirmed this reading on 22 December 2026. It is wider than record 0003, which blocked the EU only, and it removes the UK question from counsel's list. The pilot is open to people in Ghana, so counsel's answer on Ghana (request 02, questions 1 and 2) is needed before anyone there is invited.

**6.** The requirement stands that no single person can act as Admin before public launch. Only the holders' public addresses are recorded.

## How to change a decision

Add a new numbered record that supersedes the relevant row. Do not edit this one.
