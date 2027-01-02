cnpj-dv for Ruby

[Gem Version](https://rubygems.org/gems/cnpj-dv)
[Downloads Count](https://rubygems.org/gems/cnpj-dv)
[Ruby Version](https://www.ruby-lang.org/)
[Test Status](https://github.com/LacusSolutions/br-utils-ruby/actions)
[Last Update Date](https://github.com/LacusSolutions/br-utils-ruby)
[Project License](https://github.com/LacusSolutions/br-utils-ruby/blob/main/LICENSE)

> 🚀 **Full support for the [new alphanumeric CNPJ format](https://github.com/user-attachments/files/23937961/calculodvcnpjalfanaumerico.pdf).**

> 🌎 [Acessar documentação em português](https://github.com/LacusSolutions/br-utils-ruby/blob/main/packages/cnpj-dv/README.pt.md)

A Ruby utility to calculate check digits on CNPJ (Brazilian Business Tax ID).

## Ruby Support


| Ruby 3.1  | Ruby 3.2  | Ruby 3.3  | Ruby 3.4  | Ruby 4.0  |
| --------- | --------- | --------- | --------- | --------- |
| Passing ✔ | Passing ✔ | Passing ✔ | Passing ✔ | Passing ✔ |




## Features

- ✅ **Alphanumeric CNPJ**: Full support for the new alphanumeric CNPJ format (introduced in 2026)
- ✅ **Flexible input**: Accepts `String` or `Array` of strings
- ✅ **Format agnostic**: Strips non-alphanumeric characters from string input and uppercases letters
- ✅ **Auto-expansion**: Multi-character strings in arrays are joined and parsed like a single string
- ✅ **Input validation**: Rejects ineligible CNPJs (all-zero base ID `00000000`, all-zero branch `0000`, or 12 numeric-only repeated digits)
- ✅ **Lazy evaluation**: Check digits are calculated only when accessed (via methods)
- ✅ **Caching**: Calculated values are cached for subsequent access
- ✅ **Minimal dependencies**: Only `[br-utils-commons](https://rubygems.org/gems/br-utils-commons)`
- ✅ **Error handling**: API misuse vs domain errors with a `BrUtilsCommons::Error` marker for library-wide rescue



## Installation

Install the gem directly:

```bash
gem install cnpj-dv
```

Or add it to your `Gemfile` and run `bundle install`:

```ruby
gem 'cnpj-dv'
```



## Require

```ruby
require 'cnpj-dv'
```



## Quick Start

```ruby
require 'cnpj-dv'

check_digits = CnpjDV::CnpjCheckDigits.new('914157320007')

check_digits.first    # => '9'
check_digits.second   # => '3'
check_digits.both     # => '93'
check_digits.cnpj     # => '91415732000793'
```

With alphanumeric CNPJ (new format):

```ruby
require 'cnpj-dv'

check_digits = CnpjDV::CnpjCheckDigits.new('MGKGMJ9X0001')

check_digits.first    # => '6'
check_digits.second   # => '8'
check_digits.both     # => '68'
check_digits.cnpj     # => 'MGKGMJ9X000168'
```



## Usage

The main resource of this package is the class `CnpjDV::CnpjCheckDigits`. Through an instance, you access CNPJ check-digit information:

- `initialize`: `CnpjDV::CnpjCheckDigits.new(cnpj_input)` — `cnpj_input` must be a `String` or an `Array` of strings. After sanitization, the value must have 12–14 alphanumeric characters (formatting stripped from strings; letters uppercased). Only the **first 12** characters are used as the base; if you pass 13 or 14 characters (e.g. a full CNPJ including prior check digits), characters 13–14 are **ignored** and the digits are recalculated. There are **no options**, keyword arguments, or configuration objects — the constructor takes only the CNPJ input.
- `first`: First check digit (13th character of the full CNPJ). Lazy, cached.
- `second`: Second check digit (14th character of the full CNPJ). Lazy, cached.
- `both`: Both check digits concatenated as a string.
- `cnpj`: The complete CNPJ as a string of 14 characters (12 base characters + 2 check digits).



### Input formats

The `CnpjCheckDigits` class accepts multiple input formats:

**String input:** raw digits and/or letters, or formatted CNPJ (e.g. `91.415.732/0007-93`, `MG.KGM.J9X/0001-68`). Non-alphanumeric characters are removed; lowercase letters are uppercased.

**Array of strings:** each element must be a string; values are concatenated and then parsed like a single string (e.g. `['9','1','4',…]`, `['9141','5732','0007']`, `['MG','KGM','J9X','0001']`). Non-string elements are not allowed.

```ruby
require 'cnpj-dv'

# String — plain, formatted, or with existing check digits (only first 12 chars used)
CnpjDV::CnpjCheckDigits.new('914157320007')
CnpjDV::CnpjCheckDigits.new('91.415.732/0007')
CnpjDV::CnpjCheckDigits.new('91415732000793')

# Array of strings — single- or multi-character elements
CnpjDV::CnpjCheckDigits.new(%w[9 1 4 1 5 7 3 2 0 0 0 7])
CnpjDV::CnpjCheckDigits.new(%w[9141 5732 0007])
CnpjDV::CnpjCheckDigits.new(%w[MG KGM J9X 0001])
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
| `CnpjDV::CnpjCheckDigitsInputTypeError` | `CnpjDV::CnpjCheckDigitsTypeError < TypeError` (+ `include BrUtilsCommons::Error`) | API misuse | Raised when the CNPJ input is not a `String` or an `Array` of strings. |
| `CnpjDV::CnpjCheckDigitsInputInvalidException` | `CnpjDV::CnpjCheckDigitsException < RangeError` (+ `include BrUtilsCommons::Error`) | Domain error | Raised when the base ID is `00000000`, the branch ID is `0000`, or the first 12 characters are the same numeric digit. |
| `CnpjDV::CnpjCheckDigitsInputLengthException` | `CnpjDV::CnpjCheckDigitsException < RangeError` (+ `include BrUtilsCommons::Error`) | Domain error | Raised when the sanitized CNPJ input does not contain 12 to 14 alphanumeric characters. |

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

#### `CnpjDV::CnpjCheckDigitsException`

- **Inheritance:** `CnpjDV::CnpjCheckDigitsException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — ancestor for all `cnpj-dv` domain failures.
- **When it is raised:** Not raised directly; prefer raising or constructing a leaf subclass.
- **Example:** Prefer a concrete leaf subclass over raising `CnpjDV::CnpjCheckDigitsException` directly.
- **How to rescue it:**

```ruby
rescue CnpjDV::CnpjCheckDigitsException
  # every domain failure in this package
```

#### `CnpjDV::CnpjCheckDigitsTypeError`

- **Inheritance:** `CnpjDV::CnpjCheckDigitsTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — ancestor for type-contract violations.
- **When it is raised:** Not raised directly; prefer raising a leaf subclass.
- **Example:** Prefer `CnpjDV::CnpjCheckDigitsTypeError` leaf subclasses over raising `CnpjDV::CnpjCheckDigitsTypeError` directly.
- **How to rescue it:**

```ruby
rescue CnpjDV::CnpjCheckDigitsTypeError
  # every type-contract violation in this package
```

#### `CnpjDV::CnpjCheckDigitsInputTypeError`

- **Inheritance:** `CnpjDV::CnpjCheckDigitsInputTypeError < CnpjDV::CnpjCheckDigitsTypeError < BrUtilsCommons::CnpjUtilsTypeError < BrUtilsCommons::BrUtilsTypeError < TypeError` (includes `BrUtilsCommons::Error`)
- **Category:** API misuse — the caller passed a value of the wrong type.
- **When it is raised:** Raised when the CNPJ input is not a `String` or an `Array` of strings.
- **Example:**

```ruby
CnpjDV::CnpjCheckDigits.new(12_345_678_000_100)   # raises CnpjDV::CnpjCheckDigitsInputTypeError
```

- **How to rescue it:**

```ruby
rescue CnpjDV::CnpjCheckDigitsInputTypeError
  # this exact failure mode

rescue CnpjDV::CnpjCheckDigitsTypeError
  # broader ancestor covering this family
```

#### `CnpjDV::CnpjCheckDigitsInputInvalidException`

- **Inheritance:** `CnpjDV::CnpjCheckDigitsInputInvalidException < CnpjDV::CnpjCheckDigitsException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — a value fails a non-numeric, non-length domain rule.
- **When it is raised:** Raised when the base ID is `00000000`, the branch ID is `0000`, or the first 12 characters are the same numeric digit.
- **Example:**

```ruby
CnpjDV::CnpjCheckDigits.new('000000000001')   # raises CnpjDV::CnpjCheckDigitsInputInvalidException
```

- **How to rescue it:**

```ruby
rescue CnpjDV::CnpjCheckDigitsInputInvalidException
  # this exact failure mode

rescue CnpjDV::CnpjCheckDigitsException
  # broader ancestor covering this family
```

#### `CnpjDV::CnpjCheckDigitsInputLengthException`

- **Inheritance:** `CnpjDV::CnpjCheckDigitsInputLengthException < CnpjDV::CnpjCheckDigitsException < BrUtilsCommons::CnpjUtilsException < BrUtilsCommons::BrUtilsException < RangeError` (includes `BrUtilsCommons::Error`)
- **Category:** Domain error — a collection or string length violates a business rule.
- **When it is raised:** Raised when the sanitized CNPJ input does not contain 12 to 14 alphanumeric characters.
- **Example:**

```ruby
CnpjDV::CnpjCheckDigits.new('12345678901')   # raises CnpjDV::CnpjCheckDigitsInputLengthException
```

- **How to rescue it:**

```ruby
rescue CnpjDV::CnpjCheckDigitsInputLengthException
  # this exact failure mode

rescue CnpjDV::CnpjCheckDigitsException
  # broader ancestor covering this family
```

#### Rescue granularity

Each level is shown as its own standalone example (do not merge them into one `rescue` ladder — a broad native handler would make narrower clauses unreachable).

```ruby
require 'cnpj-dv'

# 1) Native class — catches misuse errors of that type kind, including non-library ones.
begin
  CnpjDV::CnpjCheckDigits.new(12_345_678_000_100)
rescue TypeError
  # `CnpjDV::CnpjCheckDigitsInputTypeError` and any other TypeError (library or not)
end
```

```ruby
require 'cnpj-dv'

# 1) Native class — catches domain errors of that kind, including non-library ones.
begin
  CnpjDV::CnpjCheckDigits.new('000000000001')
rescue RangeError
  # `CnpjDV::CnpjCheckDigitsInputInvalidException`, `CnpjDV::CnpjCheckDigitsInputLengthException` and any other RangeError (library or not)
end
```

```ruby
require 'cnpj-dv'

# 2) Package domain ancestor — catches all business-rule violations from this package.
begin
  CnpjDV::CnpjCheckDigits.new('000000000001')
rescue CnpjDV::CnpjCheckDigitsException
  # `CnpjDV::CnpjCheckDigitsInputInvalidException`, `CnpjDV::CnpjCheckDigitsInputLengthException`, and other domain leaves from this package
end
```

```ruby
require 'cnpj-dv'

# 3) BrUtilsCommons::Error — catches everything any BR Utils package raises, regardless of native ancestry.
begin
  CnpjDV::CnpjCheckDigits.new(12_345_678_000_100)
rescue BrUtilsCommons::Error
  # every custom error that includes BrUtilsCommons::Error
end
```

```ruby
require 'cnpj-dv'

# 4) Specific leaf class — catches only that exact failure mode.
begin
  CnpjDV::CnpjCheckDigits.new(12_345_678_000_100)
rescue CnpjDV::CnpjCheckDigitsInputTypeError
  # only CnpjDV::CnpjCheckDigitsInputTypeError
end
```

#### Notable attributes

Structured attributes on raised or constructed errors:

- `CnpjDV::CnpjCheckDigitsInputInvalidException`: `actual_input`, `reason`
- `CnpjDV::CnpjCheckDigitsInputLengthException`: `actual_input`, `evaluated_input`, `min_expected_length`, `max_expected_length`
- `CnpjDV::CnpjCheckDigitsInputTypeError`: `actual_input`, `actual_type`, `expected_type`

### Other available resources

After `require 'cnpj-dv'`:

- `CnpjDV::CNPJ_MIN_LENGTH`: `12`
- `CnpjDV::CNPJ_MAX_LENGTH`: `14`
- **Errors**: see above (`BrUtilsCommons::Error`, `CnpjDV::CnpjCheckDigitsException`, and raised leaves)



## Calculation algorithm

The package computes check digits with the official Brazilian modulo-11 rules extended to alphanumeric characters:

1. **Character value:** each character contributes `ord(character) − 48` (so `0`–`9` stay 0–9; letters use their ASCII offset from `0`).
2. **Weights:** from **right to left**, multiply by weights that cycle **2, 3, 4, 5, 6, 7, 8, 9**, then repeat from 2.
3. **First check digit (13th position):** apply steps 1–2 to the first **12** base characters; let `r = sum % 11`. The digit is `0` if `r < 2`, otherwise `11 − r`.
4. **Second check digit (14th position):** apply steps 1–2 to the first 12 characters **plus** the first check digit; same formula for `r`.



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
