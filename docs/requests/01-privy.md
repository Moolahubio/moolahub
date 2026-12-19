# Request to Privy

**Send to:** your Privy account contact or support · **Status:** Draft, not sent

**Subject:** Stellar wallets from the native Swift SDK: signing, MFA and export

Hello,

We are building a native iOS app (Swift, no React Native) on Stellar mainnet and plan to use Privy for sign-in and user-owned Stellar wallets. Your documentation lists Stellar as Tier 2, and the Swift SDK pages describe Ethereum and Solana only. Before we commit, could you confirm the following in writing?

1. **Wallet creation.** Can the Swift SDK create a Stellar wallet for a signed-in user? If not, is the supported path to create it through the REST API with the user as owner?
2. **Signing from Swift.** For a user-owned Stellar wallet, how does a native iOS app authorise a raw-sign request? Is there a Swift method that produces the user's authorisation signature, and which SDK version includes it?
3. **No server-only signing.** With the user as sole owner and no additional signers, please confirm that our app secret and authorisation keys cannot produce a signature without the user.
4. **MFA on signing.** Can passkey MFA be required for every raw-sign request on a Stellar wallet, so that access to the user's email alone is not enough?
5. **Key export.** Can a user export the private key of a Stellar wallet from an iOS app? In what format, and is it usable as a standard Stellar secret key?
6. **Recovery.** On a new device, is signing in again all that is needed to use the wallet? Is device-held key material available for Stellar, or enclave custody only?
7. **Roadmap.** Is native Swift support for Stellar planned, and is any change to Stellar support expected?
8. **Limits.** Rate limits for raw-sign, and any webhooks available for Stellar wallets.

If a short call is easier, we are available. We would still need the answers to 3, 4 and 5 in writing.

Thank you,
[your name and title]
Moolahub
