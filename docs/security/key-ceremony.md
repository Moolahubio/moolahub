# Admin key procedure (Safe on Base)

**Date:** 20 December 2026 · Replaces the Stellar key ceremony.

How Moolahub's admin keys are created, checked, used and replaced. Rehearsed in full on Base Sepolia before it is done on mainnet. The founder performs every step; no key, seed or PIN is ever typed into a chat, a document, a password manager entry shared with anyone, or this repository.

## 1. What is created

| Name | Type | Signers | Controls |
|---|---|---|---|
| **Admin Safe** | Safe, 2-of-3 | Devices A, B, C | Proposes and executes through the timelock; un-pauses |
| **Timelock** | Standard timelock contract, 48-hour delay | — | Owns the factory's settings |
| **Treasury Safe** | Safe, 2-of-3 | Devices A, B, C | Receives fees; funds the keeper and gas credits |
| **Guardian Safe** | Safe, 1-of-2 | Device G, with device B as backup | Pause; bounded grace extension |
| **Deployer** | One-time key on device A, a separate address | — | Deploys, then holds nothing |
| **Keeper** | Key in the cloud key service, never exported | — | Calls functions anyone may call |

Timelock roles: the Admin Safe is the only proposer, canceller and executor. The timelock administers itself, so its own roles can change only through its own delay. Nobody else has a role.

## 2. Equipment

- Four hardware wallets bought directly from two different manufacturers: A and C from one, B and G from the other.
- A separate phone or computer used only to check transactions (section 5).
- Steel seed backups, one per device.
- Three locations. **Each location holds exactly one admin key**: the device and its own backup, in separate containers. A backup is as good as the device, so a backup of one key is never stored where another key is. Anyone who gets into one location gets one key of three; if one location is destroyed, the other two replace that key.

| Location | Holds |
|---|---|
| 1 (home) | Device A and its backup; device G |
| 2 | Device B and its backup; backup of G |
| 3 | Device C and its backup |

The backup protects against a device failing, not against losing a location. Losing a location is covered by the 2-of-3.

## 3. Setting up the devices

For each device, alone and offline:

1. Check the packaging and run the manufacturer's authenticity check.
2. Update firmware from the manufacturer's own application.
3. Generate a new seed **on the device**. Never import or type a seed.
4. Record the seed on steel. Verify it using the device's own check.
5. Set a PIN that is not used anywhere else.
6. Record the device's Base address (public) in `docs/security/addresses.md`.
7. Send a few cents of ETH on Base to the address and sign one transaction back, to prove the device signs.

## 4. Creating the Safes and timelock

1. Create each Safe from Safe's official interface, on Base, using the current recommended contract version. Confirm the version and the factory address against Safe's published deployments.
2. For each new Safe, read from the chain (not from the interface): owners, threshold, **no modules, no guard, no fallback handler other than the default**.
3. Deploy the timelock with the 48-hour delay and the roles in section 1. Read its roles from the chain. Confirm the deployer has none.
4. Exercise each Safe once:
   - Admin: queue a harmless timelock action, wait, execute.
   - Admin: queue and cancel one.
   - Treasury: send a few cents out and back.
   - Guardian: pause and (Admin) un-pause a test contract.
5. Record every address and transaction in `docs/security/addresses.md`.

## 5. Signing a Safe transaction

Every time, without exception:

1. **Prepare.** I write the transaction and a plain explanation: what it calls, with what values, and what will be different afterwards.
2. **Simulate** it and read the state changes.
3. **Recompute the hashes** (domain, message and Safe transaction hash) with an independent tool on the checking device, from the raw values, not from the interface.
4. **Compare** three things: the independent hash, the interface, and what the hardware wallet's own screen shows. Any mismatch: stop.
5. **Refuse** if the operation type is a delegate-call, unless that specific transaction has been justified in writing beforehand.
6. **Sign** on the first device. Travel to, or retrieve, the second. Repeat steps 3 and 4 before the second signature.
7. **Record** the transaction and its purpose in the admin log.

For timelock actions the same is done twice: when queuing and when executing.

## 6. What must never happen

- A seed typed, photographed, spoken to an assistant, or stored on a connected device.
- Two of A, B, C, or their backups, in one place outside a signing session.
- A module, guard or delegated role added to any Safe.
- Signing something the hardware wallet cannot display in a form that matches the independent check.
- Signing under time pressure. A request that insists on urgency is treated as an attack.

## 7. If something is lost or stolen

| Event | Action |
|---|---|
| One of A, B, C fails or is lost, backup intact | Use the other two to replace that key in the Admin and Treasury Safes with a new device and a new seed. Do not keep using the old seed. |
| One of A, B, C stolen | Same, immediately. Assume the PIN will fall. |
| A backup missing | Treat as that key stolen. |
| A whole location lost | That key is gone. Use the other two to replace it, and choose a new third location. |
| Device G lost or stolen | Remove it from the Guardian Safe using device B; add a new one. If nuisance pauses occur meanwhile, Admin un-pauses. |
| Two of A, B, C compromised | Guardian pauses. Remaining options are limited to what the timelock delay allows; this is why locations are separate. |

## 8. Before public launch

One person holding all three admin keys is accepted for the pilot only. Before Gate D:

1. Two further key holders, each with their own device and seed, generated by them. Who they are is not written in this repository, in any document, or in chat. Only their public addresses are recorded.
2. Admin and Treasury become 2-of-3 across three people, or 3-of-5 if a fourth and fifth are available.
3. Sealed written instructions, held by counsel, for what to do if the founder is unavailable.
4. The incident procedure rehearsed with all holders.

## 9. Rehearsal record

The Base Sepolia rehearsal and the mainnet procedure are each recorded as proof 8 in `docs/proofs/proof-record.md`.
