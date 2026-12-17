# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name = 'bbservices'
  spec.version = '4.1.1'
  spec.authors = 'Stuart Farnaby, Big Bear Studios'
  spec.license = 'MIT'
  spec.homepage = 'https://github.com/bigbearstudios/bbservices-ruby'
  spec.metadata = {
    'source_code_uri' => 'https://github.com/bigbearstudios/bbservices-ruby',
    'changelog_uri' => 'https://github.com/bigbearstudios/bbservices-ruby/blob/main/CHANGELOG',
    'bug_tracker_uri' => 'https://github.com/bigbearstudios/bbservices-ruby/issues',
    'rubygems_mfa_required' => 'true'
  }
  spec.summary = 'A simple PORO service library for Ruby'
  spec.description = 'A lightweight framework for building reusable, testable service objects. ' \
                     'Run a service safely (errors captured) or unsafely (errors raised), check its ' \
                     'success or failure, and chain services together with .then.'

  spec.required_ruby_version = '>= 3.3.0'

  spec.files = ['lib/bbservices.rb']
  spec.files += Dir['lib/**/*.rb']
  spec.files += %w[LICENSE README.md CHANGELOG]
  spec.require_paths = ['lib']

  spec.add_development_dependency 'rspec', '~> 3.13'
  spec.add_development_dependency 'simplecov', '~> 1.3'
end
