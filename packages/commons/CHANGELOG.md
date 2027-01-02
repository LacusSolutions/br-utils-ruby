# br-utils-commons

## 1.0.0

### 🚀 Stable Version Released!

Initial release of `br-utils-commons` on RubyGems: shared utilities for BR Utils Ruby packages (rebranded from `lacus-utils`). Main features:

- **Type description**: `BrUtilsCommons.describe_type` returns Ruby-native type labels (`nil`, `hash`, `symbol`, `integer number`, and array notation like `number[]` or `(number | string)[]`).
- **Random sequences**: `BrUtilsCommons.generate_random_sequence` draws `:numeric`, `:alphabetic`, or `:alphanumeric` strings from a cryptographically secure `SecureRandom` RNG.
- **Strict validation**: `generate_random_sequence` raises `ArgumentError` on a negative `size` or an unknown `type`.
- **Zero dependencies**: no external runtime gems required; targets Ruby `>= 3.1`.
- **Error hierarchy**: Canonical `BrUtilsCommons` error classes (domain, type, and argument-combination roots, package bases, and descriptive leaves) with the shared `BrUtilsCommons::Error` marker for all BR Utils packages.

For detailed usage and API reference, see the [README](./README.md).
