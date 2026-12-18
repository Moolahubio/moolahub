# Request to Morapay

**Send to:** Morapay business onboarding or support · **Status:** Draft, not sent

**Subject:** Live merchant verification and Stellar USDC ramp questions

Hello,

Moolahub is building a savings app for Ghana on Stellar. We would like to use your v2 ramp API for GHS Mobile Money cash-in and cash-out against USDC on Stellar, starting with a small invite-only pilot. We would like to begin live merchant verification, and we have some questions.

**Verification**

1. What do you need from us to complete business verification for live buys and sells, and how long does it usually take?

**Regulatory**

2. Which legal entity provides the service, and which licences or authorisations does it hold in Ghana? Who is the regulated party for the Mobile Money leg and for the virtual-asset leg?
3. What customer verification do you require from us, and what do you perform yourselves?

**Stellar specifics**

4. Please confirm `STELLAR_USDC` is enabled for both buys and sells on GHS Mobile Money, and that it is Circle's USDC (issuer `GA5ZSEJYB37JRC5AVCIA5MOP4RHTM335X2KGX3IHOJAPP5RE34K4KZVN`).
5. On a buy, which address do you send from? What happens if the destination has no USDC trustline?
6. On a sell, do you issue a unique deposit address per order, or a shared address with a memo? What happens to a payment that arrives late, with the wrong memo or for the wrong amount?
7. Do you deliver only to standard accounts (addresses starting with G)?

**Operations**

8. Current minimums, maximums and fees for MTN, Telecel and AirtelTigo, and the daily limits per customer.
9. Refund and reversal policy, and typical settlement times.
10. Webhooks: is there a timestamp or other replay protection planned for `Morapay-Signature`? What is your retry schedule?
11. Is there any way to exercise buys and sells without real money? Your documentation says test keys cannot.
12. Support contact and escalation path for a stuck order during the pilot.

Thank you,
[your name and title]
Moolahub
