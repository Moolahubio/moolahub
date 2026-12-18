# 0002: Cloud provider

**Date:** 18 December 2026 · **Status:** Proposed. Needs the founder's choice.

## What the backend needs

1. A key service that creates **non-exportable Ed25519 keys** and signs raw messages, for the sponsor and fee accounts. Stellar uses Ed25519; a service that only offers other curves cannot be used.
2. Managed PostgreSQL reachable only over a private network.
3. A secrets manager with per-service access and an audit trail.
4. A managed queue with dead-letter handling.
5. Separate staging and production projects with separate billing and access.
6. A region and contract terms that counsel accepts for identity data.

## Recommendation

**Google Cloud**, in two projects (staging, production):

| Need | Service |
|---|---|
| Signing keys | Cloud KMS, Ed25519 signing keys |
| Database | Cloud SQL for PostgreSQL, private IP only |
| Secrets | Secret Manager |
| Queue | Cloud Tasks or Pub/Sub with dead-letter topics |
| API and workers | Cloud Run, separate services for API and each worker |

Reasons: Ed25519 signing has been available in its key service for longest among the large providers, the pieces above are all managed, and there is a region in Africa.

**Amazon Web Services** is an equal alternative if the founder prefers it or already has an account. Its key service added Ed25519 more recently.

## Must be verified before this is accepted

- [ ] Create an Ed25519 key in the key service, sign a Stellar transaction hash with it, and have the network accept the transaction. This is step 3.5 of the key ceremony and takes minutes.
- [ ] Confirm whether a hardware-backed protection level is available for Ed25519 keys in the chosen region.
- [ ] Counsel's view on where identity data may be stored.

## Not recommended for the core database

A hosted database platform with a public endpoint. It is convenient, but identity records and the ledger views should sit on a private network next to the services that use them.

## Cost

No resources are created until the founder confirms. Billing alerts are set on both projects from the first day.
