# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BrUtilsCommons::Error do
  it 'is a module' do
    expect(described_class).to be_a(Module)
    expect(described_class).not_to be_a(Class)
  end

  it 'marks domain, type, and argument errors across both domains' do
    errors = [
      BrUtilsCommons::BrUtilsException.new('x'),
      BrUtilsCommons::CnpjUtilsException.new('x'),
      BrUtilsCommons::CnpjCheckDigitsException.new('x'),
      BrUtilsCommons::CnpjFormatterException.new('x'),
      BrUtilsCommons::CnpjGeneratorException.new('x'),
      BrUtilsCommons::CnpjValidatorException.new('x'),
      BrUtilsCommons::CpfUtilsException.new('x'),
      BrUtilsCommons::CpfCheckDigitsException.new('x'),
      BrUtilsCommons::CpfFormatterException.new('x'),
      BrUtilsCommons::CpfGeneratorException.new('x'),
      BrUtilsCommons::CpfValidatorException.new('x'),
      BrUtilsCommons::BrUtilsTypeError.new(nil, 'nil', 'string', 'x'),
      BrUtilsCommons::CnpjUtilsTypeError.new(nil, 'nil', 'string', 'x'),
      BrUtilsCommons::CnpjCheckDigitsTypeError.new(nil, 'nil', 'string', 'x'),
      BrUtilsCommons::CnpjFormatterTypeError.new(nil, 'nil', 'string', 'x'),
      BrUtilsCommons::CnpjGeneratorTypeError.new(nil, 'nil', 'string', 'x'),
      BrUtilsCommons::CnpjValidatorTypeError.new(nil, 'nil', 'string', 'x'),
      BrUtilsCommons::CpfUtilsTypeError.new(nil, 'nil', 'string', 'x'),
      BrUtilsCommons::CpfCheckDigitsTypeError.new(nil, 'nil', 'string', 'x'),
      BrUtilsCommons::CpfFormatterTypeError.new(nil, 'nil', 'string', 'x'),
      BrUtilsCommons::CpfGeneratorTypeError.new(nil, 'nil', 'string', 'x'),
      BrUtilsCommons::CpfValidatorTypeError.new(nil, 'nil', 'string', 'x'),
      BrUtilsCommons::CnpjCheckDigitsInputTypeError.new(1, 'string'),
      BrUtilsCommons::CnpjFormatterInputTypeError.new(1, 'string'),
      BrUtilsCommons::CnpjFormatterOptionsTypeError.new('hidden', 1, 'boolean'),
      BrUtilsCommons::CnpjGeneratorOptionsTypeError.new('format', 1, 'boolean'),
      BrUtilsCommons::CnpjValidatorInputTypeError.new(1, 'string'),
      BrUtilsCommons::CnpjValidatorOptionsTypeError.new('type', 1, 'string'),
      BrUtilsCommons::CpfCheckDigitsInputTypeError.new(1, 'string'),
      BrUtilsCommons::CpfFormatterInputTypeError.new(1, 'string'),
      BrUtilsCommons::CpfFormatterOptionsTypeError.new('hidden', 1, 'boolean'),
      BrUtilsCommons::CpfGeneratorOptionsTypeError.new('format', 1, 'boolean'),
      BrUtilsCommons::CpfValidatorInputTypeError.new(1, 'string'),
      BrUtilsCommons::CnpjUtilsTypeMismatchError.new('x'),
      BrUtilsCommons::CpfUtilsTypeMismatchError.new('x'),
      BrUtilsCommons::BrUtilsTypeMismatchError.new('x'),
      BrUtilsCommons::BrUtilsArgumentError.new('x'),
      BrUtilsCommons::CnpjFormatterInvalidArgumentCombinationException.new('x'),
      BrUtilsCommons::CnpjGeneratorInvalidArgumentCombinationException.new('x'),
      BrUtilsCommons::CnpjValidatorInvalidArgumentCombinationException.new('x'),
      BrUtilsCommons::CpfFormatterInvalidArgumentCombinationException.new('x'),
      BrUtilsCommons::CpfGeneratorInvalidArgumentCombinationException.new('x'),
      BrUtilsCommons::CnpjUtilsInvalidArgumentCombinationException.new('x'),
      BrUtilsCommons::CpfUtilsInvalidArgumentCombinationException.new('x'),
      BrUtilsCommons::BrUtilsInvalidArgumentCombinationException.new('x')
    ]

    errors.each do |error|
      expect(error).to be_a(described_class)
    end
  end
end

RSpec.describe BrUtilsCommons::BrUtilsTypeError do
  subject(:error) { described_class.new('x', 'string', 'integer', 'message') }

  it 'is a TypeError that stores type attributes' do
    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error.actual_input).to eq('x')
      expect(error.actual_type).to eq('string')
      expect(error.expected_type).to eq('integer')
      expect(error.message).to eq('message')
    end
  end
end

RSpec.describe 'BrUtilsCommons error hierarchy' do
  it 'places all domain errors under BrUtilsException and package roots' do
    error = BrUtilsCommons::CnpjFormatterInputLengthException.new('x', 'x', 14)

    aggregate_failures do
      expect(error).to be_a(RangeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsException)
      expect(error).to be_a(BrUtilsCommons::CnpjUtilsException)
      expect(error).to be_a(BrUtilsCommons::CnpjFormatterException)
      expect(error).to be_a(BrUtilsCommons::Error)
    end

    cpf_error = BrUtilsCommons::CpfGeneratorOptionPrefixInvalidException.new('x', 'reason')

    aggregate_failures do
      expect(cpf_error).to be_a(RangeError)
      expect(cpf_error).to be_a(BrUtilsCommons::BrUtilsException)
      expect(cpf_error).to be_a(BrUtilsCommons::CpfUtilsException)
      expect(cpf_error).to be_a(BrUtilsCommons::CpfGeneratorException)
      expect(cpf_error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'places all type errors under BrUtilsTypeError and package roots' do
    error = BrUtilsCommons::CnpjCheckDigitsInputTypeError.new(1, 'string')

    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::CnpjUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::CnpjCheckDigitsTypeError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end

    cpf_error = BrUtilsCommons::CpfValidatorInputTypeError.new(1, 'string')

    aggregate_failures do
      expect(cpf_error).to be_a(TypeError)
      expect(cpf_error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(cpf_error).to be_a(BrUtilsCommons::CpfUtilsTypeError)
      expect(cpf_error).to be_a(BrUtilsCommons::CpfValidatorTypeError)
      expect(cpf_error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'places all invalid argument combinations under BrUtilsArgumentError only' do
    BrUtilsCommons.constants.grep(/InvalidArgumentCombinationException\z/).each do |name|
      klass = BrUtilsCommons.const_get(name)
      error = klass.new('message')

      aggregate_failures do
        expect(error).to be_a(ArgumentError)
        expect(error).to be_a(BrUtilsCommons::BrUtilsArgumentError)
        expect(error).to be_a(BrUtilsCommons::Error)
        expect(error).not_to be_a(BrUtilsCommons::BrUtilsException)
        expect(error).not_to be_a(BrUtilsCommons::BrUtilsTypeError)
      end
    end
  end

  it 'uses a shared marker module across packages for cross-package rescue' do
    expect do
      raise BrUtilsCommons::CnpjFormatterOptionsHiddenRangeInvalidException.new('hidden_start', -1, 0, 13)
    end.to raise_error(BrUtilsCommons::Error)
  end
end
