# api

TypeScript API (Fastify, OpenAPI contract, PostgreSQL): sign-in verification, intents, relay to Privy, read models.

**Status:** skeleton only. One route, `GET /healthz`. Nothing here reads or moves money, and a test fails if any other route is added. Product endpoints wait for Gate A.

## What is here

| Path | Contents |
|---|---|
| `.node-version` | Exact Node.js version (26.15.1, the current long-term support line) |
| `.npmrc` | Exact versions only; package install scripts are off |
| `package-lock.json` | Every dependency at an exact version with its checksum |
| `src/app.ts` | The application and its one route |
| `src/config.ts` | Reads `PORT`; refuses anything that is not a valid port |
| `src/server.ts` | Starts the service and shuts it down cleanly |
| `test/` | Tests, run by Node's built-in test runner |

Runtime dependencies: Fastify, and nothing else. TypeScript runs directly in Node for tests and is compiled for production.

## Run

Use the Node.js version in `.node-version`.

```sh
npm ci
```

```sh
npm run typecheck && npm test && npm run build
```

## Rules

- No secrets in this folder. Configuration comes from the environment at run time.
- Money amounts are integer base units, sent as strings. Never floating point.
- A new dependency needs a reason. Each one is code we ship.
