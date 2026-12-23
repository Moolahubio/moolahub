# ios

Native Swift and SwiftUI app.

**Status:** package skeleton only. No product code before Gate A (proofs 1 to 3) passes. See `docs/plan/execution-plan.md`.

## What is here

| Path | Contents |
|---|---|
| `MoolahubKit/` | Swift package for code with no user interface, so it builds and tests without the app |
| `MoolahubKit/Sources/MoolahubCore/` | Empty namespace. The transaction-checking module goes here after Gate A. |
| `MoolahubKit/Tests/` | One workspace check: the package is compiled in Swift 6 mode |

The app target itself is not created yet. It needs the bundle identifier, which is still open.

## Run

```sh
cd ios/MoolahubKit && swift build && swift test
```

## Rules

- Swift 6 language mode. Data races are compile errors.
- The Privy SDK, when added, is pinned to an exact version.
- No sample balances, demo accounts or mocked provider responses in any build that ships.
