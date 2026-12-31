# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Installs Caddy and configures it as an automatic HTTPS reverse proxy for ntfy
#
# @param domain
#   Public host name.
# @param upstream
#   ntfy backend as host:port.
# @param email
#   Contact address for Let's Encrypt.
class ntfy::proxy_caddy (
  String $domain   = 'ntfy.yourdomain.com',
  String $upstream = '127.0.0.1:2586',
  String $email    = 'admin@yourdomain.com',
) {
  require ntfy::service

  package { ['debian-keyring', 'debian-archive-keyring', 'apt-transport-https', 'curl']:
    ensure => installed,
  }

  exec { 'caddy_gpg_key':
    command => '/usr/bin/curl -1sLf "https://dl.cloudsmith.io/public/caddy/stable/gpg.key" | /usr/bin/gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg',
    creates => '/usr/share/keyrings/caddy-stable-archive-keyring.gpg',
    require => Package['curl'],
  }

  file { '/etc/apt/sources.list.d/caddy-stable.list':
    ensure  => file,
    content => "deb [signed-by=/usr/share/keyrings/caddy-stable-archive-keyring.gpg] https://dl.cloudsmith.io/public/caddy/stable/deb/debian any-version main\n",
    mode    => '0644',
    require => Exec['caddy_gpg_key'],
    notify  => Exec['caddy_apt_update'],
  }

  exec { 'caddy_apt_update':
    command     => '/usr/bin/apt-get update',
    refreshonly => true,
  }

  package { 'caddy':
    ensure  => installed,
    require => [
      File['/etc/apt/sources.list.d/caddy-stable.list'],
      Exec['caddy_apt_update'],
    ],
  }

  file { '/etc/caddy/Caddyfile':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => @("EOT"),
      {
        email ${email}
      }

      ${domain} {
        reverse_proxy ${upstream}

        @http {
          protocol http
        }
        redir @http https://{host}{uri}
      }
      | EOT
    require => Package['caddy'],
    notify  => Service['caddy'],
  }

  service { 'caddy':
    ensure  => running,
    enable  => true,
    require => Package['caddy'],
  }
}
