---
id: yard
title: YARD conventions
scope: packages/*/src/**/*.rb
triggers:
  - adding or updating YARD comments
  - documenting a new class, method, or constant
  - reviewing documentation on a changed API
  - adding @raise, @param, or @return tags
---

# yard

Write and maintain YARD comments for all exported and internal API symbols across br-utils-ruby packages. Markup, tag conventions, and worked examples are documented in [`docs/yard.md`](../docs/yard.md). All paths are relative to the repo root.

## Repository constraints

- **All public symbols get YARD**: modules, exported classes, methods, module functions, constants, and error classes.
- RuboCop `Style/Documentation` is **disabled**; YARD is the documentation standard, not `# @return` noise to satisfy a cop.
- Do **not** narrate implementation steps or restate what the code obviously does. Document intent, behavior, constraints, and what can go wrong.
- Tone: concise and user-facing, as if writing RubyGems package documentation.
- Follow the reference implementations: `packages/cnpj-gen/src/cnpj-gen/cnpj_generator.rb`, `cnpj_generator_options.rb`, `errors.rb`, `cnpj-gen.rb`.

## Before writing YARD

1. Read the symbol's source and any related options and errors files.
2. Identify: what it does, what can go wrong (errors raised or `on_fail` invoked), what options control behavior.
3. Skim YARD in sibling files in the same package and match their style and verbosity.

## Checklist

- [ ] Every entry file has a module comment listing the public API and error categories
- [ ] Every exported class, method, and module function has a comment
- [ ] `@raise` lists every propagating error with a concrete class + trigger
- [ ] `on_fail`-based failures (Fmt / Val) are mentioned where relevant
- [ ] Constants and `DEFAULT_*` values have comments
- [ ] Identifiers use `+plus+`; cross-refs use `{Class}` / `{#method}`
- [ ] No narration of obvious code

## Package-level overrides

Before applying this harness, check whether the target package defines `packages/<pkg>/AGENTS.md` or `packages/<pkg>/.agents/`. If either exists and contradicts this file on the same topic, **follow the package-level instruction** (see [`README.md`](README.md#instruction-precedence)).

## Reference

| Concern | Canonical example |
|---------|-------------------|
| YARD conventions and examples | [`docs/yard.md`](../docs/yard.md) |
| Class + method comments | `packages/cnpj-gen/src/cnpj-gen/cnpj_generator.rb` |
| Options class | `packages/cnpj-gen/src/cnpj-gen/cnpj_generator_options.rb` |
| Error hierarchy comments | `packages/cnpj-gen/src/cnpj-gen/errors.rb` |
| Entry-file module comment | `packages/cnpj-gen/src/cnpj-gen.rb` |
| Helper `@example` | `packages/cnpj-gen/src/cnpj-gen/cnpj_gen.rb` |
