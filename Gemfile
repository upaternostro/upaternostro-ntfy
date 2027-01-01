source ENV['GEM_SOURCE'] || 'https://rubygems.org'

# Default: Puppet 5.5 (Ruby 2.4 - 2.6). Set PUPPET_VERSION for 7.x and 8.x.
puppet_version = ENV.fetch('PUPPET_VERSION', '~> 5.5.0')
legacy = puppet_version.include?('5.5')

gem 'puppet', puppet_version
gem 'rake'
gem 'rspec-puppet', legacy ? '~> 2.10.0' : '~> 4.0'
gem 'puppetlabs_spec_helper', legacy ? '~> 2.16' : '~> 7.0'
gem 'puppet-lint', legacy ? '~> 2.5' : '~> 4.0'
gem 'metadata-json-lint', legacy ? '~> 2.0' : '~> 4.0'
