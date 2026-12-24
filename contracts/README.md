# contracts

Solidity contracts (Foundry): rotating circle, group pot, factory and the post-trade balance check. The only custom code that holds money.

**Status:** workspace only. `src/` is empty until Gate A passes.

## What is here

| Path | Contents |
|---|---|
| `foundry.toml` | Exact compiler (0.8.39), EVM target (Cancun), written-out remappings |
| `lib/` | forge-std v1.16.2 and OpenZeppelin Contracts v5.7.0, as git submodules pinned to a commit |
| `test/workspace/` | Checks that the pinned toolchain behaves as the design assumes |
| `src/`, `script/` | Empty |

## Workspace checks

`test/workspace/CalldataSuffix.t.sol` proves two things with the pinned compiler and OpenZeppelin release:

1. A call behaves the same with and without trailing calldata, made directly or through an EIP-1167 clone. Every transaction we send ends with the Builder Code suffix, so this must hold.
2. The address predicted for a deterministic clone equals the address deployed. The app recomputes a circle's address on the device, so this must hold.

They do not test the circle contracts, which do not exist yet.

## Run

Foundry 1.7.1 is the pinned version. CI installs exactly that release.

```sh
git submodule update --init
```

```sh
forge fmt --check && forge build --sizes && forge test
```

## Rules

- Tests first. Invariant tests for every rule about who can receive money.
- No new external call without a threat-model entry.
- Clock time only, never block numbers.
- Libraries move only from one published release to another, never to a development commit or a release candidate. Check the OpenZeppelin and forge-std release pages and security advisories by hand; Dependabot does not cover them. Review an update like our own code: it is compiled into the contracts.
