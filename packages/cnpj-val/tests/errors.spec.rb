# frozen_string_literal: true

require 'spec_helper'

# Deliberately independent of CnpjVal::CNPJ_TYPE_OPTIONS so production changes fail loudly.
TYPE_INVALID_EXPECTED_VALUES = %w[alphanumeric numeric].freeze

RSpec.describe CnpjVal::CnpjValidatorTypeError do
  before do
    stub_const('CnpjVal::TestTypeError', Class.new(described_class))
  end

  subject(:error) { CnpjVal::TestTypeError.new(123, 'integer number', 'string', 'some error') }

  it 'is a TypeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::CnpjUtilsTypeError)
      expect(error).to be_a(described_class)
      expect(error).to be_a(BrUtilsCommons::Error)
      expect(error.message).to eq('some error')
    end
  end
end

RSpec.describe CnpjVal::CnpjValidatorInputTypeError do
  subject(:error) { described_class.new(123, 'string') }

  it 'is a TypeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error).to be_a(CnpjVal::CnpjValidatorTypeError)
      expect(error).to be_a(BrUtilsCommons::CnpjUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes the aliased class name' do
    expect(error.class.name).to eq('BrUtilsCommons::CnpjValidatorInputTypeError')
  end

  it 'sets actual_input' do
    expect(error.actual_input).to eq(123)
  end

  it 'sets actual_type' do
    expect(error.actual_type).to eq('integer number')
  end

  it 'sets expected_type' do
    expect(described_class.new(123, 'string or string[]').expected_type)
      .to eq('string or string[]')
  end

  it 'builds a descriptive message' do
    expect(described_class.new(123, 'string').message)
      .to eq('CNPJ input must be of type string. Got integer number.')
  end
end

RSpec.describe CnpjVal::CnpjValidatorOptionsTypeError do
  subject(:error) { described_class.new('type', 123, 'string') }

  it 'is a TypeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error).to be_a(CnpjVal::CnpjValidatorTypeError)
      expect(error).to be_a(BrUtilsCommons::CnpjUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes the aliased class name' do
    expect(error.class.name).to eq('BrUtilsCommons::CnpjValidatorOptionsTypeError')
  end

  it 'sets option_name' do
    expect(error.option_name).to eq('type')
  end

  it 'sets actual_input' do
    expect(error.actual_input).to eq(123)
  end

  it 'sets actual_type' do
    expect(error.actual_type).to eq('integer number')
  end

  it 'sets expected_type' do
    expect(error.expected_type).to eq('string')
  end

  it 'builds a descriptive message' do
    expect(error.message).to eq(
      'CNPJ validator option "type" must be of type string. Got integer number.'
    )
  end
end

RSpec.describe CnpjVal::CnpjValidatorInvalidArgumentCombinationException do
  subject(:error) { described_class.new('invalid combination') }

  it 'is an ArgumentError under BrUtilsArgumentError' do
    aggregate_failures do
      expect(error).to be_a(ArgumentError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsArgumentError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'is not a domain error' do
    expect(error).not_to be_a(BrUtilsCommons::BrUtilsException)
  end
end

RSpec.describe CnpjVal::CnpjValidatorException do
  before do
    stub_const('CnpjVal::TestDomainError', Class.new(described_class))
  end

  subject(:error) { CnpjVal::TestDomainError.new('some error') }

  it 'is a RangeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(RangeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsException)
      expect(error).to be_a(BrUtilsCommons::CnpjUtilsException)
      expect(error).to be_a(described_class)
      expect(error).to be_a(BrUtilsCommons::Error)
      expect(error.message).to eq('some error')
    end
  end
end

RSpec.describe CnpjVal::CnpjValidatorOptionTypeInvalidException do
  subject(:error) { described_class.new('boolean', TYPE_INVALID_EXPECTED_VALUES) }

  it 'is a RangeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(RangeError)
      expect(error).to be_a(CnpjVal::CnpjValidatorException)
      expect(error).to be_a(BrUtilsCommons::CnpjUtilsException)
      expect(error).to be_a(BrUtilsCommons::BrUtilsException)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes the aliased class name' do
    expect(error.class.name).to eq('BrUtilsCommons::CnpjValidatorOptionTypeInvalidException')
  end

  it 'sets actual_input' do
    expect(error.actual_input).to eq('boolean')
  end

  it 'sets expected_values' do
    expect(error.expected_values).to eq(TYPE_INVALID_EXPECTED_VALUES)
  end

  it 'freezes expected_values' do
    expect(error.expected_values).to be_frozen
  end

  it 'builds a descriptive message' do
    expected_values_string = TYPE_INVALID_EXPECTED_VALUES.map { |value| %("#{value}") }.join(', ')

    expect(error.message).to eq(
      %(CNPJ validator option "type" accepts only the following values: #{expected_values_string}. Got "boolean".)
    )
  end
end

RSpec.describe 'CnpjVal error namespace' do
  it 'removes the package-specific Error marker' do
    expect(CnpjVal.const_defined?(:Error)).to be(false)
  end

  it 're-exports shared marker for cross-package rescue' do
    expect { raise CnpjVal::CnpjValidatorInputTypeError.new(1, 'string') }
      .to raise_error(BrUtilsCommons::Error)
  end
end
