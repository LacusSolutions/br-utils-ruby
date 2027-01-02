# frozen_string_literal: true

require 'spec_helper'

# Deliberately independent of CnpjGen::CNPJ_TYPE_VALUES so production changes fail loudly.
TYPE_INVALID_EXPECTED_VALUES = %w[alphabetic alphanumeric numeric].freeze

RSpec.describe CnpjGen::CnpjGeneratorTypeError do
  before do
    stub_const('CnpjGen::TestTypeError', Class.new(described_class))
  end

  subject(:error) { CnpjGen::TestTypeError.new(123, 'integer number', 'string', 'some error') }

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

RSpec.describe CnpjGen::CnpjGeneratorOptionsTypeError do
  subject(:error) { described_class.new('format', 123, 'string') }

  it 'is a TypeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error).to be_a(CnpjGen::CnpjGeneratorTypeError)
      expect(error).to be_a(BrUtilsCommons::CnpjUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes the aliased class name' do
    expect(error.class.name).to eq('BrUtilsCommons::CnpjGeneratorOptionsTypeError')
  end

  it 'sets option_name' do
    expect(described_class.new('prefix', 123, 'string').option_name).to eq('prefix')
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
      'CNPJ generator option "format" must be of type string. Got integer number.'
    )
  end
end

RSpec.describe CnpjGen::CnpjGeneratorInvalidArgumentCombinationException do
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

RSpec.describe CnpjGen::CnpjGeneratorException do
  before do
    stub_const('CnpjGen::TestDomainError', Class.new(described_class))
  end

  subject(:error) { CnpjGen::TestDomainError.new('some error') }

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

RSpec.describe CnpjGen::CnpjGeneratorOptionPrefixInvalidException do
  subject(:error) { described_class.new('1.2.3.4.5', 'repeated digits') }

  it 'is a RangeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(RangeError)
      expect(error).to be_a(CnpjGen::CnpjGeneratorException)
      expect(error).to be_a(BrUtilsCommons::CnpjUtilsException)
      expect(error).to be_a(BrUtilsCommons::BrUtilsException)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes the aliased class name' do
    expect(error.class.name).to eq('BrUtilsCommons::CnpjGeneratorOptionPrefixInvalidException')
  end

  it 'sets actual_input' do
    expect(described_class.new('77777777', 'repeated digits').actual_input).to eq('77777777')
  end

  it 'sets reason' do
    expect(error.reason).to eq('repeated digits')
  end

  it 'builds a descriptive message' do
    expect(error.message).to eq(
      'CNPJ generator option "prefix" with value "1.2.3.4.5" is invalid. repeated digits'
    )
  end
end

RSpec.describe CnpjGen::CnpjGeneratorOptionTypeInvalidException do
  subject(:error) { described_class.new('boolean', TYPE_INVALID_EXPECTED_VALUES) }

  it 'is a RangeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(RangeError)
      expect(error).to be_a(CnpjGen::CnpjGeneratorException)
      expect(error).to be_a(BrUtilsCommons::CnpjUtilsException)
      expect(error).to be_a(BrUtilsCommons::BrUtilsException)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes the aliased class name' do
    expect(error.class.name).to eq('BrUtilsCommons::CnpjGeneratorOptionTypeInvalidException')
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
      %(CNPJ generator option "type" accepts only the following values: #{expected_values_string}. Got "boolean".)
    )
  end
end

RSpec.describe 'CnpjGen error namespace' do
  it 'removes the package-specific Error marker' do
    expect(CnpjGen.const_defined?(:Error)).to be(false)
  end

  it 're-exports shared marker for cross-package rescue' do
    expect { raise CnpjGen::CnpjGeneratorOptionPrefixInvalidException.new('x', 'reason') }
      .to raise_error(BrUtilsCommons::Error)
  end
end
