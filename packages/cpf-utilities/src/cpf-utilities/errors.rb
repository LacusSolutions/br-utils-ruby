# frozen_string_literal: true

require 'br-utils-commons'

class CpfUtils
  # Canonical error classes defined in {BrUtilsCommons}, re-exported under the
  # {CpfUtils} namespace.

  # Base exception for all +cpf-utilities+ domain errors.
  CpfUtilsException = BrUtilsCommons::CpfUtilsException

  # Base class for all +cpf-utilities+ type errors.
  CpfUtilsTypeError = BrUtilsCommons::CpfUtilsTypeError

  # Error raised when a +cpf-utilities+ settings argument has the wrong type.
  CpfUtilsTypeMismatchError = BrUtilsCommons::CpfUtilsTypeMismatchError

  # Error raised when settings and keyword overrides are both provided.
  CpfUtilsInvalidArgumentCombinationException = BrUtilsCommons::CpfUtilsInvalidArgumentCombinationException
end
