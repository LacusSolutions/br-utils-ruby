# frozen_string_literal: true

require 'br-utils-commons'

module CnpjGen
  # Canonical error classes defined in {BrUtilsCommons}, re-exported under the
  # {CnpjGen} namespace.

  # Base exception for all +cnpj-gen+ domain errors.
  CnpjGeneratorException = BrUtilsCommons::CnpjGeneratorException

  # Base class for all +cnpj-gen+ type errors.
  CnpjGeneratorTypeError = BrUtilsCommons::CnpjGeneratorTypeError

  # Error raised when a CNPJ generator option has an invalid type.
  CnpjGeneratorOptionsTypeError = BrUtilsCommons::CnpjGeneratorOptionsTypeError

  # Error raised when options and keyword overrides are both provided.
  CnpjGeneratorInvalidArgumentCombinationException = BrUtilsCommons::CnpjGeneratorInvalidArgumentCombinationException

  # Exception raised when the generator +prefix+ option is invalid.
  CnpjGeneratorOptionPrefixInvalidException = BrUtilsCommons::CnpjGeneratorOptionPrefixInvalidException

  # Exception raised when the generator +type+ option is not allowed.
  CnpjGeneratorOptionTypeInvalidException = BrUtilsCommons::CnpjGeneratorOptionTypeInvalidException
end
