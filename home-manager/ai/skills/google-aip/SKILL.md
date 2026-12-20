---
name: google-aip
description: Google API Improvement Proposals (AIP) as the best-practice baseline for API design and review. Use whenever the user designs, implements, reviews or changes an API surface — protobuf/gRPC/REST/OpenAPI schemas, resource names, standard methods (Get/List/Create/Update/Delete), custom methods, field naming, pagination, filtering, field masks, errors, long-running operations, idempotency/request IDs, versioning, backwards compatibility, batch methods, soft delete, client-library behavior — even if they never say "AIP" or "Google". Consult it before proposing any API shape, not after.
---

# Google AIP as the API best-practice baseline

The AIP originals are a local git clone (`aip/<category>/<id>.md`). Treat them as the source of truth: they change, and memory of them is often subtly wrong (e.g. which verbs are allowed, required vs. recommended). Read the file, don't recall it.

## Locate the source

1. Use `$GOOGLE_AIP_DIR` if set, else `~/dev/google.aip.dev`. Check `aip/general/0158.md` exists.
2. Not found: `gh api repos/aip-dev/google.aip.dev/contents/aip/general/<id>.md -H 'Accept: application/vnd.github.raw'` (category: see `references/index.md`).
3. Neither works: say AIP could not be read and mark any AIP claim as unverified.

## Workflow

1. Identify which design decisions the task contains (see the map below). Do this before sketching the API.
2. Read the matching AIPs in full with `Read`. Read the linked AIPs too when the guidance says "see AIP-N" and it affects the decision. To find more: `rg -il '<term>' <dir>/aip`.
3. Apply the guidance. Wording matters: **must** / **must not** are requirements, **should** / **may** are recommendations. Report a deviation from a *must* as a defect, a deviation from a *should* as a judgment call.
4. Cite AIP numbers next to the decision (e.g. "page_token, per AIP-158") so the user can verify. Cite only what you actually read this session.
5. If the project deliberately diverges (existing REST API, non-proto, public contract already shipped), follow AIP's intent where it fits and name the divergence in one line rather than silently dropping it. Backwards compatibility (AIP-180) wins over style for already-shipped APIs.
6. For reviews: output findings as `AIP-N: problem → fix`, ordered by severity (must violations first). Don't invent rules AIP does not state.

Only `state: approved` AIPs are authoritative. `reviewing` and `draft` ones are proposals; say so when you rely on them. AIPs below 2000 are general and apply to any API; 25xx–26xx Google Cloud, 27xx Google Apps, 3xxx Actions on Google/Firebase, 41xx auth, 42xx client libraries — apply those only when the project is in that domain.

## Decision → AIP map

| Decision | Read |
|---|---|
| Resource modelling, naming of resources, types, references | 121, 122, 123, 124, 213, 215 |
| Standard methods | 131 Get, 132 List, 133 Create, 134 Update, 135 Delete; 130 overview |
| Custom methods (non-CRUD verbs) | 136 |
| HTTP/gRPC mapping, URLs | 127 |
| Field names, types, units, time, enums, repeated, sensitive, standard fields | 140–149, 126, 202, 203 |
| Pagination | 158 (+ 4233 for client side) |
| Filtering, ordering, field masks, partial responses | 160, 161, 157 |
| Update semantics, unset vs default, server-modified values | 134, 149, 129, 128 |
| Long-running operations, jobs, import/export | 151, 152, 153 |
| Idempotency, retries, request IDs | 155, 194, 4221 |
| Concurrency (etag), freshness | 154 |
| Singleton, soft delete, expiration, revisions, states | 156, 164, 214, 162, 216 |
| Batch methods | 231, 233, 234, 235 |
| Errors | 193 (+ 143 codes) |
| Versioning, stability, compatibility | 185, 184, 181, 180, 205, 3 |
| File layout, documentation, naming conventions | 191, 192, 190 |
| Authorization, auth flows | 211; 4110–4119 |
| Client libraries | 4210–4236, 4290 |

Not in the map? Open `references/index.md` (all AIPs with title and state) and pick by title.

## Notes

- AIP is written for protobuf + gRPC with REST transcoding. For plain REST/OpenAPI/GraphQL, translate the rule (field names, method semantics, error model) rather than dismissing it.
- Prefer one coherent API over mixing AIP rules with ad-hoc conventions: if the codebase already follows some of them, match its existing choices unless they violate a *must*.
