# frozen_string_literal: true

require_relative 'src/br-utils-commons/version'

Gem::Specification.new do |spec|
  spec.name          = 'br-utils-commons'
  spec.version       = BrUtilsCommons::VERSION
  spec.authors       = ['Julio L. Muller']
  spec.email         = ['juliolmuller@outlook.com']
  spec.summary       = 'Reusable utilities for BR Utils Ruby packages'
  spec.description   = 'Reusable utilities for BR Utils gems: type description, random sequences, and shared errors.'
  spec.homepage      = 'https://github.com/LacusSolutions/br-utils-ruby'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 3.1'
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['rubygems_mfa_required'] = 'true'
  spec.files         = Dir['src/**/*'] + ['LICENSE', 'README.md', 'CHANGELOG.md']
  spec.require_paths = ['src']
end
