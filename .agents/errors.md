---
id: errors
title: Error hierarchy standard
scope: packages/commons/src/br-utils-commons/errors.rb, packages/*/src/**/errors.rb, packages/*/README.md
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

- Every custom error class is canonically defined in `packages/commons/src/br-utils-commons/errors.rb` as flat constants under `BrUtilsCommons`, then re-exported as constant aliases in package `errors.rb` files. Old generic short names are removed.
- Three roots, abstract by convention: `BrUtilsException < RangeError`, `BrUtilsTypeError < TypeError`, `BrUtilsArgumentError < ArgumentError`.
- Package domain bases extend `CnpjUtilsException`/`CpfUtilsException` (which extend `BrUtilsException`); package type bases extend `CnpjUtilsTypeError`/`CpfUtilsTypeError` (which extend `BrUtilsTypeError`); leaves extend their package base.
- Every `*InvalidArgumentCombinationException` extends `BrUtilsArgumentError` directly.
- Every custom error (roots, bases, leaves, aggregator classes) includes the single shared `BrUtilsCommons::Error` marker module. Per-package marker modules and error-shortcut aliases are removed.
- Type errors store `actual_input`, `actual_type`, `expected_type` (options type errors also `option_name`); use `BrUtilsCommons.describe_type`, except the three aggregator settings type-mismatch leaves, which preserve the legacy `actual_input.class` message wording and store that class name in `actual_type` (with `expected_type` defaulting to `'Hash'` and used in the message).
- Callback-delivered (`on_fail`) errors are constructed as `*InputLengthException` and typed as the package domain base in docs.
- Define only leaves the package raises or constructs; do not ship unused skeleton leaves.
- README error docs include the five-part entries, summary table, and rescue-granularity section from [`docs/errors.md`](../docs/errors.md).

## Agent checklist

Before finishing any task that adds, changes, or documents errors:

1. Every custom error belongs to exactly one of the three roots: domain (`BrUtilsException`), type (`BrUtilsTypeError`), or argument (`BrUtilsArgumentError`).
2. Package bases and leaves follow the common hierarchy and are defined in `br-utils-commons`, not duplicated locally.
3. Package `errors.rb` re-exports the same class objects as aliases and requires `br-utils-commons`.
4. Every custom error includes `BrUtilsCommons::Error`; no package-level `Error` marker or removed shortcut aliases remain.
5. Misuse errors never inherit from a domain base; argument-combination errors extend `BrUtilsArgumentError` directly.
6. Only define/re-export leaves that the package raises or constructs.
7. Callback-delivered failures type the error argument as the package domain base and document the construct-and-pass path.
8. Leaf names follow the descriptive shape-prefixed conventions; unqualified `Error` is only the shared marker module.
9. Each raised or constructed error has a five-part documentation entry (chain, category, when, example, rescue/handle).
10. A summary table exists with the required columns and ordering, listing only defined failure modes.
11. A rescue-granularity section exists with the four levels above, using real library classes.
12. No docs mention `rescue Exception` or inheriting from `Exception` directly; docs do not mention removed classes.

## Package-level overrides

Before applying this harness, check whether the target package defines `packages/<pkg>/AGENTS.md` or `packages/<pkg>/.agents/`. If either exists and contradicts this file on the same topic, **follow the package-level instruction** (see [`README.md`](README.md#instruction-precedence)).

## Reference

| Concern | Canonical file |
|---------|---------------|
| Error hierarchy standard | [`docs/errors.md`](../docs/errors.md) |
| Canonical hierarchy definitions | `packages/commons/src/br-utils-commons/errors.rb` |
| Shared marker and hierarchy docs | `packages/commons/README.md` (`## Errors`) |
| Fmt hierarchy (`on_fail` length) | `packages/cnpj-fmt/README.md` |
| Gen hierarchy | `packages/cnpj-gen/README.md` |
| README documentation shape | `packages/cnpj-gen/README.md` (`## API` errors) |
