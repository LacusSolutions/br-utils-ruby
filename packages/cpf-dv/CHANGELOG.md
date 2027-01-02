# cpf-dv

## 2.0.0

### BREAKING CHANGES

- **Errors** — Unify custom errors with the shared `BrUtilsCommons` hierarchy (`CpfDV::CpfCheckDigitsException`, `CpfDV::CpfCheckDigitsTypeError`, and descriptive leaves re-exported from commons); package-specific markers and short error names are removed.
- **Dependencies** — Replace `lacus-utils` with `br-utils-commons`; update requires to `br-utils-commons`.
- Updated dependencies
  - `lacus-utils`: 1.1.0 → `br-utils-commons`: 1.0.0

## 1.0.0

### 🚀 Stable Version Released!

Utility class to calculate check digits on CPF (Brazilian Individual Tax ID). Main features:

- **Flexible input**: Accepts a `String` or `Array` of strings (formatted or raw).
- **Format agnostic**: Automatically strips non-digit characters before processing.
- **Lazy evaluation**: `CpfDV::CpfCheckDigits` computes `first`, `second`, `both`, and `cpf` only on first access, then caches.
- **Eligibility gates**: Rejects wrong types, invalid length (not 9–11 digits), and repeated base digits.
- **Error handling**: Lean catalog with `CpfDV::Error` marker, `TypeMismatchError` (`TypeError`), plus `InvalidLengthError` / `ValidationError` under `DomainError`.
- **Minimal dependencies**: Requires `lacus-utils` for reusable utilities.

For detailed usage and API reference, see the [README](./README.md).
