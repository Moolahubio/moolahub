# Account setup notes

**Date:** 23 December 2026 · Taken from the vendors' own documentation on that day and checked a second time against it. No dashboard was opened, so a label on screen may differ slightly. If a screen asks for something not described here, stop and ask.

## Rules for every account

- Use the company email. Secure that mailbox and the domain registrar with a hardware key first: they can reset everything else.
- Turn on two-factor login before creating any secret.
- Secrets never go in chat, email or this repository. For the proofs they go in Supabase (section 5). Production secrets go in Google Secret Manager.

## Order

Only sections 1 to 5 are needed for proofs 1 to 3.

| # | Do | Unblocks |
|---|---|---|
| 1 | Decide the names | Everything below |
| 2 | Apple organisation membership | Passkeys and Sign in with Apple (proof 3). The longest wait. |
| 3 | Privy development app | Proof 1 |
| 4 | Base dashboard | Proof 2 |
| 5 | Values into Supabase | Proofs 1 and 2 |
| 6 | Everything else | Later proofs |

---

## 1. Names to decide

- **Bundle identifier.** Blocks proof 1. Privy's list can be edited later; Apple locks the identifier once a build is uploaded ([Apple](https://developer.apple.com/documentation/bundleresources/information-property-list/cfbundleidentifier)).
- **Link domain.** Blocks only the passkey checks in proof 3 (3.4 and 3.7), the key-export page (proof 4) and invite links. Passkeys are bound to it, so it must be final before the first real user registers one.

## 2. Apple Developer Program

Passkeys need the Associated Domains capability, which Apple lists for paid memberships only ([Apple](https://developer.apple.com/help/account/reference/supported-capabilities-ios/)). Apple's review rules allow apps that store virtual currency only from developers enrolled as an **organisation** ([guideline 3.1.5](https://developer.apple.com/app-store/review/guidelines/)).

1. Check whether the company already has an organisation membership. If it has, copy the Team ID from Membership details and skip the rest.
2. If not, look up or request a D-U-N-S number: up to 5 business days, then up to 2 more before Apple sees it ([Apple](https://developer.apple.com/help/account/membership/D-U-N-S/)).
3. Enrol. Apple also asks for a working public website and an email on the company domain. 99 USD a year ([Apple](https://developer.apple.com/help/account/membership/program-enrollment)).

## 3. Privy: development app

1. Create the account at [dashboard.privy.io](https://dashboard.privy.io). It asks what you are building; answer accurately (native iOS), because the answers set defaults.
2. Profile icon → **Account preferences** → **Enroll**. Add a passkey **and** an authenticator app. You are the only admin, and no recovery path for a sole admin is documented.
3. Create an app for **development**. Create the production app later; it stays unused until Gate C.
4. **Configuration → App settings → Basics:** copy the **App ID**.
5. Same page, **API keys → New secret:** name it, choose **Full access**, generate, and put it straight into Supabase. Privy does not show it again.
6. **Configuration → App settings → Clients → Add app client:** put the bundle identifier under **Allowed app identifiers**. An empty list denies every request. Copy the **app client ID**.
7. **User management → Authentication:** email on, **SMS off**. Leave MFA off for the first run of proof 1; it is turned on for proof 3.
8. **Wallets → Advanced:** must read **TEE enabled**. If it does not, stop and ask: changing it is one-way.
9. **Fee sponsorship:** turn on **Sponsor gas fees** and select **Base Sepolia** only. Privy says sponsored testnet transactions are charged 0.
10. **Allow transactions from the client:** off. Documented for Solana only, so note whether it appears for Base.

For proof 3: **Authentication → MFA → Enable MFA for transactions**, with passkeys and authenticator app, never SMS or email. Do **not** choose **Update to granular MFA**: it cannot be undone and is Enterprise only.

Sources: [app setup](https://docs.privy.io/basics/get-started/dashboard/create-new-app), [clients](https://docs.privy.io/basics/get-started/dashboard/app-clients), [dashboard MFA](https://docs.privy.io/basics/get-started/dashboard/multi-factor), [gas](https://docs.privy.io/wallets/gas-and-asset-management/gas/setup), [wallet MFA](https://docs.privy.io/authentication/user-authentication/mfa/setup).

## 4. Base dashboard: Builder Code

1. Open [dashboard.base.org](https://dashboard.base.org) and sign in **by email**. This avoids the Coinbase Wallet option. Use a permanent company address: a project and its code cannot be transferred.
2. Register a project.
3. **Settings → Project Settings → Builder Code:** copy the code (starts with `bc_`). It is public.

The Coinbase Developer Platform account is skipped (founder, 23 December 2026).

## 5. Supabase: values for the proofs

The Moolahub project is used for the proofs only. Production stays on Google Cloud (decision 0002).

**Edge Functions → Secrets**, one key and value each:

| Key | Secret? |
|---|---|
| `PRIVY_APP_SECRET` (development app) | **Yes** |
| `PRIVY_APP_ID` | No |
| `PRIVY_APP_CLIENT_ID` | No |
| `IOS_BUNDLE_ID` | No |
| `LINK_DOMAIN` | No |
| `APPLE_TEAM_ID` | No |
| `BUILDER_CODE` | No |

Never put a wallet key, a recovery phrase, an Apple `.p8` key or the production Privy secret there. Anyone with enough access to the Supabase organisation can reach these values, so review its members first.

## 6. Later accounts

None of these is needed for proofs 1 to 3.

| Account | When | What to know |
|---|---|---|
| **MoonPay** | Proof 7. Start early: there is a review. | Needs a finished public website with a privacy policy, terms and the registered company name ([review](https://support.moonpay.com/en/articles/422200-domain-whitelisting-website-review-for-partners)), and company, shareholder and director documents ([KYB](https://support.moonpay.com/en/articles/694369-business-verification-kyb-for-partners-documents-and-what-to-expect)). Buying is allowed in Ghana, Nigeria and Kenya, but blocked in some other African countries, including Côte d'Ivoire, Senegal and Uganda ([list](https://api.moonpay.com/v3/countries)). No page says whether a Ghana-registered company is accepted: ask first. Fee up to 4.5%. |
| **Transak** | Hold | Ghana, Nigeria and Kenya are not on its [country list](https://api.transak.com/api/v2/countries). Ask in writing before doing any company checks. |
| **0x** | Proof 6 | Free to start at [dashboard.0x.org](https://dashboard.0x.org/apps), about 5 requests a second. 0x takes 0.15% on some pairs, on top of our fee, and requires both fees to be disclosed ([pricing](https://0x.org/pricing), [terms](https://0x.org/legal/api-license-agreement)). No Base Sepolia. |
| **Chainstack** | Phase 2 | Suggested first node provider. Growth plan, $49 a month. Turn on two-factor under Settings → Personal. |
| **Quicknode** | Phase 2 | Suggested second. $49 a month. No two-factor for its dashboard was found. Do not start the 30-day trial early. |
| **CoinGecko** | Phase 3 | Suggested price data. Basic plan, $35 a month, includes commercial use. The free plan does not ([pricing](https://www.coingecko.com/en/api/pricing)). Requires a visible credit. |
| **Google Cloud** | Phase 2 | Needs the company domain, for Cloud Identity Free. Create an organisation, two super admins with security keys, a separate daily account, then the staging and production projects. Add alerts before creating anything that costs money. No page confirms billing sign-up works from Ghana: check before relying on a card. |

Alchemy is not suggested as a node provider because Privy's sponsorship already depends on it: one outage would take out both.
