cpf-dv for Ruby

[Gem Version](https://rubygems.org/gems/cpf-dv)
[Downloads Count](https://rubygems.org/gems/cpf-dv)
[Ruby Version](https://www.ruby-lang.org/)
[Test Status](https://github.com/LacusSolutions/br-utils-ruby/actions)
[Last Update Date](https://github.com/LacusSolutions/br-utils-ruby)
[Project License](https://github.com/LacusSolutions/br-utils-ruby/blob/main/LICENSE)

> 🌎 [Acessar documentação em português](https://github.com/LacusSolutions/br-utils-ruby/blob/main/packages/cpf-dv/README.pt.md)

A Ruby utility to calculate check digits on CPF (Brazilian Individual's Taxpayer ID).

## Ruby Support


| Ruby 3.1  | Ruby 3.2  | Ruby 3.3  | Ruby 3.4  | Ruby 4.0  |
| --------- | --------- | --------- | --------- | --------- |
| Passing ✔ | Passing ✔ | Passing ✔ | Passing ✔ | Passing ✔ |




## Features

- ✅ **Flexible input**: Accepts `String` or `Array` of strings
- ✅ **Format agnostic**: Strips non-numeric characters from string input
- ✅ **Auto-expansion**: Multi-character strings in arrays are joined and parsed like a single string
- ✅ **Input validation**: Rejects ineligible CPFs (9 identical digits in the base — repeated-digit pattern)
- ✅ **Lazy evaluation**: Check digits are calculated only when accessed (via methods)
- ✅ **Caching**: Calculated values are cached for subsequent access
- ✅ **Minimal dependencies**: Only [`br-utils-commons`](https://rubygems.org/gems/br-utils-commons)
- ✅ **Error handling**: API misuse vs domain errors with a `BrUtilsCommons::Error` marker for library-wide rescue



## Installation

Install the gem directly:

```bash
gem install cpf-dv
```

Or add it to your `Gemfile` and run `bundle install`:

```ruby
gem 'cpf-dv'
```



## Require

```ruby
require 'cpf-dv'
```



## Quick Start

```ruby
require 'cpf-dv'

check_digits = CpfDV::CpfCheckDigits.new('054496519')

check_digits.first    # => '1'
check_digits.second   # => '0'
check_digits.both     # => '10'
check_digits.cpf      # => '05449651910'
```



## Usage

The main resource of this package is the class `CpfDV::CpfCheckDigits`. Through an instance, you access CPF check-digit information:

- `initialize`: `CpfDV::CpfCheckDigits.new(cpf_input)` — `cpf_input` must be a `String` or an `Array` of strings. After sanitization, the value must have 9–11 digits (formatting stripped from strings). Only the **first 9** digits are used as the base; if you pass 10 or 11 digits (e.g. a full CPF including prior check digits), digits 10–11 are **ignored** and the check digits are recalculated. There are **no options**, keyword arguments, or configuration objects — the constructor takes only the CPF input.
- `first`: First check digit (10th digit of the full CPF). Lazy, cached.
- `second`: Second check digit (11th digit of the full CPF). Lazy, cached.
- `both`: Both check digits concatenated as a string.
- `cpf`: The complete CPF as a string of 11 digits (9 base digits + 2 check digits).



### Input formats

The `CpfCheckDigits` class accepts multiple input formats:

**String input:** plain digits or formatted CPF (e.g. `054.496.519-10`, `123.456.789`). Non-numeric characters are removed. Leading zeros are preserved.

**Array of strings:** each element must be a string; values are concatenated and then parsed like a single string (e.g. `['0','5','4',…]`, `['054','496','519']`, `['054496519']`). Non-string elements are not allowed.

```ruby
require 'cpf-dv'

# String — plain, formatted, or with existing check digits (only first 9 digits used)
CpfDV::CpfCheckDigits.new('054496519')
CpfDV::CpfCheckDigits.new('054.496.519-10')
CpfDV::CpfCheckDigits.new('05449651910')

# Array of strings — single- or multi-character elements
CpfDV::CpfCheckDigits.new(%w[0 5 4 4 9 6 5 1 9])
CpfDV::CpfCheckDigits.new(%w[054 496 519])
CpfDV::CpfCheckDigits.new(%w[054496519])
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
| `CpfDV::CpfCheckDigitsInputTypeError` | `CpfDV::CpfCheckDigitsTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | API misuse | Raised when the CPF input is not a `String` or an `Array` of strings. |
| `CpfDV::CpfCheckDigitsInputInvalidException` | `CpfDV::CpfCheckDigitsException < RangeError` (+ `include BrUtilsCommons::Error`) | Domain error | Raised when the first 9 digits are all the same digit. |
| `CpfDV::CpfCheckDigitsInputLengthException` | `CpfDV::CpfCheckDigitsException < RangeError` (+ `include BrUtilsCommons::Error`) | Domain error | Raised when the sanitized CPF input does not contain 9 to 11 digits. |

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

#### `CpfDV::CpfCheckDigitsException`

- **Inheritance:** `CpfDV::CpfCheckDigitsException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — ancestor for all `cpf-dv` domain failures.
- **When it is raised:** Not raised directly; prefer raising or constructing a leaf subclass.
- **Example:** Prefer a concrete leaf subclass over raising `CpfDV::CpfCheckDigitsException` directly.
- **How to rescue it:**

```ruby
rescue CpfDV::CpfCheckDigitsException
  # every domain failure in this package
```

#### `CpfDV::CpfCheckDigitsTypeError`

- **Inheritance:** `CpfDV::CpfCheckDigitsTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — ancestor for type-contract violations.
- **When it is raised:** Not raised directly; prefer raising a leaf subclass.
- **Example:** Prefer `CpfDV::CpfCheckDigitsTypeError` leaf subclasses over raising `CpfDV::CpfCheckDigitsTypeError` directly.
- **How to rescue it:**

```ruby
rescue CpfDV::CpfCheckDigitsTypeError
  # every type-contract violation in this package
```

#### `CpfDV::CpfCheckDigitsInputTypeError`

- **Inheritance:** `CpfDV::CpfCheckDigitsInputTypeError < CpfDV::CpfCheckDigitsTypeError < BrUtilsCommons::CpfUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — the caller passed a value of the wrong type.
- **When it is raised:** Raised when the CPF input is not a `String` or an `Array` of strings.
- **Example:**

```ruby
CpfDV::CpfCheckDigits.new(123_456_789)   # raises CpfDV::CpfCheckDigitsInputTypeError
```

- **How to rescue it:**

```ruby
rescue CpfDV::CpfCheckDigitsInputTypeError
  # this exact failure mode

rescue CpfDV::CpfCheckDigitsTypeError
  # broader ancestor covering this family
```

#### `CpfDV::CpfCheckDigitsInputInvalidException`

- **Inheritance:** `CpfDV::CpfCheckDigitsInputInvalidException < CpfDV::CpfCheckDigitsException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — a value fails a non-numeric, non-length domain rule.
- **When it is raised:** Raised when the first 9 digits are all the same digit.
- **Example:**

```ruby
CpfDV::CpfCheckDigits.new('111111111')   # raises CpfDV::CpfCheckDigitsInputInvalidException
```

- **How to rescue it:**

```ruby
rescue CpfDV::CpfCheckDigitsInputInvalidException
  # this exact failure mode

rescue CpfDV::CpfCheckDigitsException
  # broader ancestor covering this family
```

#### `CpfDV::CpfCheckDigitsInputLengthException`

- **Inheritance:** `CpfDV::CpfCheckDigitsInputLengthException < CpfDV::CpfCheckDigitsException < BrUtilsCommons::CpfUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — a collection or string length violates a business rule.
- **When it is raised:** Raised when the sanitized CPF input does not contain 9 to 11 digits.
- **Example:**

```ruby
CpfDV::CpfCheckDigits.new('1234567890')   # raises CpfDV::CpfCheckDigitsInputLengthException
```

- **How to rescue it:**

```ruby
rescue CpfDV::CpfCheckDigitsInputLengthException
  # this exact failure mode

rescue CpfDV::CpfCheckDigitsException
  # broader ancestor covering this family
```

#### Rescue granularity

Each level is shown as its own standalone example (do not merge them into one `rescue` ladder — a broad native handler would make narrower clauses unreachable).

```ruby
require 'cpf-dv'

# 1) Native class — catches misuse errors of that type kind, including non-library ones.
begin
  CpfDV::CpfCheckDigits.new(123_456_789)
rescue TypeError
  # `CpfDV::CpfCheckDigitsInputTypeError` and any other TypeError (library or not)
end
```

```ruby
require 'cpf-dv'

# 1) Native class — catches domain errors of that kind, including non-library ones.
begin
  CpfDV::CpfCheckDigits.new('111111111')
rescue RangeError
  # `CpfDV::CpfCheckDigitsInputInvalidException`, `CpfDV::CpfCheckDigitsInputLengthException` and any other RangeError (library or not)
end
```

```ruby
require 'cpf-dv'

# 2) Package domain ancestor — catches all business-rule violations from this package.
begin
  CpfDV::CpfCheckDigits.new('111111111')
rescue CpfDV::CpfCheckDigitsException
  # `CpfDV::CpfCheckDigitsInputInvalidException`, `CpfDV::CpfCheckDigitsInputLengthException`, and other domain leaves from this package
end
```

```ruby
require 'cpf-dv'

# 3) BrUtilsCommons::Error — catches everything any BR Utils package raises, regardless of native ancestry.
begin
  CpfDV::CpfCheckDigits.new(123_456_789)
rescue BrUtilsCommons::Error
  # every custom error that includes BrUtilsCommons::Error
end
```

```ruby
require 'cpf-dv'

# 4) Specific leaf class — catches only that exact failure mode.
begin
  CpfDV::CpfCheckDigits.new(123_456_789)
rescue CpfDV::CpfCheckDigitsInputTypeError
  # only CpfDV::CpfCheckDigitsInputTypeError
end
```

#### Notable attributes

Structured attributes on raised or constructed errors:

- `CpfDV::CpfCheckDigitsInputInvalidException`: `actual_input`, `reason`
- `CpfDV::CpfCheckDigitsInputLengthException`: `actual_input`, `evaluated_input`, `min_expected_length`, `max_expected_length`
- `CpfDV::CpfCheckDigitsInputTypeError`: `actual_input`, `actual_type`, `expected_type`

### Other available resources

After `require 'cpf-dv'`:

- `CpfDV::CPF_MIN_LENGTH`: `9`
- `CpfDV::CPF_MAX_LENGTH`: `11`
- **Errors**: see above (`BrUtilsCommons::Error`, `CpfDV::CpfCheckDigitsException`, and raised leaves)



## Calculation algorithm

The package calculates CPF check digits using the official Brazilian modulo-11 algorithm:

1. **First check digit (10th position):** apply to the first **9** base digits; weights **10, 9, 8, 7, 6, 5, 4, 3, 2** (left to right); let `remainder = 11 - (sum(digit × weight) % 11)`. The digit is `0` if `remainder > 9`, otherwise `remainder`.
2. **Second check digit (11th position):** apply to the first 9 base digits **plus** the first check digit; weights **11, 10, 9, 8, 7, 6, 5, 4, 3, 2** (left to right); same formula for `remainder`.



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
