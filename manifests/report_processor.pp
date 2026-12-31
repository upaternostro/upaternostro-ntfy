# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Configures the ntfy Puppet Server report processor (/etc/puppetlabs/puppet/ntfy.yaml)
#
# @param server_url
#   ntfy server receiving the reports.
# @param topic
#   Target topic.
# @param token
#   API token.
# @param statuses
#   Run statuses that trigger a notification.
# @param confdir
#   Puppet configuration directory.
# @param owner
#   Owner of ntfy.yaml.
# @param group
#   Group of ntfy.yaml.
class ntfy::report_processor (
  String                    $server_url = 'https://ntfy.yourdomain.com',
  String                    $topic      = 'puppet-alerts',
  Optional[Sensitive[String]] $token    = undef,
  Array[String]             $statuses   = ['failed'],
  Stdlib::Unixpath          $confdir    = '/etc/puppetlabs/puppet',
  String                    $owner      = 'puppet',
  String                    $group      = 'puppet',
) {
  $token_line = $token ? {
    undef   => '',
    default => "token: '${token.unwrap}'
",
  }

  $statuses_yaml = $statuses.map |String $s| { "  - '${s}'" }.join("
")

  file { "${confdir}/ntfy.yaml":
    ensure  => file,
    owner   => $owner,
    group   => $group,
    mode    => '0640',
    content => Sensitive("# Managed by Puppet - Do not edit manually
server_url: '${server_url}'
topic: '${topic}'
${token_line}statuses:
${statuses_yaml}
"),
  }
}
