# frozen_string_literal: true

require 'br-utils-commons'

module CnpjVal
  # Canonical error classes defined in {BrUtilsCommons}, re-exported under the
  # {CnpjVal} namespace.

  # Base exception for all +cnpj-val+ domain errors.
  CnpjValidatorException = BrUtilsCommons::CnpjValidatorException

  # Base class for all +cnpj-val+ type errors.
  CnpjValidatorTypeError = BrUtilsCommons::CnpjValidatorTypeError

  # Error raised when the CNPJ input has the wrong type.
  CnpjValidatorInputTypeError = BrUtilsCommons::CnpjValidatorInputTypeError

  # Error raised when a CNPJ validator option has an invalid type.
  CnpjValidatorOptionsTypeError = BrUtilsCommons::CnpjValidatorOptionsTypeError

  # Error raised when options and keyword overrides are both provided.
  CnpjValidatorInvalidArgumentCombinationException = BrUtilsCommons::CnpjValidatorInvalidArgumentCombinationException

  # Exception raised when the validator +type+ option is not allowed.
  CnpjValidatorOptionTypeInvalidException = BrUtilsCommons::CnpjValidatorOptionTypeInvalidException
end
