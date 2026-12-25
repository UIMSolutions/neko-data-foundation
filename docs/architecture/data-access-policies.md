# Data access policies — integration decision

Status: proposed, pending adapter implementation and security review.

UIM Domains already owns tenant-scoped authorization evaluation. See
https://github.com/UIMSolutions/uim-domains/blob/346db29962876f269ad9cb306e062a83b5eddb66/docs/architecture/tenant-scoped-authorization.md

Do not introduce a second generic policy evaluator, principal model or tenant identifier.
Neko Data Foundation supplies product identifiers, classification scheme/version/label
and ownership metadata as resource context. Neko Platform supplies authenticated
tenant, principal and application context, resolves trusted attributes and enforces
the resulting decision before reading, modifying, listing or exporting data.

## Integration requirements

- Missing or invalid context, unavailable evaluator or unknown classification denies access.
- Ownership alone never grants access. Classification labels are not clearance ranks.
- Tenant context must originate from authenticated runtime state.
- Catalog lookup and metadata visibility require authorization as well as payload access.
- No permit may be inferred from an empty policy set.
- Offline operation requires an explicitly approved local policy source and freshness rules.
- Audit decisions without leaking sensitive resource metadata to unauthorized callers.

## Acceptance criteria for a subsequent adapter

Test same-tenant grants, cross-tenant denial, missing context, disabled and expired
assignments, unknown classification, evaluator failure, unauthorized discovery and export.
Verify published UIM Domains dependency and exact API compatibility before adding it.
Deny-overrides and attribute semantics must be verified against the actual evaluator,
not assumed from this document.

This decision does not implement enforcement or certify the existing catalog for
classified data. Existing in-memory APIs remain internal reference implementations.
