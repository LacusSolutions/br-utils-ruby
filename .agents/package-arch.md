---
id: package-arch
title: Package implementation architecture
scope: packages/*/src/**/*.rb
triggers:
  - implementing or changing package source code
  - adding a new class, error, or option
  - designing or reviewing src/ layout
  - adding error handling (raising vs on_fail)
  - changing or adding module-function helpers
  - working on the errors or types modules
---

# package-arch

Follow the repeatable implementation architecture when adding or changing source code in any `packages/*` package. The layouts, archetypes, and code patterns are documented in [`docs/architecture.md`](../docs/architecture.md). All paths are relative to the repo root.

## Repository constraints

- Ruby has **one current generation**: CPF and CNPJ are symmetric modern implementations. Use the CNPJ packages as the canonical reference for every archetype.
- Source lives under `src/`; the entry file is hyphenated to match the require path (`src/<gem>.rb`).
- Package with no configurable options omits the `*_options.rb` file (e.g. `cpf-val`).
- `options` and keyword overrides are mutually exclusive (`*InvalidArgumentCombinationException`) in every class and helper.
- `VERSION` stays `'0.0.0'` in source; the release workflow injects it at publish time.
- Upstream packages must not require downstream ones (see [dependencies](#dependency-direction)).

## Implementation checklist

- [ ] `src/` layout matches the archetype (DV / Val / Fmt / Gen / Foundation / Aggregator)
- [ ] `# frozen_string_literal: true` on every file
- [ ] Public API documented on the entry file; `VERSION = '0.0.0'` left as placeholder
- [ ] Module-function helper present for Val/Fmt/Gen; class is the primary entry point for DV
- [ ] Options are classes with property setters; defaults as `DEFAULT_*` constants; setters reject `nil`
- [ ] `options` argument and keyword overrides are mutually exclusive (`*InvalidArgumentCombinationException`)
- [ ] Errors follow [`errors.md`](errors.md); length failures on Fmt/Val use `on_fail`
- [ ] YARD on all exported symbols per [`yard.md`](yard.md)
- [ ] Tests per [`unit-tests.md`](unit-tests.md)

## Dependency direction

```
br-utils-commons → {cpf,cnpj}-dv → {cpf,cnpj}-{gen,val}
br-utils-commons → {cpf,cnpj}-fmt
{cpf,cnpj}-{fmt,gen,val} → {cpf,cnpj}-utilities → br-utilities
```

`{cpf,cnpj}-fmt` do not depend on `-dv`. To inspect the live graph, see [`docs/dependencies.md`](../docs/dependencies.md#inspecting-internal-dependencies).

## Package-level overrides

Before applying this harness, check whether the target package defines `packages/<pkg>/AGENTS.md` or `packages/<pkg>/.agents/`. If either exists and contradicts this file on the same topic, **follow the package-level instruction** (see [`README.md`](README.md#instruction-precedence)).

## Reference packages

| Archetype | Canonical package | Files |
|-----------|------------------|-----------|
| DV | `cnpj-dv` | `src/cnpj-dv/cnpj_check_digits.rb`, `src/cnpj-dv/errors.rb` (aliases to `br-utils-commons`) |
| Fmt | `cnpj-fmt` | `src/cnpj-fmt/cnpj_formatter.rb`, `..._options.rb`, `cnpj_fmt.rb` |
| Val | `cnpj-val` | `src/cnpj-val/cnpj_validator.rb`, `..._options.rb`, `types.rb` |
| Gen | `cnpj-gen` | `src/cnpj-gen/cnpj_generator.rb`, `..._options.rb`, `cnpj_gen.rb` |
| Foundation | `br-utils-commons` | `src/br-utils-commons/describe_type.rb`, `src/br-utils-commons/errors.rb` |
| Aggregator | `cnpj-utilities` | `src/cnpj-utilities/cnpj_utils.rb` |
| Top aggregator | `br-utilities` | `src/br-utilities/br_utils.rb`, `cpf_*.rb`, `cnpj_*.rb` |
