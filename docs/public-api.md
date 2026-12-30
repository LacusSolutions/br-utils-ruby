# Public API change coordination

When a change touches the public API of any `packages/*` package, use this page as the coordination checklist; it ties together the artifacts that must stay in sync.

## What counts as a public API change

A change is public-API if it affects anything a downstream RubyGems consumer would observe:

- Adding, removing, or renaming an exported class, module function, constant, or error
- Changing a method or function signature (parameter name, keyword-only-ness, order, default)
- Adding or removing an option from an options class, or changing an option's `DEFAULT_*`
- Changing raised or constructed error types or their class hierarchy
- Changing the require path or moving a symbol between modules that alters how consumers load it
- Changing gemspec `add_dependency`, `spec.name`, or `required_ruby_version`

Changes that are **not** public-API: specs, CI configs, private helpers, `add_development_dependency`, `Gemfile` / `Gemfile.lock`, `.rubocop.yml`.

## Coordinated artifacts checklist

For every public API change, work through the following in order:

| # | Artifact | Reference |
|---|----------|-----------|
| 1 | Source (`src/`) changes + `errors.rb` + `types.rb` | [architecture.md](./architecture.md), [errors.md](./errors.md) |
| 2 | YARD on all changed/new symbols | [yard.md](./yard.md) |
| 3 | Behavior specs | [unit-tests.md](./unit-tests.md) |
| 4 | README update (options table, usage example, error docs) | [readme-docs.md](./readme-docs.md) |
| 5 | CHANGELOG entry | [changelogs.md](./changelogs.md) |
| 6 | Gemspec `add_dependency` / `required_ruby_version` (if changed) | [packaging.md](./packaging.md), [dependencies.md](./dependencies.md) |
| 7 | Domain parity check (if `cpf-*` / `cnpj-*`) | [domain-parity.md](./domain-parity.md) |
| 8 | Aggregator cascade (if a sub-package changed) | [aggregators.md](./aggregators.md) |

> There is no separate "distribution test" step: the require contract is validated by `require '<gem>'` in the behavior specs plus RuboCop. When a symbol is added/removed, update the entry-file YARD public-API list and any spec that requires it.

## Decision flow

```
src/ change?
  │
  ├─ yes → always update behavior specs (step 3)
  │
  └─ export surface change? (new/removed/renamed public class, helper, constant, error)
       │
       ├─ yes → update README (step 4) and entry-file YARD (step 1)
       │
       └─ user-facing? (src/, gemspec runtime keys, public README)
            │
            ├─ yes → add CHANGELOG entry (step 5)
            │
            └─ dev-only (specs, CI, lint, dev deps) → skip CHANGELOG
```

## Aggregator cascade

When changing a sub-package public API, check whether the aggregator wrapping it needs updating:

| Changed sub-package | Check aggregator |
|--------------------|-----------------|
| `cpf-{fmt,gen,val}` | `cpf-utilities` re-exports + `CpfUtils` class |
| `cnpj-{fmt,gen,val}` | `cnpj-utilities` re-exports + `CnpjUtils` class |
| `cpf-utilities` or `cnpj-utilities` | `br-utilities` (`BrUtils.cpf` / `BrUtils.cnpj`) |

If the aggregator does not yet expose a new symbol or delegate a new method/option, update its `src/` and re-export files. See [aggregators.md](./aggregators.md).
