# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Configures Nginx as an HTTPS reverse proxy (via Certbot or custom SSL/TLS certificates)
#
# @param domain
#   Public host name.
# @param upstream
#   ntfy backend as host:port.
# @param use_certbot
#   Obtain the certificate with certbot.
# @param email
#   Contact address for Let's Encrypt.
# @param ssl_cert
#   TLS certificate path (nginx: only without certbot).
# @param ssl_key
#   TLS key path (nginx: only without certbot).
# @param client_max_body_size
#   Maximum request body size.
class ntfy::proxy_nginx (
  String           $domain               = 'ntfy.yourdomain.com',
  String           $upstream             = '127.0.0.1:2586',
  Boolean          $use_certbot          = true,
  String           $email                = 'admin@yourdomain.com',
  Stdlib::Unixpath $ssl_cert             = '/etc/ssl/certs/ntfy.yourdomain.com.crt',
  Stdlib::Unixpath $ssl_key              = '/etc/ssl/private/ntfy.yourdomain.com.key',
  String           $client_max_body_size = '15M',
) {
  require ntfy::service

  $packages = $use_certbot ? {
    true    => ['nginx', 'certbot', 'python3-certbot-nginx'],
    default => ['nginx'],
  }

  package { $packages:
    ensure => installed,
  }

  if $use_certbot {
    file { "/etc/nginx/sites-available/${domain}.conf":
      ensure  => file,
      mode    => '0644',
      content => @("EOT"),
        server {
          listen 80;
          listen [::]:80;
          server_name ${domain};

          client_max_body_size ${client_max_body_size};

          location / {
            proxy_pass http://${upstream};
            proxy_http_version 1.1;

            proxy_set_header Upgrade \$http_upgrade;
            proxy_set_header Connection "upgrade";
            proxy_set_header Host \$http_host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto \$scheme;

            proxy_buffering off;
            proxy_request_buffering off;
            proxy_connect_timeout 3m;
            proxy_send_timeout 3m;
            proxy_read_timeout 3m;
          }
        }
        | EOT
      require => Package['nginx'],
      notify  => Service['nginx'],
    }
  } else {
    file { "/etc/nginx/sites-available/${domain}.conf":
      ensure  => file,
      mode    => '0644',
      content => @("EOT"),
        server {
          listen 80;
          listen [::]:80;
          server_name ${domain};
          return 301 https://\$host\$request_uri;
        }

        server {
          listen 443 ssl http2;
          listen [::]:443 ssl http2;
          server_name ${domain};

          ssl_certificate     ${ssl_cert};
          ssl_certificate_key ${ssl_key};

          client_max_body_size ${client_max_body_size};

          location / {
            proxy_pass http://${upstream};
            proxy_http_version 1.1;

            proxy_set_header Upgrade \$http_upgrade;
            proxy_set_header Connection "upgrade";
            proxy_set_header Host \$http_host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto "https";

            proxy_buffering off;
            proxy_request_buffering off;
            proxy_connect_timeout 3m;
            proxy_send_timeout 3m;
            proxy_read_timeout 3m;
          }
        }
        | EOT
      require => Package['nginx'],
      notify  => Service['nginx'],
    }
  }

  file { "/etc/nginx/sites-enabled/${domain}.conf":
    ensure  => link,
    target  => "/etc/nginx/sites-available/${domain}.conf",
    require => File["/etc/nginx/sites-available/${domain}.conf"],
    notify  => Service['nginx'],
  }

  service { 'nginx':
    ensure  => running,
    enable  => true,
    require => Package['nginx'],
  }

  if $use_certbot {
    exec { "certbot_nginx_${domain}":
      command => "/usr/bin/certbot --nginx -n --agree-tos --email '${email}' -d '${domain}' --redirect",
      creates => "/etc/letsencrypt/live/${domain}/fullchain.pem",
      require => [
        Package['certbot', 'python3-certbot-nginx'],
        File["/etc/nginx/sites-enabled/${domain}.conf"],
        Service['nginx'],
      ],
    }
  }
}
