---
id: errors
title: Error hierarchy standard
scope: packages/*/src/**/errors.rb, packages/*/README.md
triggers:
  - adding, renaming, raising, or constructing an error class
  - documenting error classes in README or YARD
  - designing or reviewing a package errors.rb
  - changing rescue targets or the Error marker module
---

# errors

Follow the error hierarchy standard in [`docs/errors.md`](../docs/errors.md) **exactly** when describing, categorizing, and documenting every error class a library raises or constructs for callbacks. Do not invent alternate hierarchies, mix categories, or skip required documentation sections. All paths are relative to the repo root.

Apply this harness whenever designing, implementing, renaming, raising, constructing, or documenting error classes in any package under `packages/*`.

## Mandatory rules (summary)

- Exactly two categories: **API misuse** vs **Domain error**; every error belongs to one.
- Native superclass mapping: `TypeError` / `ArgumentError` for misuse; `RangeError` via `DomainError` for domain leaves.
- Every custom error `include`s the package `Error` marker module.
- Every domain leaf (including `ValidationError`) inherits from `DomainError`; misuse errors never do.
- Callback-delivered (`on_fail`) errors use the same hierarchy; type the callback error argument as `DomainError`.
- Define only leaves the package raises or constructs, and define no unused skeleton leaves.
- README error docs include the five-part entries, summary table, and four-level rescue-granularity section from [`docs/errors.md`](../docs/errors.md).

## Agent checklist

Before finishing any task that adds, changes, or documents errors:

1. Every custom error belongs to exactly one category: API misuse or domain.
2. Every custom error inherits from the correct native superclass per the mapping table.
3. Every custom error `include`s the package `Error` marker module.
4. Every domain leaf (including `ValidationError`) inherits from `DomainError`, not bare `RangeError` or `ArgumentError`.
5. Misuse errors do not inherit from `DomainError`.
6. Only define catalog leaves that the package raises or constructs; do not ship unused public error classes.
7. Callback-delivered failures type the error argument as `DomainError` and document the construct-and-pass path.
8. Leaf names follow the naming conventions; unqualified `Error` is only the marker module.
9. Each raised or constructed error has a five-part documentation entry (chain, category, when, example, rescue/handle).
10. A summary table exists with the required columns and ordering, listing only defined failure modes.
11. A rescue-granularity section exists with the four levels above, using real library classes.
12. No docs mention `rescue Exception` or inheriting from `Exception` directly.

## Package-level overrides

Before applying this harness, check whether the target package defines `packages/<pkg>/AGENTS.md` or `packages/<pkg>/.agents/`. If either exists and contradicts this file on the same topic, **follow the package-level instruction** (see [`README.md`](README.md#instruction-precedence)).

## Reference

| Concern | Canonical file |
|---------|---------------|
| Error hierarchy standard | [`docs/errors.md`](../docs/errors.md) |
| Lean DV hierarchy | `packages/cnpj-dv/src/cnpj-dv/errors.rb` |
| Full Fmt hierarchy (`on_fail` length) | `packages/cnpj-fmt/src/cnpj-fmt/errors.rb` |
| Gen hierarchy | `packages/cnpj-gen/src/cnpj-gen/errors.rb` |
| README documentation shape | `packages/cnpj-gen/README.md` (`## API` errors) |
