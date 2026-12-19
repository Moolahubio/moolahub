# Key ceremony and admin key handling

**Version:** 1 (not yet performed) · **Date:** 18 December 2026

This is the procedure for creating and using every key Moolahub controls. It is rehearsed once with a few cents of XLM before it is performed for real. Steps marked **[VERIFY]** depend on device or provider behaviour that must be confirmed at the rehearsal.

No secret, seed word or PIN is ever typed into a computer, photographed, stored in a password manager, pasted into chat or written in this repository. Only public keys and transaction hashes are recorded.

## 1. Keys and what each can do

| Name | Type | Signers | Can do | Cannot do |
|---|---|---|---|---|
| **ADMIN** | Stellar account, cold | Hardware wallets A, B, C. Any two. | Raise caps, un-pause, deploy new contract versions, rotate hot keys. | Withdraw from circles or sign for users. The contracts have no such function. |
| **TREASURY** | Stellar account, cold | Hardware wallets A, B, C. Any two. Separate account from ADMIN. | Hold team pilot funds; top up SPONSOR and FEES in small amounts. | — |
| **GUARDIAN** | Stellar account, warm | Hardware wallet G alone. | Pause new deposits and joins. | Un-pause, change caps, touch funds, block claims or refunds. |
| **SPONSOR** | Stellar account, hot | Cloud key (daily use) plus A, B, C (rotation). | Pay account and trustline reserves for verified users. | Rotate itself. |
| **FEES** | Stellar account, hot | Cloud key (daily use) plus A, B, C (rotation). | Pay network fees by wrapping user-signed transactions. | Rotate itself. |

## 2. Equipment

- Four hardware wallets with Stellar support, bought directly from the manufacturer, packaging intact. Three for A, B, C. One for G.
- Two hardware security keys for account logins (GitHub, Apple, cloud, registrar, email). These are separate from the wallets.
- Three ways to store seed words that survive fire and water, one per device A, B, C. One more for G.
- Three separate physical locations for A, B, C and their seed backups. A device and its own backup are never kept together. Two devices are never kept together.
- A clean, updated computer for the ceremony, with nothing else running.

## 3. Ceremony

Performed in private, with no cameras, smart speakers or screen sharing.

### 3.1 Initialise the devices

For each of A, B, C and G:

1. Check the packaging, then verify the device is genuine using the manufacturer's own check.
2. Update firmware from the manufacturer's application only.
3. Generate a new seed **on the device**. Never import one.
4. Write the seed words by hand onto the backup. Confirm them on the device.
5. Set a PIN that is unique to that device.
6. Install the Stellar application and note the public key (starts with `G`) in the ceremony log.

### 3.2 Create ADMIN and TREASURY

For each account:

1. Create a fresh Stellar account and fund it with the minimum balance from a personal wallet.
2. In **one transaction**, signed by the account's original key:
   - add A, B and C as signers, weight 1 each;
   - set the low, medium and high thresholds to 2;
   - set the original key's weight to 0.
3. Confirm on a second device, using a public explorer, that the account shows exactly three signers of weight 1, thresholds 2/2/2 and master weight 0.
4. Destroy the original key. It no longer has any authority.

### 3.3 Prove the multisig works before funding it

With only the minimum balance in the account:

1. Sign a harmless transaction (setting a data entry) with **A + B**. It must succeed.
2. Repeat with **A + C**, then **B + C**. Each must succeed.
3. Submit one signed by **A alone**. It must fail.
4. Record the four transaction hashes in the log.

Only after all four results match is the account funded or given any contract role.

### 3.4 Create GUARDIAN

1. Create an account whose only signer is device G.
2. Record its public key. It is given the pause role when contracts are deployed.

### 3.5 Create SPONSOR and FEES

1. Create each signing key in the cloud key service as non-exportable, through infrastructure code, with access limited to the one service that uses it. **[VERIFY]** the service produces standard Ed25519 signatures that Stellar accepts, by signing and submitting one test transaction.
2. Create each Stellar account, then in one transaction: add the cloud key with weight 1; add A, B, C with weight 1 each; set thresholds to low 1, medium 1, high 2; set the original key's weight to 0.
3. Result: the cloud key can do daily work. Changing signers needs two hardware wallets, so a stolen cloud key cannot lock us out and can be removed.
4. Fund each with a small float. Set balance alerts and a daily spend limit in the service.

## 4. Using ADMIN and TREASURY

Every use follows the same steps:

1. The transaction is built by a script in this repository at a tagged commit. The script prints the full transaction and its hash.
2. The hash is recomputed on a second machine from the same inputs. The two must match.
3. Device 1 signs. The details shown on the device are compared with the script's output. **[VERIFY]** how much detail the device shows for contract calls. If it shows only a hash, step 2 is the control and is never skipped.
4. Device 2 signs, with the same comparison.
5. The transaction is submitted and its result confirmed on a public explorer.
6. An entry is added to the admin log: date, purpose, commit, hash, which two devices.

Contract deployments add one step before signing: the built code's hash is compared with the hash recorded at review.

## 5. If something goes wrong

| Event | Response |
|---|---|
| One of A, B, C lost or broken | Use the other two to remove its key and add a replacement device. Then retire the lost device's seed backup. |
| One device possibly seen or copied | Treat as lost. Rotate it out the same day. |
| Two devices lost | Restore from seed backups onto new devices, then rotate every key. |
| G lost | ADMIN revokes the pause role and grants it to a new guardian key. |
| Cloud key suspected compromised | ADMIN removes it from SPONSOR or FEES and adds a new one. Losses are limited to the float. |
| Incident in a live circle | GUARDIAN pauses new deposits. Claims and refunds stay open. ADMIN un-pauses after review. |
| Founder unreachable | Not solved while there is one key holder. See below. |

## 6. Known gap: one key holder

Three devices in three places protect against theft, loss and malware. They do not help if the founder is unavailable: nobody else could un-pause, rotate a key or deploy a fix. User funds would remain safe and claimable, because no admin action is needed to withdraw.

Before public launch, two more people each hold one device. Until then the founder decides whether to leave sealed recovery instructions with counsel.

## 7. Ceremony log template

Kept outside the repository's public history if the repository is ever opened; contains no secrets.

```
Date:
Location:
Present:

Device A  serial (last 4):        public key:
Device B  serial (last 4):        public key:
Device C  serial (last 4):        public key:
Device G  serial (last 4):        public key:

ADMIN account:
  setup transaction:
  test A+B:            test A+C:            test B+C:
  test A alone (must fail):

TREASURY account:
  setup transaction:
  test A+B:            test A+C:            test B+C:
  test A alone (must fail):

GUARDIAN account:
SPONSOR account:       cloud key id:        setup transaction:
FEES account:          cloud key id:        setup transaction:

Seed backup locations confirmed (yes/no, no details):
Deviations from this procedure:
```
