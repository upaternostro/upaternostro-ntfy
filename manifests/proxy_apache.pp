# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Configures Apache2 as an HTTPS reverse proxy with custom SSL/TLS certificates
#
# @param domain
#   Public host name.
# @param upstream
#   ntfy backend as host:port.
# @param ssl_cert
#   TLS certificate path (nginx: only without certbot).
# @param ssl_key
#   TLS key path (nginx: only without certbot).
# @param ssl_chain
#   Intermediate CA chain file.
class ntfy::proxy_apache (
  String                     $domain    = 'ntfy.yourdomain.com',
  String                     $upstream  = '127.0.0.1:2586',
  Stdlib::Unixpath           $ssl_cert  = '/etc/ssl/certs/ntfy.yourdomain.com.crt',
  Stdlib::Unixpath           $ssl_key   = '/etc/ssl/private/ntfy.yourdomain.com.key',
  Optional[Stdlib::Unixpath] $ssl_chain = undef,
) {
  require ntfy::service

  package { 'apache2':
    ensure => installed,
  }

  $apache_modules = ['proxy', 'proxy_http', 'proxy_wstunnel', 'rewrite', 'headers', 'ssl']

  $apache_modules.each |String $mod| {
    exec { "a2enmod_${mod}":
      command => "/usr/sbin/a2enmod ${mod}",
      creates => "/etc/apache2/mods-enabled/${mod}.load",
      require => Package['apache2'],
      notify  => Service['apache2'],
    }
  }

  $chain_directive = $ssl_chain ? {
    undef   => '',
    default => "SSLCertificateChainFile ${ssl_chain}",
  }

  file { "/etc/apache2/sites-available/${domain}.conf":
    ensure  => file,
    mode    => '0644',
    content => @("EOT"/$),
      <VirtualHost *:80>
        ServerName ${domain}
        Redirect permanent / https://${domain}/
      </VirtualHost>

      <VirtualHost *:443>
        ServerName ${domain}

        SSLEngine on
        SSLCertificateFile    ${ssl_cert}
        SSLCertificateKeyFile ${ssl_key}
        ${chain_directive}

        ProxyPreserveHost On
        ProxyRequests Off
        RequestHeader set X-Forwarded-Proto "https"

        ProxyTimeout 300

        RewriteEngine On
        RewriteCond %{HTTP:Upgrade} =websocket [NC]
        RewriteRule /(.*)           ws://${upstream}/\$1 [P,L]

        ProxyPass / http://${upstream}/ flushpackets=on
        ProxyPassReverse / http://${upstream}/

        ErrorLog \${APACHE_LOG_DIR}/${domain}_error.log
        CustomLog \${APACHE_LOG_DIR}/${domain}_access.log combined
      </VirtualHost>
      | EOT
    require => Package['apache2'],
    notify  => Service['apache2'],
  }

  exec { "a2ensite_${domain}":
    command => "/usr/sbin/a2ensite ${domain}.conf",
    creates => "/etc/apache2/sites-enabled/${domain}.conf",
    require => [
      File["/etc/apache2/sites-available/${domain}.conf"],
      Exec['a2enmod_proxy', 'a2enmod_proxy_http', 'a2enmod_proxy_wstunnel', 'a2enmod_rewrite', 'a2enmod_headers', 'a2enmod_ssl'],
    ],
    notify  => Service['apache2'],
  }

  service { 'apache2':
    ensure  => running,
    enable  => true,
    require => Package['apache2'],
  }
}
