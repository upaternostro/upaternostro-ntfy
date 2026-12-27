# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
require 'puppet'
require 'yaml'
require 'net/http'
require 'uri'

Puppet::Reports.register_report(:ntfy) do
  desc <<-DESC
    Send Puppet run failure notifications to an ntfy server.
    Configure via /etc/puppetlabs/puppet/ntfy.yaml.
  DESC

  def process
    config_file = File.join(Puppet.settings[:confdir], 'ntfy.yaml')
    unless File.exist?(config_file)
      Puppet.warning("ntfy report processor: config file #{config_file} not found, skipping notification.")
      return
    end

    config = YAML.load_file(config_file) || {}
    server_url = config['server_url']
    topic      = config['topic']
    token      = config['token']
    statuses   = config['statuses'] || ['failed']

    if server_url.nil? || topic.nil?
      Puppet.err("ntfy report processor: 'server_url' and 'topic' must be set in #{config_file}")
      return
    end

    return unless statuses.include?(status)

    failed_resources = resource_statuses.select { |_k, r| r.failed }.keys
    summary = if failed_resources.empty?
                "Puppet run on #{host} finished with status: #{status}."
              else
                "Puppet run on #{host} failed (#{failed_resources.size} failed resource(s)): #{failed_resources.first(5).join(', ')}"
              end

    uri = URI.parse("#{server_url.chomp('/')}/#{topic}")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = (uri.scheme == 'https')
    http.open_timeout = 5
    http.read_timeout = 10

    request = Net::HTTP::Post.new(uri.request_uri)
    request['Title'] = "Puppet #{status.capitalize}: #{host}"
    request['Priority'] = (status == 'failed') ? 'high' : 'default'
    request['Tags'] = (status == 'failed') ? 'rotating_light,puppet' : 'white_check_mark,puppet'
    request['Authorization'] = "Bearer #{token}" unless token.nil? || token.empty?
    request.body = summary

    response = http.request(request)
    unless response.is_a?(Net::HTTPSuccess)
      Puppet.err("ntfy report processor: failed to send alert (HTTP #{response.code}): #{response.body}")
    end
  rescue StandardError => e
    Puppet.err("ntfy report processor: exception while sending notification: #{e.message}")
  end
end
