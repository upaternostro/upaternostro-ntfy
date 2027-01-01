require 'rspec-puppet'
require 'yaml'

fixtures = File.expand_path('fixtures', __dir__)

RSpec.configure do |c|
  c.module_path = File.join(fixtures, 'modules')
  c.manifest_dir = File.join(fixtures, 'manifests') if c.respond_to?(:manifest_dir=)
end

FACTS = {
  osfamily: 'Debian',
  operatingsystem: 'Debian',
  operatingsystemmajrelease: '12',
  os: { 'name' => 'Debian', 'family' => 'Debian', 'architecture' => 'amd64', 'release' => { 'major' => '12' } },
  networking: { 'fqdn' => 'node.example.org' },
}.freeze
