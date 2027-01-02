# Error hierarchy standard

Every package under `packages/*` documents every error class it raises or constructs for callbacks using the rules below. All custom error classes are defined canonically in `br-utils-commons` and re-exported by each package under its own namespace as constant aliases to the same class objects. Do not invent alternate hierarchies, mix categories, or skip required documentation sections.

## 1. Core principle

Custom errors fall into **three roots**, and every abstract or concrete error class in the library belongs to **exactly one** of them:

| Root | Category | Meaning |
|---|---|---|
| `BrUtilsException < RangeError` | **Domain errors** | The call was structurally correct, but a value violates a business/domain rule (out-of-range number, invalid string/array length, invalid enum value, forbidden characters, etc.). Only detectable at runtime, against actual data. |
| `BrUtilsTypeError < TypeError` | **API misuse errors** | The caller supplied an argument of the wrong runtime type. Generally detectable without running business logic. |
| `BrUtilsArgumentError < ArgumentError` | **API misuse errors** | The caller combined arguments in a way that does not match any valid API signature (for example, an `options` argument together with keyword overrides), or omitted a required argument. |

When documenting any raised or callback-delivered error, always state which category it belongs to and why.

## 2. Native superclass mapping and hierarchy

All custom errors live under flat constants in `BrUtilsCommons` (canonical definitions in `packages/commons/src/br-utils-commons/errors.rb`). Packages re-export the same class objects under their existing namespaces.

```text
BrUtilsCommons::Error  (marker module included by every custom error)

BrUtilsCommons::BrUtilsException < RangeError
├── BrUtilsCommons::CnpjUtilsException
│   ├── CnpjCheckDigitsException
│   ├── CnpjFormatterException
│   ├── CnpjGeneratorException
│   └── CnpjValidatorException
└── BrUtilsCommons::CpfUtilsException
    ├── CpfCheckDigitsException
    ├── CpfFormatterException
    ├── CpfGeneratorException
    └── CpfValidatorException

BrUtilsCommons::BrUtilsTypeError < TypeError
├── BrUtilsCommons::CnpjUtilsTypeError
│   ├── CnpjCheckDigitsTypeError
│   ├── CnpjFormatterTypeError
│   ├── CnpjGeneratorTypeError
│   └── CnpjValidatorTypeError
└── BrUtilsCommons::CpfUtilsTypeError
    ├── CpfCheckDigitsTypeError
    ├── CpfFormatterTypeError
    ├── CpfGeneratorTypeError
    └── CpfValidatorTypeError

BrUtilsCommons::BrUtilsArgumentError < ArgumentError
└── every *InvalidArgumentCombinationException leaf (shape-prefixed)
```

Rules:

- Concrete leaves extend their package base (e.g. `CnpjCheckDigitsInputLengthException < CnpjCheckDigitsException`, `CnpjFormatterOptionsTypeError < CnpjFormatterTypeError`). They never inherit directly from a native class.
- Package base classes are **abstract by convention**: YARD and READMEs mark them abstract, but there is no runtime guard preventing direct instantiation.
- Every `*InvalidArgumentCombinationException` extends `BrUtilsCommons::BrUtilsArgumentError` directly, never a domain or type base.
- The three roots are also abstract by convention and inherit from the native Ruby class matching their semantic meaning.
- Never document or recommend `rescue Exception` or inheriting directly from `Exception`. All library errors ultimately descend from `StandardError` through one of the native classes above.
- All type-error leaves store `actual_input`, `actual_type`, and `expected_type`; option type-error leaves also store `option_name`. Use `BrUtilsCommons.describe_type` for standard `actual_type` labels; the three aggregator settings type-mismatch leaves preserve the legacy message form using `actual_input.class` (for example `Got String.`, `Got Array.`, `Got FalseClass.`) and store that class name in `actual_type`, with `expected_type` defaulting to `'Hash'` and used in the message.

## 3. Required shared marker for library-wide rescue

`br-utils-commons` defines a single non-class marker module, and every custom error includes it:

```ruby
module BrUtilsCommons
  module Error; end
end
```

Every custom error class — roots, package bases, concrete leaves, and aggregator errors — includes `BrUtilsCommons::Error`. The old per-package marker modules and error-shortcut aliases are removed.

**Reason:** Ruby only supports single inheritance, so a marker module lets the library offer native-compatible rescue behavior and a library-wide rescue across all packages at the same time.

## 4. Package bases and concrete leaf catalog

Each domain package defines one domain base (extending its domain root) and one type base (extending its domain type root), then its concrete leaves:

| Package | Domain base | Type base |
|---|---|---|
| `cnpj-dv` | `CnpjCheckDigitsException` | `CnpjCheckDigitsTypeError` |
| `cnpj-fmt` | `CnpjFormatterException` | `CnpjFormatterTypeError` |
| `cnpj-gen` | `CnpjGeneratorException` | `CnpjGeneratorTypeError` |
| `cnpj-val` | `CnpjValidatorException` | `CnpjValidatorTypeError` |
| `cpf-dv` | `CpfCheckDigitsException` | `CpfCheckDigitsTypeError` |
| `cpf-fmt` | `CpfFormatterException` | `CpfFormatterTypeError` |
| `cpf-gen` | `CpfGeneratorException` | `CpfGeneratorTypeError` |
| `cpf-val` | `CpfValidatorException` | `CpfValidatorTypeError` |

Aggregators re-export their own leaves (`CnpjUtilsTypeMismatchError`, `CnpjUtilsInvalidArgumentCombinationException`, `CpfUtilsTypeMismatchError`, `CpfUtilsInvalidArgumentCombinationException`, `BrUtilsTypeMismatchError`, `BrUtilsInvalidArgumentCombinationException`) and their root/base aliases: `CnpjUtils::CnpjUtilsException`, `CnpjUtils::CnpjUtilsTypeError`, `CpfUtils::CpfUtilsException`, `CpfUtils::CpfUtilsTypeError`, `BrUtils::BrUtilsException`, `BrUtils::BrUtilsTypeError`, and `BrUtils::BrUtilsArgumentError`. Top-level `BrUtilsTypeMismatchError` extends `BrUtilsTypeError` directly.

### Standard leaf shapes

- **Input type errors** (`<Package>InputTypeError`): constructor `(actual_input, expected_type)`; message describes the expected type and `describe_type(actual_input)`.
- **Options type errors** (`<Package>OptionsTypeError`): constructor `(option_name, actual_input, expected_type)`; exposes `option_name`.
- **Argument combination errors** (`<Package>InvalidArgumentCombinationException`): message-only; extend `BrUtilsArgumentError`.
- **Length exceptions** (`*InputLengthException`): carry `actual_input`, `evaluated_input`, and `expected_length` (or `min_expected_length`/`max_expected_length` for DV packages).
- **Hidden-range exceptions** (`*OptionsHiddenRangeInvalidException`): carry `option_name`, `actual_input`, `min_expected_value`, `max_expected_value`.
- **Forbidden-character exceptions** (`*OptionsForbiddenKeyCharacterException`): carry `option_name`, `actual_input`, `forbidden_characters`.
- **Input invalid exceptions** (`*CheckDigitsInputInvalidException`): carry `actual_input`, `reason`.
- **Generator prefix exceptions** (`*OptionPrefixInvalidException`): carry `actual_input`, `reason`.
- **Generator/validator type-invalid exceptions** (`*OptionTypeInvalidException`): carry `actual_input`, `expected_values`.

Define only leaves the package raises or constructs. Leave packages without a failure mode may omit that leaf (for example, `cpf-val` has no validator options or domain leaf, and `cpf-gen` has no `type` option leaf).

## 5. Naming conventions

- Type-error leaves end with `TypeError` and describe the offending input or option source: `CnpjFormatterInputTypeError`, `CnpjFormatterOptionsTypeError`.
- Domain leaves end with `Exception` and describe the violated rule: `CnpjCheckDigitsInputLengthException`, `CnpjFormatterOptionsHiddenRangeInvalidException`, `CnpjValidatorOptionTypeInvalidException`.
- Argument-combination misuse leaves end with `InvalidArgumentCombinationException`.
- Aggregator/top-level leaves use scope-prefixed names (`CnpjUtilsTypeMismatchError`, `CpfUtilsTypeMismatchError`, `BrUtilsTypeMismatchError`).
- Do not use generic or package-coarse names for leaf classes; unqualified `Error` is reserved for the shared marker module only. Use the descriptive shape-prefixed leaf names listed above.

## 6. Raised vs constructed (callback-delivered) errors

Most failures are **raised**. Formatting length failures are instead **constructed** as `*InputLengthException` and passed to the `on_fail` callback without raising from the public entry point.

Rules:

- Constructed errors use the same hierarchy, naming, attributes, and marker rules as raised ones.
- Type the callback's error argument as the package domain base (for example, `CnpjFmt::CnpjFormatterException`), even when the concrete instance is `CnpjFmt::CnpjFormatterInputLengthException`.
- Document constructed errors with the same five-part entry shape, but state clearly that they are **not raised** from the entry point and show the callback signature / handling path instead of (or in addition to) a `rescue` example.
- Include constructed leaves in the summary table; note in the trigger column that they are passed to the callback.

## 7. Required documentation structure per error class

For every error class the library raises or constructs for a public callback, produce a documentation entry containing, in this order:

1. **Class name and full inheritance chain** (e.g., `CnpjGen::CnpjGeneratorOptionPrefixInvalidException < CnpjGen::CnpjGeneratorException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError`), including `BrUtilsCommons::Error`.
2. **Category**: `"API misuse"` or `"Domain error"`.
3. **When it is raised / constructed**: one sentence, concrete trigger condition (say which applies).
4. **Example**: a minimal code snippet showing the call that raises it, or the callback that receives it.
5. **How to rescue / handle it**: for raised errors, show at least two valid `rescue` clauses (leaf + broader ancestor). For constructed errors, show typical callback handling and optional `rescue` if the consumer re-raises.

Keep each error's trigger description to a **single, unambiguous sentence**, with no compound conditions.

### Template (fill per class)

- Heading: `### \`MyPkg::MyLeafException\``
- **Inheritance:** `MyPkg::MyLeafException < MyPkg::MyPackageException < BrUtilsCommons::DomainUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error. The call shape was valid, but a value violated a domain rule.
- **When it is raised:** Raised when a numeric option falls outside the accepted range.
- **Example:** a minimal Ruby snippet that triggers the raise.
- **How to rescue it:** at least two `rescue` clauses: the leaf and a broader ancestor (`MyPkg::MyPackageException`, `BrUtilsCommons::BrUtilsException`, or `BrUtilsCommons::Error`).

## 8. Required summary table

Include one consolidated table listing every error class in the library that is raised or constructed for a public callback, with columns: `Class`, `Inherits from`, `Category`, `Trigger condition`. Order rows by category (**misuse errors first**, **domain errors second**), then alphabetically within each category. Do not list unused leaves that the package does not define.

Example:

| Class | Inherits from | Category | Trigger condition |
|---|---|---|---|
| `MyPkg::MyOptionsTypeError` | `MyPkg::MyTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | API misuse | Option has the wrong data type |
| `MyPkg::MyInvalidArgumentCombinationException` | `BrUtilsCommons::BrUtilsArgumentError < ArgumentError` (+ `include BrUtilsCommons::Error`) | API misuse | Options and keyword overrides are passed together |
| `MyPkg::MyOptionsHiddenRangeInvalidException` | `MyPkg::MyPackageException < RangeError` (+ `include BrUtilsCommons::Error`) | Domain error | Hidden index is outside the accepted range |

## 9. Required "rescue granularity" section

Include a dedicated documentation section showing the levels of granularity available to library consumers, using **real classes from the library** (not placeholders):

```ruby
# 1) Native class — catches misuse errors of that kind,
#    including non-library ones already handled elsewhere in the consumer's code.
rescue TypeError
  # MyPkg::MyOptionsTypeError and any other TypeError (library or not)

# 2) Package domain ancestor — catches all business-rule violations from this package.
rescue MyPkg::MyPackageException
  # every domain leaf from this package

# 3) BrUtilsCommons::Error — catches everything any BR Utils package raises,
#    regardless of native ancestry or package namespace.
rescue BrUtilsCommons::Error
  # every custom error that includes BrUtilsCommons::Error

# 4) Specific leaf class — catches only that exact failure mode.
rescue MyPkg::MyOptionsHiddenRangeInvalidException
  # only MyPkg::MyOptionsHiddenRangeInvalidException
```

Also document `BrUtilsCommons::BrUtilsException` for catching every domain error across all BR Utils packages. Never recommend or document `rescue Exception` as a pattern for consumers.

## 10. Documentation entries for shared ancestors

Every package README documents the shared marker and its inherited ancestors (package bases and roots), including:

- `BrUtilsCommons::Error` (marker module; never raised directly).
- The package domain/type base classes (abstract by convention).
- `BrUtilsCommons::BrUtilsArgumentError` when the package defines an `*InvalidArgumentCombinationException` leaf.

## Reference implementations

| Concern | Canonical file |
|---------|---------------|
| Canonical hierarchy | `packages/commons/src/br-utils-commons/errors.rb` |
| Shared package marker | `packages/commons/README.md` (`## Errors`) |
| Fmt hierarchy and `on_fail` length | `packages/cnpj-fmt/README.md` |
| Gen hierarchy | `packages/cnpj-gen/README.md` |
| Aggregator errors | `packages/cnpj-utilities/README.md` |
