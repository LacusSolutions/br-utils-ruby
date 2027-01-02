# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CpfVal::CpfValidatorTypeError do
  before do
    stub_const('CpfVal::TestTypeError', Class.new(described_class))
  end

  subject(:error) { CpfVal::TestTypeError.new(123, 'integer number', 'string', 'some error') }

  it 'is a TypeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::CpfUtilsTypeError)
      expect(error).to be_a(described_class)
      expect(error).to be_a(BrUtilsCommons::Error)
      expect(error.message).to eq('some error')
    end
  end
end

RSpec.describe CpfVal::CpfValidatorInputTypeError do
  subject(:error) { described_class.new(123, 'string') }

  it 'is a TypeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(TypeError)
      expect(error).to be_a(CpfVal::CpfValidatorTypeError)
      expect(error).to be_a(BrUtilsCommons::CpfUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
      expect(error).to be_a(BrUtilsCommons::Error)
    end
  end

  it 'exposes the aliased class name' do
    expect(error.class.name).to eq('BrUtilsCommons::CpfValidatorInputTypeError')
  end

  it 'is the same class object as the commons definition' do
    expect(described_class).to equal(BrUtilsCommons::CpfValidatorInputTypeError)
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
      .to eq('CPF input must be of type string. Got integer number.')
  end
end

RSpec.describe CpfVal::CpfValidatorException do
  before do
    stub_const('CpfVal::TestDomainError', Class.new(described_class))
  end

  subject(:error) { CpfVal::TestDomainError.new('some error') }

  it 'is a RangeError under the shared hierarchy' do
    aggregate_failures do
      expect(error).to be_a(RangeError)
      expect(error).to be_a(BrUtilsCommons::BrUtilsException)
      expect(error).to be_a(BrUtilsCommons::CpfUtilsException)
      expect(error).to be_a(described_class)
      expect(error).to be_a(BrUtilsCommons::Error)
      expect(error.message).to eq('some error')
    end
  end
end

RSpec.describe 'CpfVal error namespace' do
  it 'removes the package-specific Error marker' do
    expect(CpfVal.const_defined?(:Error)).to be(false)
  end

  it 're-exports shared marker for cross-package rescue' do
    expect { raise CpfVal::CpfValidatorInputTypeError.new(1, 'string') }
      .to raise_error(BrUtilsCommons::Error)
  end
end
