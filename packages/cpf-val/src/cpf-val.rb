# frozen_string_literal: true

require_relative 'cpf-val/version'
require_relative 'cpf-val/errors'
require_relative 'cpf-val/types'
require_relative 'cpf-val/cpf_validator'
require_relative 'cpf-val/cpf_val'

# Validates CPF (Cadastro de Pessoa Física) identifiers.
#
# Supports formatted or raw digit input. Invalid CPF data returns +false+; only
# documented errors are raised for API misuse (wrong input type).
#
# Errors fall into one category:
#
# - *API misuse* — the caller supplied a wrong type. Raised as
#   {CpfVal::CpfValidatorInputTypeError} under {CpfVal::CpfValidatorTypeError}
#   (+TypeError+).
#
# Every custom error includes {BrUtilsCommons::Error} so consumers can
# +rescue BrUtilsCommons::Error+ for a library-wide catch.
#
# Public API:
#
# - {CpfVal.cpf_val}
# - {CpfVal::CpfValidator}
# - {CpfVal::CPF_LENGTH}, {CpfVal::VERSION}
# - Type predicate: {CpfVal::CpfInput} (+String+ or +Array<String>+)
# - Error marker {BrUtilsCommons::Error}; domain ancestor
#   {CpfVal::CpfValidatorException}; type ancestor
#   {CpfVal::CpfValidatorTypeError}; misuse leaf
#   {CpfVal::CpfValidatorInputTypeError}
#
# @example
#   require 'cpf-val'
#
#   CpfVal.cpf_val('82911017366') # => true
module CpfVal
end
