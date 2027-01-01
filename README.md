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

## Data model capabilities

Use `neko-data-foundation:capabilities` alone in consumers with different UIM versions.
The root package already includes this module. Bind each profile to one endpoint.
A capability means a model is routed. It says nothing about native driver support,
health, permissions, transaction guarantees or disconnected availability.

```d
import neko.data.capabilities;
import std.exception : enforce;
DataCapabilities enabled;
enforce(enabled.add(DataModel.keyValue));
enforce(enabled.satisfies(["key-value"]));
assert(!enabled.satisfies(["key-value", "graph"]));
```

Identifiers are exact, case-sensitive strings. Reject a configuration if any
`add` fails. Empty, duplicate or unknown requirements never match.
Run `dub test :capabilities --compiler=ldc2 --skip-registry=all` offline.
