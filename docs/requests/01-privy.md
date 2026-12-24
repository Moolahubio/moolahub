# Request 01: Privy

**Status:** Draft. Not sent. · **Send from:** the founder's company email, to Privy support or your account contact. · **Do not include** app secrets, keys or user data.

---

**Subject:** Native Swift app on Base: sponsorship, Builder Codes, Earn and exit — questions before we build

Hello,

We are building a native iOS app (Swift SDK) on Base mainnet with embedded Ethereum wallets, where each user is the sole owner of their wallet. We plan to use native gas sponsorship, Earn, and your REST API from our backend. Before we build on these, we would be grateful for written answers to the following.

**Sponsored transactions from Swift**

1. Our understanding from your documentation is that the Swift SDK cannot set `sponsor: true` or send batched calls, and that the supported pattern is: the app produces an authorisation signature over the request, and our backend submits it to the REST API with sponsorship on. Is that the recommended pattern for a wallet with no additional signers?
2. Does the authorisation signature cover the full request body, so that our backend cannot alter the calls after the user signs?
3. Is native support for sponsored and batched sends planned for the Swift SDK? Roughly when?
4. With "allow transactions from the client" off, can sponsorship only be used through server-submitted requests?

**Builder Codes (ERC-8021)**

5. Your `dataSuffix` support is documented for the React and Expo SDKs. Is there an equivalent for the REST API or the Swift SDK?
6. If we append the suffix to calldata ourselves in a sponsored REST request, does it end up at the end of the user operation's call data, where Base's indexers read it? Or is it wrapped inside an inner call?
   Your published API schema lists `experimental_data_suffix` on `eth_sendTransaction` and `wallet_sendCalls`. Is it supported together with `sponsor: true`, and does it land at the end of the user operation's call data?
7. If neither is supported, do you recommend your native-mobile account abstraction pattern (our own bundler and paymaster, the phone signing the operation hash) for this? Can it keep the user's existing address, rather than creating a separate smart wallet?

**Cost and limits**

8. What is the convenience fee on sponsored gas?
9. What controls exist for capping sponsored spend per app and per user, and for alerts when credits run low?
10. What rate limits apply to the wallet RPC endpoints on the plans up to 10,000 monthly users?
11. Are policies, key quorums and webhooks included on those plans, or Enterprise only?

**Earn**

12. Which vault address on Base does "Gauntlet USDC Prime" refer to?
13. Has the fee wrapper used for developer fee sharing been audited? May we see the report?
14. Can the fee recipient be an address we specify (a Safe), or must it be a wallet you create? If the latter, can it be protected by an authorisation key, and can the recipient be changed later?
15. Can the fee percentage be changed after a vault configuration is created?
16. If Privy were unavailable, can a user withdraw directly from the underlying contracts with an exported key?
17. Are there country restrictions on Earn or on your swap API?

**Security and exit**

18. For a user-owned wallet with no additional signers, can anyone with dashboard access or the app secret add a signer, change the owner, or sign?
19. Key export is not available natively in Swift. Is a hosted page using the React SDK inside a web view the supported route? Is native export planned?
20. Sponsorship delegates the user's address to your account implementation (EIP-7702). After export, can the user remove that delegation from another wallet? Are there known problems with on-ramps or exchanges sending to delegated addresses?
21. What is the documented path for users to reach their funds during an extended Privy outage? Is there an uptime commitment on the standard plans?
22. When exactly is MFA re-requested after a successful check, and can we require it for every signature? Does `generateAuthorizationSignature` in Swift trigger it?
23. `POST /v1/wallets/authenticate` exchanges a user's access token for a signing key. For a user with MFA enrolled, is it always refused without an MFA token? Can we switch this endpoint off for our app?
24. Is a signed request that carries no idempotency key protected against being executed twice?
25. Does key export through Privy Home require MFA? Can we switch Privy Home off?
26. Could a dashboard member alone turn on custom JWT authentication for our app, and could it then act for existing users?

Thank you. We are happy to join a call, but would like the answers in writing as well, since they decide how we build.

---

## What we do with the answers

| Answer | Effect |
|---|---|
| 5 to 7 | Decides the sponsored path (proofs 1 and 2). |
| 8 to 11 | Running cost and the plan we need. |
| 13 | Required for the Goals gate. |
| 14 | Whether fees reach the Treasury Safe directly (threat E9). |
| 18 | Confirmed independently by proof 3 regardless of the answer. |
| 23 | Whether mandatory MFA fully closes the gap in threat A3. |
| 20, 21 | Proof 4 and the accepted-risk statement shown to users. |
