# Dependency policy

The core is independent of HTTP, databases, AI and neko-platform. Reuse UIM types and validation after API review. The current uim-domains manifest pins uim-foundation 0.2.0 and uim-framework 26.12.3; these are compatibility candidates, not verified latest releases. Use vibe.d at adapter boundaries only. Avoid duplicate identifiers and error types. No cyclic dependencies.

Data contracts, catalog and semantic metadata belong here; business entities remain in uim-domains. Model inference belongs in neko-ai-foundation. Platform deployment belongs in neko-platform.
