# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CpfDV::CpfCheckDigitsTypeError do
  before do
    stub_const('CpfDV::TestTypeError', Class.new(described_class))
  end

  subject(:error) { CpfDV::TestTypeError.new(123, 'integer number', 'string', 'some error') }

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

RSpec.describe CpfDV::CpfCheckDigitsInputTypeError do
  subject(:error) { described_class.new(123, 'string') }

  context 'when instantiated' do
    it 'is a TypeError under the shared hierarchy' do
      aggregate_failures do
        expect(error).to be_a(TypeError)
        expect(error).to be_a(BrUtilsCommons::BrUtilsTypeError)
        expect(error).to be_a(BrUtilsCommons::CpfUtilsTypeError)
        expect(error).to be_a(CpfDV::CpfCheckDigitsTypeError)
        expect(error).to be_a(BrUtilsCommons::Error)
      end
    end

    it 'exposes the aliased class name' do
      expect(error.class.name).to eq('BrUtilsCommons::CpfCheckDigitsInputTypeError')
    end

    it 'is the same class object as the commons definition' do
      expect(described_class).to equal(BrUtilsCommons::CpfCheckDigitsInputTypeError)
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
      expect(described_class.new(123, 'string[]').message)
        .to eq('CPF input must be of type string[]. Got integer number.')
    end
  end
end

RSpec.describe CpfDV::CpfCheckDigitsException do
  before do
    stub_const('CpfDV::TestDomainError', Class.new(described_class))
  end

  subject(:error) { CpfDV::TestDomainError.new('some error') }

  context 'when instantiated through a subclass' do
    it 'is a RangeError under the shared hierarchy' do
      aggregate_failures do
        expect(error).to be_a(RangeError)
        expect(error).to be_a(BrUtilsCommons::BrUtilsException)
        expect(error).to be_a(BrUtilsCommons::CpfUtilsException)
        expect(error).to be_a(described_class)
        expect(error).to be_a(BrUtilsCommons::Error)
      end
    end

    it 'exposes the subclass name' do
      expect(error.class.name).to eq('CpfDV::TestDomainError')
    end

    it 'exposes the message' do
      expect(error.message).to eq('some error')
    end
  end
end

RSpec.describe CpfDV::CpfCheckDigitsInputLengthException do
  subject(:error) do
    described_class.new('1.2.3.4.5', '12345', 9, 11)
  end

  context 'when instantiated' do
    it 'is a RangeError under the shared hierarchy' do
      aggregate_failures do
        expect(error).to be_a(RangeError)
        expect(error).to be_a(CpfDV::CpfCheckDigitsException)
        expect(error).to be_a(BrUtilsCommons::CpfUtilsException)
        expect(error).to be_a(BrUtilsCommons::BrUtilsException)
        expect(error).to be_a(BrUtilsCommons::Error)
      end
    end

    it 'exposes the aliased class name' do
      expect(error.class.name).to eq('BrUtilsCommons::CpfCheckDigitsInputLengthException')
    end

    it 'is the same class object as the commons definition' do
      expect(described_class).to equal(BrUtilsCommons::CpfCheckDigitsInputLengthException)
    end

    it 'sets actual_input' do
      expect(error.actual_input).to eq('1.2.3.4.5')
    end

    it 'sets evaluated_input' do
      expect(error.evaluated_input).to eq('12345')
    end

    it 'sets min_expected_length' do
      expect(error.min_expected_length).to eq(9)
    end

    it 'sets max_expected_length' do
      expect(error.max_expected_length).to eq(11)
    end

    it 'builds a descriptive message' do
      expect(error.message).to eq(
        'CPF input "1.2.3.4.5" does not contain 9 to 11 digits. Got 5 in "12345".'
      )
    end
  end
end

RSpec.describe CpfDV::CpfCheckDigitsInputInvalidException do
  subject(:error) do
    described_class.new('1.2.3.4.5', 'repeated digits')
  end

  context 'when instantiated' do
    it 'is a RangeError under the shared hierarchy' do
      aggregate_failures do
        expect(error).to be_a(RangeError)
        expect(error).to be_a(CpfDV::CpfCheckDigitsException)
        expect(error).to be_a(BrUtilsCommons::CpfUtilsException)
        expect(error).to be_a(BrUtilsCommons::BrUtilsException)
        expect(error).to be_a(BrUtilsCommons::Error)
      end
    end

    it 'exposes the aliased class name' do
      expect(error.class.name).to eq('BrUtilsCommons::CpfCheckDigitsInputInvalidException')
    end

    it 'sets actual_input' do
      expect(error.actual_input).to eq('1.2.3.4.5')
    end

    it 'sets reason' do
      expect(error.reason).to eq('repeated digits')
    end

    it 'builds a descriptive message' do
      expect(error.message).to eq(
        'CPF input "1.2.3.4.5" is invalid. repeated digits'
      )
    end
  end
end
