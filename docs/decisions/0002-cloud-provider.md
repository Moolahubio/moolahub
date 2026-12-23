# 0002: Cloud provider

**Date:** 18 December 2026, revised 20 December 2026 for Base · **Status:** Decided on 21 December 2026: Google Cloud.

## What the backend needs

1. A key service that creates a **non-exportable secp256k1 key** and signs with it, for the keeper. This is the curve Base uses. The keeper is the only signing key the backend has, and it holds only its own gas money.
2. Managed PostgreSQL reachable only over a private network.
3. A secrets manager with per-service access and an audit trail (Privy app secret, provider keys, webhook secrets).
4. A managed queue with dead-letter handling.
5. Separate staging and production projects with separate billing and access.
6. A region and contract terms that counsel accepts for personal data.

## Decision

**Google Cloud**, in two projects (staging, production):

| Need | Service |
|---|---|
| Keeper key | Cloud KMS, secp256k1 signing key |
| Database | Cloud SQL for PostgreSQL, private IP only |
| Secrets | Secret Manager |
| Queue | Cloud Tasks or Pub/Sub with dead-letter topics |
| API and workers | Cloud Run, separate services for the API and each worker |

Amazon Web Services was the alternative considered. Nothing in the design depends on the choice.

## To verify when the projects exist

- [ ] Create a secp256k1 key in the key service, sign a Base Sepolia transaction with it, and have the network accept it.
- [ ] Confirm whether a hardware-backed protection level is available for that key type in the chosen region.
- [ ] Counsel's view on where personal data may be stored.

## Not recommended for the core database

A hosted database platform with a public endpoint. It is convenient, but personal data and the read models should sit on a private network next to the services that use them.

## Cost

No resources are created until the founder confirms. Billing alerts are set on both projects from the first day.
