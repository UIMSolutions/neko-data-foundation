# Authorization compatibility review

Reviewed UIM Domains commit be9a44f2c0f87da7959e643120497e1ee61ad088,
authorization/source/uim/domains/authorization/services/policy_evaluator.d.

AccessRequest carries principalId, groups, applicationId, resource, action,
attributes, evaluation time and tenantId. PolicyEvaluator.decide accepts
request, policies and assignments and returns AccessDecision.

## Blocking semantics

- Evaluation grants if any matching assigned active policy grants. No explicit
  deny-overrides behavior is implemented in this evaluator.
- Missing attributes satisfy ne and notIn. This is incompatible with a
  fail-closed missing-attribute requirement unless policy validation or
  evaluator semantics are hardened.
- Numeric comparison uses double with lexical fallback; classification labels
  must not be interpreted as clearance ranks by this comparison.
- Tenant filtering is present for policies and assignments, but resource
  ownership and trusted principal resolution remain caller responsibilities.

## Integration gate

Do not expose catalog access using this evaluator until the required semantics
are resolved and a published compatible dependency is verified. Define trusted
tenant-scoped resource lookup, mandatory attributes, explicit action mapping,
and negative tests for discovery, export, missing attributes and evaluator
failure. Avoid duplicating the generic evaluator in Data Foundation.

No runtime authorization or enforcement is introduced by this review.
