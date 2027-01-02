# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CnpjDV do
  context 'when inspecting constants' do
    it 'exposes CNPJ_MIN_LENGTH as 12' do
      expect(described_class::CNPJ_MIN_LENGTH).to eq(12)
    end

    it 'exposes CNPJ_MAX_LENGTH as 14' do
      expect(described_class::CNPJ_MAX_LENGTH).to eq(14)
    end
  end

  context 'when inspecting public constants' do
    it 'defines CnpjCheckDigits' do
      expect(described_class.const_defined?(:CnpjCheckDigits)).to be(true)
    end

    it 'does not define the removed Error marker' do
      expect(described_class.const_defined?(:Error)).to be(false)
    end

    it 'aliases CnpjCheckDigitsException' do
      expect(described_class.const_defined?(:CnpjCheckDigitsException)).to be(true)
    end

    it 'aliases CnpjCheckDigitsTypeError' do
      expect(described_class.const_defined?(:CnpjCheckDigitsTypeError)).to be(true)
    end

    it 'aliases CnpjCheckDigitsInputTypeError' do
      expect(described_class.const_defined?(:CnpjCheckDigitsInputTypeError)).to be(true)
    end

    it 'aliases CnpjCheckDigitsInputLengthException' do
      expect(described_class.const_defined?(:CnpjCheckDigitsInputLengthException)).to be(true)
    end

    it 'aliases CnpjCheckDigitsInputInvalidException' do
      expect(described_class.const_defined?(:CnpjCheckDigitsInputInvalidException)).to be(true)
    end
  end

  context 'when inspecting public types' do
    it 'exposes an instantiable CnpjCheckDigits' do
      instance = described_class::CnpjCheckDigits.new('914157320007')

      aggregate_failures do
        expect(instance).to be_a(described_class::CnpjCheckDigits)
        expect(instance.first).to eq('9')
        expect(instance.second).to eq('3')
        expect(instance.cnpj).to eq('91415732000793')
      end
    end

    it 'exposes CnpjCheckDigitsInputTypeError as a TypeError' do
      expect(described_class::CnpjCheckDigitsInputTypeError < TypeError).to be(true)
    end

    it 'exposes instantiable CnpjCheckDigitsInputTypeError' do
      instance = described_class::CnpjCheckDigitsInputTypeError.new(123, 'string')

      aggregate_failures do
        expect(instance.actual_input).to eq(123)
        expect(instance).to be_a(BrUtilsCommons::Error)
        expect(instance).to be_a(BrUtilsCommons::BrUtilsTypeError)
        expect(instance.message).to eq(
          'CNPJ input must be of type string. Got integer number.'
        )
      end
    end

    it 'exposes CnpjCheckDigitsException as a RangeError' do
      expect(described_class::CnpjCheckDigitsException < RangeError).to be(true)
    end

    it 'exposes instantiable CnpjCheckDigitsInputLengthException' do
      instance = described_class::CnpjCheckDigitsInputLengthException.new('x', '1', 12, 14)

      aggregate_failures do
        expect(instance.min_expected_length).to eq(12)
        expect(instance.max_expected_length).to eq(14)
        expect(instance).to be_a(described_class::CnpjCheckDigitsException)
        expect(instance).to be_a(BrUtilsCommons::BrUtilsException)
        expect(instance).to be_a(BrUtilsCommons::Error)
      end
    end

    it 'exposes instantiable CnpjCheckDigitsInputInvalidException' do
      instance = described_class::CnpjCheckDigitsInputInvalidException.new(
        '123',
        'some reason'
      )

      aggregate_failures do
        expect(instance.actual_input).to eq('123')
        expect(instance.reason).to eq('some reason')
        expect(instance).to be_a(described_class::CnpjCheckDigitsException)
        expect(instance).to be_a(RangeError)
        expect(instance).to be_a(BrUtilsCommons::Error)
        expect(instance.message).to eq('CNPJ input "123" is invalid. some reason')
      end
    end
  end
end
