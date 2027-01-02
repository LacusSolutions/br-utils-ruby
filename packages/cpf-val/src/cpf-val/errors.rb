# frozen_string_literal: true

require 'br-utils-commons'

module CpfVal
  # Canonical error classes defined in {BrUtilsCommons}, re-exported under the
  # {CpfVal} namespace.

  # Base exception for all +cpf-val+ domain errors.
  CpfValidatorException = BrUtilsCommons::CpfValidatorException

  # Base class for all +cpf-val+ type errors.
  CpfValidatorTypeError = BrUtilsCommons::CpfValidatorTypeError

  # Error raised when the CPF input has the wrong type.
  CpfValidatorInputTypeError = BrUtilsCommons::CpfValidatorInputTypeError
end
