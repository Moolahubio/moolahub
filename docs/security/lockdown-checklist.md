# Lock-down checklist

**Date:** 18 December 2026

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
- [x] Secret scanning as a pre-commit hook and in CI, with a rule for Stellar secret seeds. Tested: a seed-shaped string is caught; public account and contract addresses are not.
- [x] Code owners file and pull request checklist.

## Could not be done on the current GitHub plan

The organisation is on GitHub's free plan. Two controls are unavailable for private repositories there:

- [ ] **Protected main branch** (required checks, required review, no force pushes). Needs the Team plan.
- [ ] **GitHub's own secret scanning and push protection.** Needs a paid add-on. Our own scan covers this in the meantime.

**Decision needed:** upgrade the organisation to the Team plan. Until then, the rule is by convention: nothing goes to `main` except through a pull request with a green scan.

## Founder actions: accounts

Only the account owner can do these.

- [ ] GitHub personal account: two-factor with hardware security keys or passkeys; remove SMS as a fallback; store recovery codes offline.
- [ ] GitHub organisation: require two-factor for all members (Settings → Authentication security).
- [ ] GitHub organisation: review installed apps. The "claude" app currently has access to **all** repositories; restrict it to the ones it needs.
- [ ] GitHub organisation: review authorised third-party applications and remove those tied to the archived projects.
- [ ] Set up signed commits (SSH signing with a hardware-backed key), then require them once branch protection is available.
- [ ] Apple: two-factor on the account holder's Apple ID with security keys; review who has access in App Store Connect and with which role.
- [ ] Domain registrar: hardware-key login, registrar lock on, DNSSEC on.
- [ ] Company email: hardware-key login for every mailbox that can reset another account's password, especially `team@`.
- [ ] Privy, DeFindex, Soroswap dashboards: strongest available login protection; remove unused team members and old API keys.

## Founder actions: leftovers from the archived projects

Archiving the repositories does not switch off anything that was deployed from them.

- [ ] Shut down the old hosted web app and API deployments.
- [ ] Revoke or rotate every credential those deployments used: database, email sending, wallet provider, payment and ramp providers, RPC providers, object storage.
- [ ] Decide what happens to the old database, including waitlist sign-ups: keep under a retention rule, or export and delete.
- [ ] Decide whether the marketing site stays as is. Its repository is archived, so it cannot be updated until a new one exists.
- [ ] Confirm no old deployment key or webhook still points at the organisation.

## Founder actions: equipment and environment

- [ ] Order four hardware wallets and two hardware security keys, direct from the manufacturers.
- [ ] Choose three storage locations for devices and seed backups.
- [ ] Accept the Xcode licence on the development Mac (`sudo xcodebuild -license`). Builds and some command-line tools fail until this is done.
- [ ] Confirm the cloud provider (see `docs/decisions/0002-cloud-provider.md`) and create separate staging and production projects with billing alerts.

## Still to do in Phase 0

- [ ] Rehearse the key ceremony with a few cents of XLM once the devices arrive.
- [ ] Send the six requests in `docs/requests/`.
- [ ] Start the grant and audit-programme application. Needs from the founder: team details, budget and timeline. Audit lead time is two to four months, so this should not wait for the pilot.
