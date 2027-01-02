# cpf-utilities

## 2.0.0

### BREAKING CHANGES

- **Errors** — Replace package-local misuse classes with the shared `BrUtilsCommons` hierarchy (`CpfUtils::CpfUtilsTypeMismatchError` and `CpfUtils::CpfUtilsInvalidArgumentCombinationException`); package markers and shortcut aliases are removed.
- **Dependencies** — Requires `br-utils-commons` `>= 1.0.0, < 2.0.0`, plus `cpf-fmt`, `cpf-gen`, and `cpf-val` `>= 2.0.0, < 2.1.0`.
- Updated dependencies
  - `cpf-fmt`: 1.0.0 → 2.0.0
  - `cpf-gen`: 1.0.0 → 2.0.0
  - `cpf-val`: 1.0.0 → 2.0.0
  - `br-utils-commons`: added `1.0.0`

## 1.0.0

### 🚀 Stable Version Released!

Unified toolkit to deal with CPF (Brazilian personal tax ID): formatting, generation, and validation. Main features:

- **Unified façade**: `CpfUtils` delegates `#format`, `#generate`, and `#is_valid` to `cpf-fmt`, `cpf-gen`, and `cpf-val`.
- **Numeric CPF**: digits-only 11-character IDs formatted as `XXX.XXX.XXX-XX` (no alphanumeric / `slash_key` / `type` options).
- **Quick helpers**: `CpfUtils.format` / `.generate` / `.is_valid` alias mutable `CpfUtils::DEFAULT` (process-wide; prefer `CpfUtils.new` / per-call options under concurrency).
- **Two-tier re-exports**: `CpfUtils::CpfFormatter` / `CpfGenerator` / `CpfValidator` at the façade root; full sibling surface under `CpfUtils::CpfFmt` / `CpfGen` / `CpfVal`.
- **Configurable components**: constructor and setters accept component instances, `*Options`/`Hash` (formatter/generator), or `nil`; validator is instance/`nil`/duck-type only (no `CpfValidatorOptions`).
- **Per-call overrides**: `#format` and `#generate` accept an options `Hash`/instance or keyword overrides (not both); `#is_valid` takes input only.
- **Root siblings**: after `require 'cpf-utilities'`, `CpfFmt`, `CpfGen`, and `CpfVal` remain loadable (same objects as the nests).
- **Structured errors**: façade misuse leaves plus full propagated `CpfFmt` / `CpfGen` / `CpfVal` reference in the [README](./README.md) (complete `StandardError` chains; misuse-then-domain; `on_fail` / `false`).

For detailed usage and API reference, see the [README](./README.md).
