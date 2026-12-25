# neko-data-foundation

Vendor-independent foundation for the Neko Platform. Owns data product contracts, metadata, catalog and semantic models. Independent of AI services.

## Architecture

- Dlang and LDC on Linux; DUB package management.
- Reuse UIM Foundation and UIM Framework APIs after compatibility review.
- Transport-independent core; vibe.d adapters at service boundaries.
- No dependency on neko-platform; no cyclic dependencies.
- Local and disconnected deployment are design goals, not certified security properties.

## Roadmap

Initial target: 0.1.0. Establish contracts, tests and CI before implementing platform services.
