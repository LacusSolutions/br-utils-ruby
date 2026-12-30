---
id: aggregator-package
title: Aggregator package implementation
scope: packages/cpf-utilities/src/, packages/cnpj-utilities/src/, packages/br-utilities/src/
triggers:
  - implementing or changing an aggregator package
  - adding a method or option to CpfUtils, CnpjUtils, or BrUtils
  - reviewing aggregator src/ structure
  - updating cpf-utilities or cnpj-utilities after a sub-package API change
---

# aggregator-package

Implement and maintain the three aggregator gems (`cpf-utilities`, `cnpj-utilities`, `br-utilities`) that bundle leaf packages into a unified API. The `src/` layout, re-export shape, constructor pattern, `DEFAULT` singleton, and error rules are documented in [`docs/aggregators.md`](../docs/aggregators.md). All paths are relative to the repo root.

## Repository constraints

- Aggregator packages are **thin wrappers**: they delegate to leaf-package instances and add no new business logic.
- Aggregators depend on leaf packages via their published RubyGems versions; leaf packages must not depend on aggregators (see [`dependencies.md`](dependencies.md)).
- Aggregator specs `require` the leaf gems (`require 'cnpj-fmt'`).
- Aggregators define only the misuse leaves they raise themselves; domain errors propagate unchanged from bundled packages (see [`errors.md`](errors.md)).
- The façade constructor and delegating methods must `@raise` the union of the composed components' errors (see [`yard.md`](yard.md)).

## Aggregator cascade after a leaf API change

When a leaf package gains a new option, method, or error:

1. Add or thread the new option through the façade constructor / method kwargs.
2. Extend the `@raise` tags for any new errors.
3. Add a delegation method if the leaf gains a new method.
4. Re-export any new public shortcut from the component file (and, for `br-utilities`, from the matching `cpf_*.rb` / `cnpj_*.rb`).
5. Update the aggregator's `README.md` options table.
6. Add a CHANGELOG entry per [`changelogs.md`](changelogs.md), including an `Updated dependencies` group.

## Checklist

- [ ] Entry file promotes the placeholder module to a class, then requires the façade and re-exports
- [ ] One re-export file per component: nest + main-class / Options / Error shortcuts
- [ ] Façade constructor accepts instance / `*Options` / `Hash` / `nil` per component; settings Hash XOR keywords
- [ ] All delegation methods call component methods directly (no added logic)
- [ ] Property setters fully re-resolve their component
- [ ] `DEFAULT` + class helpers; specs cover mutability and custom-instance independence
- [ ] YARD lists every `@raise` from all composed components
- [ ] New leaf symbols re-exported through the aggregator (and `BrUtils` nests)
- [ ] CHANGELOG entry added if public API changed
- [ ] README options table reflects component option changes
- [ ] Specs validate delegation behavior

## Package-level overrides

Before applying this harness, check whether the target package defines `packages/<pkg>/AGENTS.md` or `packages/<pkg>/.agents/`. If either exists and contradicts this file on the same topic, **follow the package-level instruction** (see [`README.md`](README.md#instruction-precedence)).

## Reference

| Concern | Canonical file |
|---------|---------------|
| Aggregator rules and patterns | [`docs/aggregators.md`](../docs/aggregators.md) |
| Domain aggregator class | `packages/cnpj-utilities/src/cnpj-utilities/cnpj_utils.rb` |
| Re-export shape | `packages/cnpj-utilities/src/cnpj-utilities/cnpj_fmt.rb` |
| Entry-file promotion | `packages/cnpj-utilities/src/cnpj-utilities.rb` |
| Top aggregator façade | `packages/br-utilities/src/br-utilities/br_utils.rb` |
