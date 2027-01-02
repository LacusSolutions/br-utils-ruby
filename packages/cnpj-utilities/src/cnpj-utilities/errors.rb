# frozen_string_literal: true

require 'br-utils-commons'

class CnpjUtils
  # Canonical error classes defined in {BrUtilsCommons}, re-exported under the
  # {CnpjUtils} namespace.

  # Base class for all +cnpj-utilities+ type errors.
  CnpjUtilsTypeError = BrUtilsCommons::CnpjUtilsTypeError

  # Error raised when a +cnpj-utilities+ settings argument has the wrong type.
  CnpjUtilsTypeMismatchError = BrUtilsCommons::CnpjUtilsTypeMismatchError

  # Error raised when settings and keyword overrides are both provided.
  CnpjUtilsInvalidArgumentCombinationException = BrUtilsCommons::CnpjUtilsInvalidArgumentCombinationException
end
