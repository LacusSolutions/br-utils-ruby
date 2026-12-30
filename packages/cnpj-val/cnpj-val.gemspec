# frozen_string_literal: true

require_relative 'src/cnpj-val/version'

Gem::Specification.new do |spec|
  spec.name          = 'cnpj-val'
  spec.version       = CnpjVal::VERSION
  spec.authors       = ['Julio L. Muller']
  spec.email         = ['juliolmuller@outlook.com']
  spec.summary       = 'Validate CNPJ (Brazilian Business Tax ID)'
  spec.description   = 'Utility to validate CNPJ (Brazilian Business Tax ID)'
  spec.homepage      = 'https://github.com/LacusSolutions/br-utils-ruby'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 3.1'
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['rubygems_mfa_required'] = 'true'
  spec.files         = Dir['src/**/*'] + ['LICENSE', 'README.md', 'README.pt.md', 'CHANGELOG.md']
  spec.require_paths = ['src']
  spec.add_dependency 'br-utils-commons', '>= 1.0.0', '< 2.0.0'
  spec.add_dependency 'cnpj-dv', '>= 2.0.0', '< 2.1.0'
end
