# frozen_string_literal: true

require 'br-utils-commons'

module CpfGen
  # Canonical error classes defined in {BrUtilsCommons}, re-exported under the
  # {CpfGen} namespace.

  # Base exception for all +cpf-gen+ domain errors.
  CpfGeneratorException = BrUtilsCommons::CpfGeneratorException

  # Base class for all +cpf-gen+ type errors.
  CpfGeneratorTypeError = BrUtilsCommons::CpfGeneratorTypeError

  # Error raised when a CPF generator option has an invalid type.
  CpfGeneratorOptionsTypeError = BrUtilsCommons::CpfGeneratorOptionsTypeError

  # Error raised when options and keyword overrides are both provided.
  CpfGeneratorInvalidArgumentCombinationException = BrUtilsCommons::CpfGeneratorInvalidArgumentCombinationException

  # Exception raised when the generator +prefix+ option is invalid.
  CpfGeneratorOptionPrefixInvalidException = BrUtilsCommons::CpfGeneratorOptionPrefixInvalidException
end
