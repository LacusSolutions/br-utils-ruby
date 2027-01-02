![cpf-val for Ruby](https://br-utils.vercel.app/img/cover_cpf-val.jpg)

[![Gem Version](https://img.shields.io/gem/v/cpf-val)](https://rubygems.org/gems/cpf-val)
[![Gem Downloads](https://img.shields.io/gem/dt/cpf-val)](https://rubygems.org/gems/cpf-val)
[![Ruby Version](https://img.shields.io/gem/rv/cpf-val)](https://www.ruby-lang.org/)
[![Test Status](https://img.shields.io/github/actions/workflow/status/LacusSolutions/br-utils-ruby/ci.yml?label=ci/cd)](https://github.com/LacusSolutions/br-utils-ruby/actions)
[![Last Update Date](https://img.shields.io/github/last-commit/LacusSolutions/br-utils-ruby)](https://github.com/LacusSolutions/br-utils-ruby)
[![Project License](https://img.shields.io/github/license/LacusSolutions/br-utils-ruby)](https://github.com/LacusSolutions/br-utils-ruby/blob/main/LICENSE)

> 🌎 [Acessar documentação em português](./README.pt.md)

A Ruby utility to validate CPF (Brazilian Individual's Taxpayer ID) values.

## Ruby Support

| ![Ruby 3.1](https://img.shields.io/badge/Ruby-3.1-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.2](https://img.shields.io/badge/Ruby-3.2-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.3](https://img.shields.io/badge/Ruby-3.3-CC342D?logo=ruby&logoColor=white) | ![Ruby 3.4](https://img.shields.io/badge/Ruby-3.4-CC342D?logo=ruby&logoColor=white) | ![Ruby 4.0](https://img.shields.io/badge/Ruby-4.0-CC342D?logo=ruby&logoColor=white) |
| --- | --- | --- | --- | --- |
| Passing ✔ | Passing ✔ | Passing ✔ | Passing ✔ | Passing ✔ |

## Features

- ✅ **Fixed 11-digit CPF**: Validates the standard 11-digit Brazilian CPF via the official modulo-11 algorithm
- ✅ **Flexible input**: Accepts `String` or `Array` of strings; array elements are concatenated in order
- ✅ **Format agnostic**: Strips every non-digit character before validation
- ✅ **Repeated-digit rejection**: All-identical-digit bases (e.g. `111.111.111-11`, `00000000000`) are rejected
- ✅ **Error handling**: Typed API-misuse errors with a `BrUtilsCommons::Error` marker for library-wide rescue
- ✅ **Minimal dependencies**: [`cpf-dv`](https://rubygems.org/gems/cpf-dv) for check-digit calculation and [`br-utils-commons`](https://rubygems.org/gems/br-utils-commons) for type descriptions in error messages
- ✅ **Dual API style**: Object-oriented (`CpfVal::CpfValidator`) and functional (`CpfVal.cpf_val`)

## Installation

Install the gem directly:

```bash
gem install cpf-val
```

Or add it to your `Gemfile` and run `bundle install`:

```ruby
gem 'cpf-val'
```

## Require

```ruby
require 'cpf-val'
```

## Quick Start

```ruby
require 'cpf-val'

validator = CpfVal::CpfValidator.new

validator.is_valid('12345678909')      # => true
validator.is_valid('123.456.789-09')   # => true
validator.is_valid('12345678910')      # => false (invalid check digits)
validator.is_valid('00000000000')      # => false (repeated digits)
```

Functional helper:

```ruby
require 'cpf-val'

CpfVal.cpf_val('12345678909')      # => true
CpfVal.cpf_val('123.456.789-09')   # => true
CpfVal.cpf_val('12345678910')      # => false
```

## Usage

The main entry points are the class `CpfVal::CpfValidator` and the helper `CpfVal.cpf_val`.

### `CpfVal::CpfValidator`

- **`initialize`**: Takes no arguments. CPF validation has no configuration options.
- **`is_valid(cpf_input)`**: Validates a CPF value.

  Input is normalized to a string (arrays of strings are concatenated). Every non-digit character is then stripped. If the sanitized length is not exactly **11**, its base is an all-identical-digit sequence, or the check digits do not match (`CpfDV::CpfCheckDigits` from **`cpf-dv`**), the method returns `false` — no exception is raised for validation failure.

  If the input is not a `String` or an `Array` of strings, **`CpfVal::CpfValidatorInputTypeError`** is raised.

```ruby
require 'cpf-val'

validator = CpfVal::CpfValidator.new

validator.is_valid('123.456.789-09')              # => true
validator.is_valid('12345678909')                 # => true
validator.is_valid(['123', '456', '789', '09'])   # => true
validator.is_valid('12345678910')                 # => false (invalid check digits)
validator.is_valid('11111111111')                 # => false (repeated digits)
```

### Functional helper

`CpfVal.cpf_val` builds a new `CpfVal::CpfValidator` and calls `is_valid(cpf_input)` once. It takes only the input value:

```ruby
require 'cpf-val'

CpfVal.cpf_val('11144477735')      # => true
CpfVal.cpf_val('111.444.777-35')   # => true
CpfVal.cpf_val('11144477736')      # => false
```

### Input formats

**String:** Plain digits or a formatted CPF (e.g. `123.456.789-09`, `499.784.420-90`, `011_258_960_00`). Non-digit characters are stripped before validation; the result must be exactly 11 digits.

**Array of strings:** Each element must be a `String`; values are concatenated (e.g. per digit, grouped segments, or mixed with punctuation). Non-string elements raise **`CpfVal::CpfValidatorInputTypeError`**.

```ruby
require 'cpf-val'

CpfVal.cpf_val(['1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '9'])   # => true
CpfVal.cpf_val(['123.456', '789-09'])   # => true
```

### Error handling

Errors fall into two categories:

| Category | Meaning |
|---|---|
| **API misuse** | The caller invoked the library incorrectly (wrong type, or an invalid argument combination). |
| **Domain error** | The call was structurally correct, but a value violates a business rule (length, range, validation). |

Every custom error includes the shared `BrUtilsCommons::Error` marker module. Type errors descend from `BrUtilsCommons::BrUtilsTypeError` (`TypeError`) through this package’s `*TypeError` base; domain errors descend from `BrUtilsCommons::BrUtilsException` (`RangeError`) through this package’s `*Exception` base; argument-combination errors descend directly from `BrUtilsCommons::BrUtilsArgumentError` (`ArgumentError`).

#### Summary

| Class | Inherits from | Category | Trigger condition |
|---|---|---|---|
| `CpfVal::CpfValidatorInputTypeError` | `CpfVal::CpfValidatorTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | API misuse | Raised when the CPF input is not a `String` or an `Array` of strings. |

#### `BrUtilsCommons::Error` (marker module)

- **Inheritance:** module marker mixed into every library error via `include` (not a class).
- **Category:** N/A (rescue target only) — not a failure mode by itself.
- **When it is raised:** Never raised directly; included by every custom error the library raises or constructs for `on_fail`.
- **Example:** N/A
- **How to rescue it:**

```ruby
rescue BrUtilsCommons::Error
  # every custom error from any BR Utils package
```

#### `CpfVal::CpfValidatorException`

- **Inheritance:** `CpfVal::CpfValidatorException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — ancestor for all `cpf-val` domain failures.
- **When it is raised:** Not raised directly; prefer raising or constructing a leaf subclass.
- **Example:** Prefer a concrete leaf subclass over raising `CpfVal::CpfValidatorException` directly.
- **How to rescue it:**

```ruby
rescue CpfVal::CpfValidatorException
  # every domain failure in this package
```

#### `CpfVal::CpfValidatorTypeError`

- **Inheritance:** `CpfVal::CpfValidatorTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — ancestor for type-contract violations.
- **When it is raised:** Not raised directly; prefer raising a leaf subclass.
- **Example:** Prefer `CpfVal::CpfValidatorTypeError` leaf subclasses over raising `CpfVal::CpfValidatorTypeError` directly.
- **How to rescue it:**

```ruby
rescue CpfVal::CpfValidatorTypeError
  # every type-contract violation in this package
```

#### `CpfVal::CpfValidatorInputTypeError`

- **Inheritance:** `CpfVal::CpfValidatorInputTypeError < CpfVal::CpfValidatorTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — the caller passed a value of the wrong type.
- **When it is raised:** Raised when the CPF input is not a `String` or an `Array` of strings.
- **Example:**

```ruby
CpfVal.cpf_val(123)   # raises CpfVal::CpfValidatorInputTypeError
```

- **How to rescue it:**

```ruby
rescue CpfVal::CpfValidatorInputTypeError
  # this exact failure mode

rescue CpfVal::CpfValidatorTypeError
  # broader ancestor covering this family
```

#### Rescue granularity

Each level is shown as its own standalone example (do not merge them into one `rescue` ladder — a broad native handler would make narrower clauses unreachable).

```ruby
require 'cpf-val'

# 1) Native class — catches misuse errors of that type kind, including non-library ones.
begin
  CpfVal.cpf_val(123)
rescue TypeError
  # `CpfVal::CpfValidatorInputTypeError` and any other TypeError (library or not)
end
```

```ruby
require 'cpf-val'

# 2) Package domain ancestor — this package defines no domain leaves.
# Domain failures from other BR Utils packages are caught through
# BrUtilsCommons::BrUtilsException.
begin
  CpfVal.cpf_val(123)
rescue BrUtilsCommons::BrUtilsException
  # domain failures from other BR Utils packages (not raised by this package)
end
```

```ruby
require 'cpf-val'

# 3) BrUtilsCommons::Error — catches everything any BR Utils package raises, regardless of native ancestry.
begin
  CpfVal.cpf_val(123)
rescue BrUtilsCommons::Error
  # every custom error that includes BrUtilsCommons::Error
end
```

```ruby
require 'cpf-val'

# 4) Specific leaf class — catches only that exact failure mode.
begin
  CpfVal.cpf_val(123)
rescue CpfVal::CpfValidatorInputTypeError
  # only CpfVal::CpfValidatorInputTypeError
end
```

#### Notable attributes

Structured attributes on raised or constructed errors:

- `CpfVal::CpfValidatorInputTypeError`: `actual_input`, `actual_type`, `expected_type`

## API

### Exports

After `require 'cpf-val'`:

- **`CpfVal.cpf_val`**: `(cpf_input) -> Boolean` — convenience helper.
- **`CpfVal::CpfValidator`**: Class to validate CPF (no options); accepts `String` or `Array<String>` in `is_valid`.
- **`CpfVal::CPF_LENGTH`**: `11` (constant).
- **`CpfVal::VERSION`**: gem version string.
- **Type predicate**: `CpfVal::CpfInput` — `CpfVal::CpfInput.accept?(value)` / `CpfVal::CpfInput === value` is true only for `String` or `Array<String>`.
- **Errors**: `BrUtilsCommons::Error`, `CpfVal::CpfValidatorInputTypeError`.

## Contribution & Support

We welcome contributions! Please see our [Contributing Guidelines](https://github.com/LacusSolutions/br-utils-ruby/blob/main/CONTRIBUTING.md) for details. If you find this project helpful, please consider:

- ⭐ Starring the repository
- 🤝 Contributing to the codebase
- 💡 [Suggesting new features](https://github.com/LacusSolutions/br-utils-ruby/issues)
- 🐛 [Reporting bugs](https://github.com/LacusSolutions/br-utils-ruby/issues)

## License

This project is licensed under the MIT License — see the [LICENSE](https://github.com/LacusSolutions/br-utils-ruby/blob/main/LICENSE) file for details.

## Changelog

See [CHANGELOG](./CHANGELOG.md) for a list of changes and version history.

---

Made with ❤️ by [Lacus Solutions](https://github.com/LacusSolutions)
