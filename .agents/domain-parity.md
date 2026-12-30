---
id: domain-parity
title: CPF ↔ CNPJ domain parity
scope: packages/cpf-*/src/, packages/cnpj-*/src/
triggers:
  - porting a CPF feature to CNPJ (or vice versa)
  - reviewing a PR that touches cpf-* and cnpj-* symmetrically
  - checking whether a CNPJ counterpart exists for a CPF change
  - deciding whether a divergence is intentional
---

# domain-parity

Use this harness when a change touches CPF packages and you need to determine whether the symmetric CNPJ package requires the same change, or vice versa. Package pairing, intentional divergences, and the comparison file list are documented in [`docs/domain-parity.md`](../docs/domain-parity.md). All paths are relative to the repo root.

## Repository constraints

- **Same generation.** Unlike the PHP subrepo, CPF and CNPJ packages in Ruby are at the **same generation**: both use options classes with property setters, the two-category error hierarchy, and RSpec Better Specs. There is no migration asymmetry; parity is the default expectation.
- **Always check the counterpart.** When you change a `cpf-*` package, verify whether the `cnpj-*` counterpart needs the same change (and vice versa).
- Do **not** silently skip the counterpart: either apply the symmetric change or document why it doesn't apply.
- Intentional divergences are cataloged in [`docs/domain-parity.md`](../docs/domain-parity.md#intentional-divergences-not-bugs); they are not bugs.

## Parity workflow

When changing a `cpf-*` or `cnpj-*` package:

1. Identify the counterpart from the pairing table in [`docs/domain-parity.md`](../docs/domain-parity.md#package-pairing).
2. Check if the same issue or feature applies to the counterpart (same archetype, same `src/` structure per [`package-arch.md`](package-arch.md)).
3. If parity applies, open or note a corresponding change for the counterpart.
4. If the divergence is intentional, no action is needed; note it in the CHANGELOG body if user-visible.
5. If you are unsure, ask the developer.

## Symmetry checklist

When a feature or fix is applied to one domain, verify the following in the counterpart:

- [ ] Same change in the main class if logic is symmetric
- [ ] Same change in the options class if a new option is added (respecting divergences)
- [ ] Same new error class in `errors.rb` if a new failure case is introduced ([`errors.md`](errors.md))
- [ ] Same `@raise` tags in YARD per [`yard.md`](yard.md)
- [ ] Same spec cases per [`unit-tests.md`](unit-tests.md)
- [ ] Both packages in the CHANGELOG entries if user-facing per [`changelogs.md`](changelogs.md)
- [ ] Both READMEs updated per [`readme-docs.md`](readme-docs.md) if options or defaults change

## Package-level overrides

Before applying this harness, check whether the target package defines `packages/<pkg>/AGENTS.md` or `packages/<pkg>/.agents/`. If either exists and contradicts this file on the same topic, **follow the package-level instruction** (see [`README.md`](README.md#instruction-precedence)).
