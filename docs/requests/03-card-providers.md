# Request 03: Card funding providers

**Status:** Draft. Not sent. · **Send to:** MoonPay and Transak partner or sales contacts, the same questions to each. · One is chosen by the answers and by proof 7.

---

**Subject:** Integration enquiry: card and Apple Pay purchases of USDC on Base in a native iOS wallet app

Hello,

We are building a native iOS self-custody wallet app on Base. We would like users to buy USDC on Base by card, Apple Pay and Google Pay, delivered to their own wallet address. Before applying for production access we have some questions.

**Coverage**

1. In which countries can a user buy USDC on Base by card today? We do not serve the United States or Europe. Please confirm for Canada, Australia, the UAE, South Africa, Nigeria, Kenya and Ghana in particular.
2. Which payment methods are available in each: Visa, Mastercard, Apple Pay, Google Pay, bank transfer?
3. Is Apple Pay available when your checkout is opened from a native iOS app in a secure browser sheet (`ASWebAuthenticationSession` or `SFSafariViewController`)? Is Google Pay offered in Safari on iPhone?

**Integration**

4. Do you support a server-signed checkout link in which the destination address, network and asset are fixed and cannot be edited by the user?
5. Do you provide signed webhooks for order status, and a sandbox that exercises them?
6. Do you offer a native iOS SDK, and do you recommend it over the hosted page?
7. Our users' addresses have delegated account code (EIP-7702). Do you deliver to such addresses without restriction?
8. Do you support selling USDC on Base back to a card or bank account, and in which countries?

**Cost and limits**

9. Your full fee schedule for card and Apple Pay purchases, including network fees and any spread on the rate. Is the all-in price shown to the user before they pay?
10. Minimum and maximum purchase. Limits before and after identity verification.
11. Do you charge the integrating app anything, or require a minimum volume?

**Compliance**

12. Which identity checks do you perform, and at what amounts? We do not verify identity ourselves and would rely on yours for card purchases.
13. Which entity is the merchant of record and under which licences does it operate in the countries above?
14. Who handles chargebacks, fraud and customer support for a purchase?
15. What do you require from us to approve production access (company documents, app review, licences)? Is our holding no licence of our own an obstacle?

Thank you.

---

## How the two are compared

| Measure | Weight |
|---|---|
| Countries covered inside our allowed area, with Apple Pay | Highest |
| All-in cost on a small purchase | High |
| Fixed-destination checkout and signed webhooks | Required |
| Delivers to delegated addresses | Required |
| Approval requirements we can meet | Required |
| Sell-back support | Useful |
