# frozen_string_literal: true

require 'json'

module BrUtilsCommons
  # Marker module mixed into every custom error raised by BR Utils packages.
  #
  # Use +rescue BrUtilsCommons::Error+ to catch every library error regardless
  # of native ancestry.
  module Error; end

  # Formats the original input for inclusion in an exception message.
  module FormatActualInput
    module_function

    # @param actual_input [Object] the original input value
    # @return [String] a quoted string, or compact JSON for arrays
    def call(actual_input)
      return "\"#{actual_input}\"" if actual_input.is_a?(String)

      JSON.generate(actual_input)
    end
  end
  private_constant :FormatActualInput

  # Formats the original input for inclusion in a length error message.
  module FormatLengthExceptionInput
    module_function

    # @param actual_input [Object] the original input value
    # @return [String] a quoted string, summary for arrays, or inspected value
    def call(actual_input)
      return %("#{actual_input}") if actual_input.is_a?(String)
      return "sequence[#{actual_input.length}]" if actual_input.is_a?(Array)

      actual_input.inspect
    end
  end
  private_constant :FormatLengthExceptionInput

  # Base exception for all BR Utils domain (rules-related) errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class BrUtilsException < RangeError
    include Error
  end

  # Base class for all BR Utils type-related errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class BrUtilsTypeError < TypeError
    include Error

    # @return [Object] the offending input value
    attr_reader :actual_input

    # @return [String] human-readable type of {#actual_input}
    attr_reader :actual_type

    # @return [String] description of the expected type
    attr_reader :expected_type

    # @param actual_input [Object] the offending input value
    # @param actual_type [String] human-readable type of +actual_input+
    # @param expected_type [String] description of the expected type
    # @param message [String] full error message
    def initialize(actual_input, actual_type, expected_type, message)
      super(message)
      @actual_input = actual_input
      @actual_type = actual_type
      @expected_type = expected_type
    end
  end

  # Base class for all BR Utils argument-combination errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class BrUtilsArgumentError < ArgumentError
    include Error
  end

  # Base exception for all CNPJ-related domain errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CnpjUtilsException < BrUtilsException
    include Error
  end

  # Base class for all CNPJ-related type errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CnpjUtilsTypeError < BrUtilsTypeError
    include Error
  end

  # Base exception for all CPF-related domain errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CpfUtilsException < BrUtilsException
    include Error
  end

  # Base class for all CPF-related type errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CpfUtilsTypeError < BrUtilsTypeError
    include Error
  end

  # Base exception for all +cnpj-dv+ domain errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CnpjCheckDigitsException < CnpjUtilsException
    include Error
  end

  # Base class for all +cnpj-dv+ type errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CnpjCheckDigitsTypeError < CnpjUtilsTypeError
    include Error
  end

  # Error raised when the input provided to +CnpjCheckDigits+ is not a +String+
  # or +Array<String>+.
  class CnpjCheckDigitsInputTypeError < CnpjCheckDigitsTypeError
    include Error

    # @param actual_input [Object] the offending input value (the whole array
    #   when a non-string element is found)
    # @param expected_type [String] description of the expected type (e.g.
    #   +"string or string[]"+)
    def initialize(actual_input, expected_type)
      actual_type = BrUtilsCommons.describe_type(actual_input)

      super(
        actual_input, actual_type, expected_type,
        "CNPJ input must be of type #{expected_type}. Got #{actual_type}."
      )
    end
  end

  # Exception raised when a CNPJ input does not have the required length.
  class CnpjCheckDigitsInputLengthException < CnpjCheckDigitsException
    include Error

    # @return [String, Array<String>] the original input
    attr_reader :actual_input

    # @return [String] the normalized alphanumeric string
    attr_reader :evaluated_input

    # @return [Integer] minimum expected length (12)
    attr_reader :min_expected_length

    # @return [Integer] maximum expected length (14)
    attr_reader :max_expected_length

    # @param actual_input [String, Array<String>] the original input
    # @param evaluated_input [String] the normalized alphanumeric string
    # @param min_expected_length [Integer] minimum expected length
    # @param max_expected_length [Integer] maximum expected length
    def initialize(actual_input, evaluated_input, min_expected_length, max_expected_length)
      super(build_message(actual_input, evaluated_input, min_expected_length, max_expected_length))
      @actual_input = actual_input
      @evaluated_input = evaluated_input
      @min_expected_length = min_expected_length
      @max_expected_length = max_expected_length
    end

    private

    def build_message(actual_input, evaluated_input, min_len, max_len)
      fmt_actual = FormatActualInput.call(actual_input)
      fmt_evaluated =
        if actual_input == evaluated_input
          evaluated_input.length.to_s
        else
          "#{evaluated_input.length} in \"#{evaluated_input}\""
        end

      "CNPJ input #{fmt_actual} does not contain #{min_len} to #{max_len} characters. " \
        "Got #{fmt_evaluated}."
    end
  end

  # Exception raised when a CNPJ input violates a non-length eligibility rule
  # (ineligible base/branch ID or repeated numeric digits).
  class CnpjCheckDigitsInputInvalidException < CnpjCheckDigitsException
    include Error

    # @return [String, Array<String>] the original input
    attr_reader :actual_input

    # @return [String] human-readable reason why the input is invalid
    attr_reader :reason

    # @param actual_input [String, Array<String>] the original input
    # @param reason [String] human-readable reason why the input is invalid
    def initialize(actual_input, reason)
      super("CNPJ input #{FormatActualInput.call(actual_input)} is invalid. #{reason}")
      @actual_input = actual_input
      @reason = reason
    end
  end

  # Base exception for all +cnpj-fmt+ domain errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CnpjFormatterException < CnpjUtilsException
    include Error
  end

  # Base class for all +cnpj-fmt+ type errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CnpjFormatterTypeError < CnpjUtilsTypeError
    include Error
  end

  # Error raised when the input provided to the CNPJ formatter is not a
  # +String+ or +Array<String>+.
  class CnpjFormatterInputTypeError < CnpjFormatterTypeError
    include Error

    # @param actual_input [Object] the offending input value
    # @param expected_type [String] description of the expected type
    def initialize(actual_input, expected_type)
      actual_type = BrUtilsCommons.describe_type(actual_input)

      super(
        actual_input, actual_type, expected_type,
        "CNPJ input must be of type #{expected_type}. Got #{actual_type}."
      )
    end
  end

  # Error raised when a CNPJ formatting option has an invalid type.
  class CnpjFormatterOptionsTypeError < CnpjFormatterTypeError
    include Error

    # @return [String] the offending option key
    attr_reader :option_name

    # @param option_name [String] the offending option key
    # @param actual_input [Object] the offending option value
    # @param expected_type [String] description of the expected type
    def initialize(option_name, actual_input, expected_type)
      actual_type = BrUtilsCommons.describe_type(actual_input)

      super(
        actual_input,
        actual_type,
        expected_type,
        %(CNPJ formatting option "#{option_name}" must be of type #{expected_type}. Got #{actual_type}.)
      )
      @option_name = option_name
    end
  end

  # Error raised when +options+ and keyword overrides are both provided to a
  # CNPJ formatter entry point.
  class CnpjFormatterInvalidArgumentCombinationException < BrUtilsArgumentError
    include Error
  end

  # Exception raised when +hidden_start+ or +hidden_end+ falls outside the valid
  # index range for CNPJ formatting.
  class CnpjFormatterOptionsHiddenRangeInvalidException < CnpjFormatterException
    include Error

    # @return [String] the offending option name
    attr_reader :option_name

    # @return [Integer] the offending value
    attr_reader :actual_input

    # @return [Integer] minimum valid index
    attr_reader :min_expected_value

    # @return [Integer] maximum valid index
    attr_reader :max_expected_value

    # @param option_name [String] the offending option key
    # @param actual_input [Integer] the offending value
    # @param min_expected_value [Integer] minimum valid index
    # @param max_expected_value [Integer] maximum valid index
    def initialize(option_name, actual_input, min_expected_value, max_expected_value)
      super(
        %(CNPJ formatting option "#{option_name}" must be an integer between ) \
        "#{min_expected_value} and #{max_expected_value}. Got #{actual_input}."
      )
      @option_name = option_name
      @actual_input = actual_input
      @min_expected_value = min_expected_value
      @max_expected_value = max_expected_value
    end
  end

  # Exception constructed when the sanitized CNPJ input does not have the
  # required length.
  #
  # Passed to the +on_fail+ callback as a {CnpjFormatterException}; not raised
  # from +CnpjFormatter#format+.
  class CnpjFormatterInputLengthException < CnpjFormatterException
    include Error

    # @return [String, Array<String>] the original input
    attr_reader :actual_input

    # @return [String] the sanitized alphanumeric string
    attr_reader :evaluated_input

    # @return [Integer] expected length (14)
    attr_reader :expected_length

    # @param actual_input [String, Array<String>] the original input
    # @param evaluated_input [String] the sanitized alphanumeric string
    # @param expected_length [Integer] expected length (14)
    def initialize(actual_input, evaluated_input, expected_length)
      super(build_message(actual_input, evaluated_input, expected_length))
      @actual_input = actual_input
      @evaluated_input = evaluated_input
      @expected_length = expected_length
    end

    private

    def build_message(actual_input, evaluated_input, expected_length)
      fmt_actual_input = FormatLengthExceptionInput.call(actual_input)
      fmt_evaluated_input =
        if actual_input == evaluated_input
          evaluated_input.length.to_s
        else
          %(#{evaluated_input.length} in "#{evaluated_input}")
        end

      "CNPJ input #{fmt_actual_input} does not contain #{expected_length} characters. " \
        "Got #{fmt_evaluated_input}."
    end
  end

  # Exception raised when a CNPJ formatting key option contains a disallowed
  # character.
  class CnpjFormatterOptionsForbiddenKeyCharacterException < CnpjFormatterException
    include Error

    # @return [String] the offending option name
    attr_reader :option_name

    # @return [String] the offending option value
    attr_reader :actual_input

    # @return [Array<String>] disallowed characters found in the value
    attr_reader :forbidden_characters

    # @param option_name [String] the offending option key
    # @param actual_input [String] the offending option value
    # @param forbidden_characters [Array<String>] disallowed characters
    def initialize(option_name, actual_input, forbidden_characters)
      quoted = forbidden_characters.map { |character| %("#{character}") }.join(', ')
      super(
        %(Value "#{actual_input}" for CNPJ formatting option "#{option_name}" contains ) \
        "disallowed characters (#{quoted})."
      )
      @option_name = option_name
      @actual_input = actual_input
      @forbidden_characters = forbidden_characters.dup.freeze
    end
  end

  # Base exception for all +cnpj-gen+ domain errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CnpjGeneratorException < CnpjUtilsException
    include Error
  end

  # Base class for all +cnpj-gen+ type errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CnpjGeneratorTypeError < CnpjUtilsTypeError
    include Error
  end

  # Error raised when a CNPJ generator option has an invalid type.
  class CnpjGeneratorOptionsTypeError < CnpjGeneratorTypeError
    include Error

    # @return [String] the offending option key
    attr_reader :option_name

    # @param option_name [String] the offending option key
    # @param actual_input [Object] the offending option value
    # @param expected_type [String] description of the expected type
    def initialize(option_name, actual_input, expected_type)
      actual_type = BrUtilsCommons.describe_type(actual_input)

      super(
        actual_input,
        actual_type,
        expected_type,
        %(CNPJ generator option "#{option_name}" must be of type #{expected_type}. Got #{actual_type}.)
      )
      @option_name = option_name
    end
  end

  # Error raised when +options+ and keyword overrides are both provided to a
  # CNPJ generator entry point.
  class CnpjGeneratorInvalidArgumentCombinationException < BrUtilsArgumentError
    include Error
  end

  # Exception raised when the CNPJ generator +prefix+ option is invalid.
  class CnpjGeneratorOptionPrefixInvalidException < CnpjGeneratorException
    include Error

    # @return [String] the offending option value
    attr_reader :actual_input

    # @return [String] human-readable reason why the prefix is invalid
    attr_reader :reason

    # @param actual_input [String] the offending option value
    # @param reason [String] human-readable reason why the prefix is invalid
    def initialize(actual_input, reason)
      super("CNPJ generator option \"prefix\" with value \"#{actual_input}\" is invalid. #{reason}")
      @actual_input = actual_input
      @reason = reason
    end
  end

  # Exception raised when the CNPJ generator +type+ option is not one of the
  # allowed values.
  class CnpjGeneratorOptionTypeInvalidException < CnpjGeneratorException
    include Error

    # @return [String] the offending option value
    attr_reader :actual_input

    # @return [Array<String>] allowed values for the option
    attr_reader :expected_values

    # @param actual_input [String] the offending option value
    # @param expected_values [Array<String>] allowed values for the option
    def initialize(actual_input, expected_values)
      quoted = expected_values.map { |value| %("#{value}") }.join(', ')
      super(
        "CNPJ generator option \"type\" accepts only the following values: #{quoted}. " \
        "Got \"#{actual_input}\"."
      )
      @actual_input = actual_input
      @expected_values = expected_values.dup.freeze
    end
  end

  # Base exception for all +cnpj-val+ domain errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CnpjValidatorException < CnpjUtilsException
    include Error
  end

  # Base class for all +cnpj-val+ type errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CnpjValidatorTypeError < CnpjUtilsTypeError
    include Error
  end

  # Error raised when the input provided to the CNPJ validator is not a
  # +String+ or +Array<String>+.
  class CnpjValidatorInputTypeError < CnpjValidatorTypeError
    include Error

    # @param actual_input [Object] the offending input value
    # @param expected_type [String] description of the expected type
    def initialize(actual_input, expected_type)
      actual_type = BrUtilsCommons.describe_type(actual_input)

      super(
        actual_input, actual_type, expected_type,
        "CNPJ input must be of type #{expected_type}. Got #{actual_type}."
      )
    end
  end

  # Error raised when a CNPJ validator option has an invalid type.
  class CnpjValidatorOptionsTypeError < CnpjValidatorTypeError
    include Error

    # @return [String] the offending option key
    attr_reader :option_name

    # @param option_name [String] the offending option key
    # @param actual_input [Object] the offending option value
    # @param expected_type [String] description of the expected type
    def initialize(option_name, actual_input, expected_type)
      actual_type = BrUtilsCommons.describe_type(actual_input)

      super(
        actual_input,
        actual_type,
        expected_type,
        %(CNPJ validator option "#{option_name}" must be of type #{expected_type}. Got #{actual_type}.)
      )
      @option_name = option_name
    end
  end

  # Error raised when +options+ and keyword overrides are both provided to a
  # CNPJ validator entry point.
  class CnpjValidatorInvalidArgumentCombinationException < BrUtilsArgumentError
    include Error
  end

  # Exception raised when the CNPJ validator +type+ option is not one of the
  # allowed values.
  class CnpjValidatorOptionTypeInvalidException < CnpjValidatorException
    include Error

    # @return [String] the offending option value
    attr_reader :actual_input

    # @return [Array<String>] allowed values for the option
    attr_reader :expected_values

    # @param actual_input [String] the offending option value
    # @param expected_values [Array<String>] allowed values for the option
    def initialize(actual_input, expected_values)
      quoted = expected_values.map { |value| %("#{value}") }.join(', ')
      super(
        "CNPJ validator option \"type\" accepts only the following values: #{quoted}. " \
        "Got \"#{actual_input}\"."
      )
      @actual_input = actual_input
      @expected_values = expected_values.dup.freeze
    end
  end

  # Base exception for all +cpf-dv+ domain errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CpfCheckDigitsException < CpfUtilsException
    include Error
  end

  # Base class for all +cpf-dv+ type errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CpfCheckDigitsTypeError < CpfUtilsTypeError
    include Error
  end

  # Error raised when the input provided to +CpfCheckDigits+ is not a +String+
  # or +Array<String>+.
  class CpfCheckDigitsInputTypeError < CpfCheckDigitsTypeError
    include Error

    # @param actual_input [Object] the offending input value (the whole array
    #   when a non-string element is found)
    # @param expected_type [String] description of the expected type (e.g.
    #   +"string or string[]"+)
    def initialize(actual_input, expected_type)
      actual_type = BrUtilsCommons.describe_type(actual_input)

      super(actual_input, actual_type, expected_type, "CPF input must be of type #{expected_type}. Got #{actual_type}.")
    end
  end

  # Exception raised when a CPF input does not have the required length.
  class CpfCheckDigitsInputLengthException < CpfCheckDigitsException
    include Error

    # @return [String, Array<String>] the original input
    attr_reader :actual_input

    # @return [String] the digits-only string used for counting
    attr_reader :evaluated_input

    # @return [Integer] minimum expected length (9)
    attr_reader :min_expected_length

    # @return [Integer] maximum expected length (11)
    attr_reader :max_expected_length

    # @param actual_input [String, Array<String>] the original input
    # @param evaluated_input [String] the digits-only string
    # @param min_expected_length [Integer] minimum expected length
    # @param max_expected_length [Integer] maximum expected length
    def initialize(actual_input, evaluated_input, min_expected_length, max_expected_length)
      super(build_message(actual_input, evaluated_input, min_expected_length, max_expected_length))
      @actual_input = actual_input
      @evaluated_input = evaluated_input
      @min_expected_length = min_expected_length
      @max_expected_length = max_expected_length
    end

    private

    def build_message(actual_input, evaluated_input, min_len, max_len)
      fmt_actual = FormatActualInput.call(actual_input)
      fmt_evaluated =
        if actual_input == evaluated_input
          evaluated_input.length.to_s
        else
          "#{evaluated_input.length} in \"#{evaluated_input}\""
        end

      "CPF input #{fmt_actual} does not contain #{min_len} to #{max_len} digits. " \
        "Got #{fmt_evaluated}."
    end
  end

  # Exception raised when a CPF input violates a non-length eligibility rule
  # (repeated base digits).
  class CpfCheckDigitsInputInvalidException < CpfCheckDigitsException
    include Error

    # @return [String, Array<String>] the original input
    attr_reader :actual_input

    # @return [String] human-readable reason why the input is invalid
    attr_reader :reason

    # @param actual_input [String, Array<String>] the original input
    # @param reason [String] human-readable reason why the input is invalid
    def initialize(actual_input, reason)
      super("CPF input #{FormatActualInput.call(actual_input)} is invalid. #{reason}")
      @actual_input = actual_input
      @reason = reason
    end
  end

  # Base exception for all +cpf-fmt+ domain errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CpfFormatterException < CpfUtilsException
    include Error
  end

  # Base class for all +cpf-fmt+ type errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CpfFormatterTypeError < CpfUtilsTypeError
    include Error
  end

  # Error raised when the input provided to the CPF formatter is not a
  # +String+ or +Array<String>+.
  class CpfFormatterInputTypeError < CpfFormatterTypeError
    include Error

    # @param actual_input [Object] the offending input value
    # @param expected_type [String] description of the expected type
    def initialize(actual_input, expected_type)
      actual_type = BrUtilsCommons.describe_type(actual_input)

      super(actual_input, actual_type, expected_type, "CPF input must be of type #{expected_type}. Got #{actual_type}.")
    end
  end

  # Error raised when a CPF formatting option has an invalid type.
  class CpfFormatterOptionsTypeError < CpfFormatterTypeError
    include Error

    # @return [String] the offending option key
    attr_reader :option_name

    # @param option_name [String] the offending option key
    # @param actual_input [Object] the offending option value
    # @param expected_type [String] description of the expected type
    def initialize(option_name, actual_input, expected_type)
      actual_type = BrUtilsCommons.describe_type(actual_input)

      super(
        actual_input,
        actual_type,
        expected_type,
        %(CPF formatting option "#{option_name}" must be of type #{expected_type}. Got #{actual_type}.)
      )
      @option_name = option_name
    end
  end

  # Error raised when +options+ and keyword overrides are both provided to a
  # CPF formatter entry point.
  class CpfFormatterInvalidArgumentCombinationException < BrUtilsArgumentError
    include Error
  end

  # Exception raised when +hidden_start+ or +hidden_end+ falls outside the valid
  # index range for CPF formatting.
  class CpfFormatterOptionsHiddenRangeInvalidException < CpfFormatterException
    include Error

    # @return [String] the offending option name
    attr_reader :option_name

    # @return [Integer] the offending value
    attr_reader :actual_input

    # @return [Integer] minimum valid index
    attr_reader :min_expected_value

    # @return [Integer] maximum valid index
    attr_reader :max_expected_value

    # @param option_name [String] the offending option key
    # @param actual_input [Integer] the offending value
    # @param min_expected_value [Integer] minimum valid index
    # @param max_expected_value [Integer] maximum valid index
    def initialize(option_name, actual_input, min_expected_value, max_expected_value)
      super(
        %(CPF formatting option "#{option_name}" must be an integer between ) \
        "#{min_expected_value} and #{max_expected_value}. Got #{actual_input}."
      )
      @option_name = option_name
      @actual_input = actual_input
      @min_expected_value = min_expected_value
      @max_expected_value = max_expected_value
    end
  end

  # Exception constructed when the sanitized CPF input does not have the
  # required length.
  #
  # Passed to the +on_fail+ callback as a {CpfFormatterException}; not raised
  # from +CpfFormatter#format+.
  class CpfFormatterInputLengthException < CpfFormatterException
    include Error

    # @return [String, Array<String>] the original input
    attr_reader :actual_input

    # @return [String] the sanitized digit string
    attr_reader :evaluated_input

    # @return [Integer] expected length (11)
    attr_reader :expected_length

    # @param actual_input [String, Array<String>] the original input
    # @param evaluated_input [String] the sanitized digit string
    # @param expected_length [Integer] expected length (11)
    def initialize(actual_input, evaluated_input, expected_length)
      super(build_message(actual_input, evaluated_input, expected_length))
      @actual_input = actual_input
      @evaluated_input = evaluated_input
      @expected_length = expected_length
    end

    private

    def build_message(actual_input, evaluated_input, expected_length)
      fmt_actual_input = FormatLengthExceptionInput.call(actual_input)
      fmt_evaluated_input =
        if actual_input == evaluated_input
          evaluated_input.length.to_s
        else
          %(#{evaluated_input.length} in "#{evaluated_input}")
        end

      "CPF input #{fmt_actual_input} does not contain #{expected_length} digits. " \
        "Got #{fmt_evaluated_input}."
    end
  end

  # Exception raised when a CPF formatting key option contains a disallowed
  # character.
  class CpfFormatterOptionsForbiddenKeyCharacterException < CpfFormatterException
    include Error

    # @return [String] the offending option name
    attr_reader :option_name

    # @return [String] the offending option value
    attr_reader :actual_input

    # @return [Array<String>] disallowed characters found in the value
    attr_reader :forbidden_characters

    # @param option_name [String] the offending option key
    # @param actual_input [String] the offending option value
    # @param forbidden_characters [Array<String>] disallowed characters
    def initialize(option_name, actual_input, forbidden_characters)
      quoted = forbidden_characters.map { |character| %("#{character}") }.join(', ')
      super(
        %(Value "#{actual_input}" for CPF formatting option "#{option_name}" contains ) \
        "disallowed characters (#{quoted})."
      )
      @option_name = option_name
      @actual_input = actual_input
      @forbidden_characters = forbidden_characters.dup.freeze
    end
  end

  # Base exception for all +cpf-gen+ domain errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CpfGeneratorException < CpfUtilsException
    include Error
  end

  # Base class for all +cpf-gen+ type errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CpfGeneratorTypeError < CpfUtilsTypeError
    include Error
  end

  # Error raised when a CPF generator option has an invalid type.
  class CpfGeneratorOptionsTypeError < CpfGeneratorTypeError
    include Error

    # @return [String] the offending option key
    attr_reader :option_name

    # @param option_name [String] the offending option key
    # @param actual_input [Object] the offending option value
    # @param expected_type [String] description of the expected type
    def initialize(option_name, actual_input, expected_type)
      actual_type = BrUtilsCommons.describe_type(actual_input)

      super(
        actual_input,
        actual_type,
        expected_type,
        %(CPF generator option "#{option_name}" must be of type #{expected_type}. Got #{actual_type}.)
      )
      @option_name = option_name
    end
  end

  # Error raised when +options+ and keyword overrides are both provided to a
  # CPF generator entry point.
  class CpfGeneratorInvalidArgumentCombinationException < BrUtilsArgumentError
    include Error
  end

  # Exception raised when the CPF generator +prefix+ option is invalid.
  class CpfGeneratorOptionPrefixInvalidException < CpfGeneratorException
    include Error

    # @return [String] the offending option value
    attr_reader :actual_input

    # @return [String] human-readable reason why the prefix is invalid
    attr_reader :reason

    # @param actual_input [String] the offending option value
    # @param reason [String] human-readable reason why the prefix is invalid
    def initialize(actual_input, reason)
      super("CPF generator option \"prefix\" with value \"#{actual_input}\" is invalid. #{reason}")
      @actual_input = actual_input
      @reason = reason
    end
  end

  # Base exception for all +cpf-val+ domain errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CpfValidatorException < CpfUtilsException
    include Error
  end

  # Base class for all +cpf-val+ type errors.
  #
  # Abstract by convention: prefer raising or constructing a concrete leaf
  # subclass.
  class CpfValidatorTypeError < CpfUtilsTypeError
    include Error
  end

  # Error raised when the input provided to the CPF validator is not a +String+
  # or +Array<String>+.
  class CpfValidatorInputTypeError < CpfValidatorTypeError
    include Error

    # @param actual_input [Object] the offending input value
    # @param expected_type [String] description of the expected type
    def initialize(actual_input, expected_type)
      actual_type = BrUtilsCommons.describe_type(actual_input)

      super(actual_input, actual_type, expected_type, "CPF input must be of type #{expected_type}. Got #{actual_type}.")
    end
  end

  # Error raised when a +cnpj-utilities+ settings argument has the wrong type.
  class CnpjUtilsTypeMismatchError < CnpjUtilsTypeError
    include Error

    # @param actual_input [Object] the offending settings value
    # @param expected_type [String] expected type name used in the message
    #   (defaults to +Hash+)
    def initialize(actual_input, expected_type = 'Hash')
      actual_type = actual_input.class.to_s

      super(
        actual_input,
        actual_type,
        expected_type,
        "CnpjUtils settings must be a #{expected_type}. Got #{actual_type}."
      )
    end
  end

  # Error raised when +settings+ and keyword overrides are both provided to a
  # +cnpj-utilities+ entry point.
  class CnpjUtilsInvalidArgumentCombinationException < BrUtilsArgumentError
    include Error
  end

  # Error raised when a +cpf-utilities+ settings argument has the wrong type.
  class CpfUtilsTypeMismatchError < CpfUtilsTypeError
    include Error

    # @param actual_input [Object] the offending settings value
    # @param expected_type [String] expected type name used in the message
    #   (defaults to +Hash+)
    def initialize(actual_input, expected_type = 'Hash')
      actual_type = actual_input.class.to_s

      super(
        actual_input,
        actual_type,
        expected_type,
        "CpfUtils settings must be a #{expected_type}. Got #{actual_type}."
      )
    end
  end

  # Error raised when +settings+ and keyword overrides are both provided to a
  # +cpf-utilities+ entry point.
  class CpfUtilsInvalidArgumentCombinationException < BrUtilsArgumentError
    include Error
  end

  # Error raised when a +br-utilities+ settings argument has the wrong type.
  class BrUtilsTypeMismatchError < BrUtilsTypeError
    include Error

    # @param actual_input [Object] the offending settings value
    # @param expected_type [String] expected type name used in the message
    #   (defaults to +Hash+)
    def initialize(actual_input, expected_type = 'Hash')
      actual_type = actual_input.class.to_s

      super(
        actual_input,
        actual_type,
        expected_type,
        "BrUtils settings must be a #{expected_type}. Got #{actual_type}."
      )
    end
  end

  # Error raised when +settings+ and keyword overrides are both provided to a
  # +br-utilities+ entry point.
  class BrUtilsInvalidArgumentCombinationException < BrUtilsArgumentError
    include Error
  end
end
