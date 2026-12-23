# Lock-down checklist

**Date:** 18 December 2026, revised 20 December 2026 for Base

Phase 0 is complete when every item is ticked or has a recorded decision.

## Done

- [x] Old `app` repository renamed to `app-legacy` and archived. `Website` archived.
- [x] New private repository `Moolahubio/moolahub` created.
- [x] Organisation: base permission for members set to none.
- [x] Organisation: private forks disabled; sign-off required on web commits.
- [x] Organisation: dependency alerts and security updates on by default for new repositories.
- [x] Repository: squash merges only; branches deleted after merge; wiki and projects off.
- [x] Repository: dependency alerts and automated security updates on.
- [x] Repository: only GitHub-owned actions may run; workflow token is read-only; workflows cannot approve pull requests.
- [x] Secret scanning as a pre-commit hook and in CI, with rules for Ethereum private keys and recovery phrases. Tested on 20 December 2026: a key assigned to a key-like name is caught; transaction hashes, public addresses and the Builder Code suffix are not.
- [x] Code owners file and pull request checklist.
- [x] Xcode licence accepted on the development Mac.

## Could not be done on the current GitHub plan

The organisation is on GitHub's free plan. Two controls are unavailable for private repositories there:

- [ ] **Protected main branch** (required checks, required review, no force pushes). Needs the Team plan.
- [ ] **GitHub's own secret scanning and push protection.** Needs a paid add-on. Our own scan covers this in the meantime.

**Decided on 21 December 2026:** stay on the free plan. These two controls therefore stay unavailable. The rule is by convention: nothing goes to `main` except through a pull request with a green scan. Nothing technical stops a direct or forced push to `main`, so account security (two-factor, one member) carries the weight.

## Founder actions: accounts

Only the account owner can do these.

- [ ] GitHub personal account: two-factor with hardware security keys or passkeys; remove SMS as a fallback; store recovery codes offline.
- [ ] GitHub organisation: require two-factor for all members (Settings → Authentication security).
- [ ] GitHub organisation: review installed apps. The "claude" app currently has access to **all** repositories; restrict it to the ones it needs.
- [ ] GitHub organisation: review authorised third-party applications and remove those tied to the archived projects.
- [ ] Set up signed commits (SSH signing with a hardware-backed key), then require them once branch protection is available.
- [ ] Apple: two-factor on the account holder's Apple ID with security keys; review who has access in App Store Connect and with which role.
- [ ] Domain registrar: hardware-key login, registrar lock on, DNSSEC on. The domain anchors passkeys and app links, so it is as sensitive as a signing key.
- [ ] Company email: hardware-key login for every mailbox that can reset another account's password, especially `team@`.
- [ ] Privy dashboard: strongest available login protection; only the founder as a member; old apps and API keys from the archived project removed.

## Founder actions: new accounts for Base

Create each with the company email and hardware-key login. Credentials stay with the founder; none are pasted into chat or committed.

- [ ] Privy: a development app and a production app. Bundle identifier added to allowed app identifiers. Client-initiated transactions off.
- [ ] Base dashboard: project created; Builder Code registered.
- Coinbase Developer Platform: skipped (founder, 23 December 2026). Revisited only if Privy's sponsored path fails proof 1 or 2, when a fallback paymaster is needed.
- [ ] Two independent node providers.
- [ ] 0x: API key.
- [ ] MoonPay: partner application (request 03). Transak is on hold until it confirms in writing that it serves Ghana, Nigeria and Kenya.
- [ ] Market-data provider with a commercial licence.

## Founder actions: leftovers from the archived projects

Archiving the repositories does not switch off anything that was deployed from them.

- [ ] Shut down the old hosted web app and API deployments.
- [ ] Revoke or rotate every credential those deployments used: database, email sending, wallet provider, payment and ramp providers, RPC providers, object storage.
- [ ] Decide what happens to the old database, including waitlist sign-ups: keep under a retention rule, or export and delete.
- [ ] Decide whether the marketing site stays as is. Its repository is archived, so it cannot be updated until a new one exists.
- [ ] Confirm no old deployment key or webhook still points at the organisation.
- [ ] The archived project deployed test contracts on test networks only. Confirm no key from it is reused for anything new.

## Founder actions: equipment and environment

- [ ] Order four hardware wallets from two manufacturers and two hardware security keys, direct from the manufacturers.
- [ ] Choose three storage locations (see `key-ceremony.md`, section 2).
- [ ] A separate phone or computer for checking Safe transactions.
- [ ] Google Cloud (decided, `docs/decisions/0002-cloud-provider.md`): create separate staging and production projects with billing alerts and hardware-key login.

## Still to do in Phase 0

- [ ] Rehearse the key procedure on Base Sepolia once the devices arrive.
- [ ] Send requests 01 to 03 in `docs/requests/`. Request 04 is sent in Phase 3.
- [ ] Founder decisions listed in section 14 of the execution plan.
