# upaternostro-ntfy

[![CI](https://github.com/upaternostro/upaternostro-ntfy/actions/workflows/ci.yml/badge.svg)](https://github.com/upaternostro/upaternostro-ntfy/actions/workflows/ci.yml)
[![Release](https://github.com/upaternostro/upaternostro-ntfy/actions/workflows/release.yml/badge.svg)](https://github.com/upaternostro/upaternostro-ntfy/actions/workflows/release.yml)
[![License](https://img.shields.io/badge/License-EUPL-1.2-blue.svg)](https://opensource.org/licenses/EUPL-1.2)

Puppet module to install, configure, and declaratively manage a self-hosted **[ntfy](https://ntfy.sh/)** push notification server on **Debian**, complete with **Apache2**, **Nginx**, or **Caddy** HTTPS reverse proxy options, user management, topic ACLs, API tokens, and a **Puppet Report Processor** for automated run failure alerts.

## Table of Contents

1. [Features](#features)
2. [Requirements](#requirements)
3. [Quick Start](#quick-start)
4. [Managing Users, Permissions, and API Tokens](#managing-users-permissions-and-api-tokens)
5. [HTTPS Reverse Proxy Options](#https-reverse-proxy-options)
   * [Apache2 (`ntfy::proxy_apache`)](#apache2-ntfyproxy_apache)
   * [Nginx (`ntfy::proxy_nginx`)](#nginx-ntfyproxy_nginx)
   * [Caddy (`ntfy::proxy_caddy`)](#caddy-ntfyproxy_caddy)
6. [Puppet Report Processor (Automated Failure Alerts)](#puppet-report-processor-automated-failure-alerts)
7. [Hiera Configuration](#hiera-configuration)
8. [Development, Testing & Release](#development-testing--release)
9. [Parameter Reference](#parameter-reference)

---

## Features

* **Automated Installation**: Configures the official `archive.ntfy.sh` APT GPG key and repository (`amd64` / `arm64`).
* **Centralized Configuration**: Renders `/etc/ntfy/server.yml` via an EPP template and enforces permissions on cache and database directories.
* **Declarative Access Management**:
  * `ntfy::user`: Creates or removes users in the SQLite database (uses `Sensitive[String]` to prevent password leaks in Puppet logs/reports).
  * `ntfy::access`: Manages topic ACL rules (`read-write`, `read-only`, `write-only`, `deny`) on individual topics or wildcards.
  * `ntfy::token` & `auth_tokens`: Supports both static declarative tokens in `server.yml` and dynamic CLI-generated tokens via `ntfy token`.
* **Flexible HTTPS Reverse Proxies**:
  * `ntfy::proxy_apache`: Configures Apache2 with WebSocket tunneling (`mod_proxy_wstunnel`), unbuffered SSE (`flushpackets=on`), HTTP-to-HTTPS redirect, and custom SSL/TLS certificates.
  * `ntfy::proxy_nginx`: Configures Nginx with WebSocket/SSE headers, disabled proxy buffering, and optional automated Let's Encrypt certificates via Certbot (or custom certificates).
  * `ntfy::proxy_caddy`: Configures Caddy from the official repository with automatic Let's Encrypt HTTPS and native WebSocket/SSE support.
* **Puppet Report Processor (`lib/puppet/reports/ntfy.rb`)**: Sends real-time push alerts whenever a Puppet agent run fails.

---

## Requirements

* **Operating System**: Debian 11 (Bullseye), Debian 12 (Bookworm), or Debian 13 (Trixie).
* **Puppet**: Puppet 5.5 (tested with 5.5.22).
* **Dependencies**: `puppetlabs/stdlib` (`>= 4.25.0`).

---

## License

This software is licensed under EUPL v1.2 or above. See [LICENSE.md](LICENSE.md) for full license text.

---

## Quick Start

Basic setup behind a local reverse proxy with anonymous access disabled (`deny-all`):

```puppet
class { 'ntfy':
  base_url            => 'https://ntfy.yourdomain.com',
  listen_http         => '127.0.0.1:2586',
  behind_proxy        => true,
  auth_default_access => 'deny-all',
}
```

---

## Managing Users, Permissions, and API Tokens

You can declare users, ACL rules, and API tokens directly through the `ntfy` main class hashes (or by instantiating individual defined types):

```puppet
class { 'ntfy':
  base_url            => 'https://ntfy.yourdomain.com',
  listen_http         => '127.0.0.1:2586',
  behind_proxy        => true,
  auth_default_access => 'deny-all',

  users => {
    'admin' => {
      password => Sensitive('SuperSecureAdminPassword!'),
      role     => 'admin',
    },
    'puppet_bot' => {
      password => Sensitive('SecureBotPassword123!'),
      role     => 'user',
    },
  },

  access_rules => {
    'bot_write_alerts' => {
      user       => 'puppet_bot',
      topic      => 'server-alerts',
      permission => 'write-only',
    },
    'public_status' => {
      user       => 'everyone',
      topic      => 'status',
      permission => 'read-only',
    },
  },

  # Approach 1: Declarative tokens in server.yml (format: tk_ + 29 lowercase alphanumeric chars).
  # The user must be provisioned in auth_users too, not in "users".
  auth_users => {
    'puppet_bot' => {
      password_hash => Sensitive('<output of: ntfy user hash>'),
      role          => 'user',
    },
  },
  auth_tokens => {
    'puppet_bot' => {
      token => Sensitive('tk_a1b2c3d4e5f6g7h8i9j0k1l2m3n4o'),
      label => 'Puppet and Backup Notifications',
    },
  },

  # Approach 2: Dynamically generated tokens in SQLite DB via CLI
  tokens => {
    'cli_monitoring_token' => {
      user    => 'puppet_bot',
      label   => 'Monitoring Script',
      expires => '90d',
    },
  },
}
```

---

## Upgrades

Pin the installed version in Hiera and raise it when you are ready:

```yaml
ntfy::package_ensure: '2.41.0'
```

A weekly GitHub Action compares the latest ntfy release with `package_version` in `params.pp` and opens an issue with the upstream changes to review.

---

## Tiers

```puppet
class { 'ntfy':
  tiers => {
    'pro' => {
      display_name               => 'Pro',
      message_limit              => 10000,
      message_expiry_duration    => '24h',
      attachment_file_size_limit => '100M',
    },
  },
  users => {
    'alice' => { password => Sensitive('change-me'), tier => 'pro' },
  },
}
```

The hash key is the tier code. Unset limits are left as they are; `tier => '-'` removes a user's tier.

---

## HTTPS Reverse Proxy Options

Choose **one** of the following reverse proxy classes depending on your frontend web server. Make sure `behind_proxy => true` is set on the main `ntfy` class.

### Apache2 (`ntfy::proxy_apache`)

Configures Apache2 with a permanent `301` redirect from HTTP to HTTPS, WebSocket tunneling, and unbuffered SSE streaming using your existing SSL/TLS certificates:

```puppet
class { 'ntfy::proxy_apache':
  domain   => 'ntfy.yourdomain.com',
  upstream => '127.0.0.1:2586',
  ssl_cert => '/etc/ssl/certs/ntfy.yourdomain.com.crt',
  ssl_key  => '/etc/ssl/private/ntfy.yourdomain.com.key',
  # ssl_chain => '/etc/ssl/certs/ca-chain.crt', # Optional on Apache >= 2.4.8 if using a fullchain file
}
```

### Nginx (`ntfy::proxy_nginx`)

Configures Nginx with WebSocket upgrade headers and disabled proxy buffering. Supports either automated Let's Encrypt certificates via Certbot (`use_certbot => true`) or your own existing SSL/TLS certificates (`use_certbot => false`):

```puppet
# Option A: Automated Let's Encrypt certificate via Certbot (certonly; Puppet owns the site file)
class { 'ntfy::proxy_nginx':
  domain      => 'ntfy.yourdomain.com',
  upstream    => '127.0.0.1:2586',
  use_certbot => true,
  email       => 'admin@yourdomain.com',
}

# Option B: Custom existing SSL/TLS certificates (without Certbot)
class { 'ntfy::proxy_nginx':
  domain      => 'ntfy.yourdomain.com',
  upstream    => '127.0.0.1:2586',
  use_certbot => false,
  ssl_cert    => '/etc/ssl/certs/ntfy.yourdomain.com.crt',
  ssl_key     => '/etc/ssl/private/ntfy.yourdomain.com.key',
}
```

### Caddy (`ntfy::proxy_caddy`)

Installs Caddy from the official repository and configures automatic HTTPS certificate provisioning and renewal:

```puppet
class { 'ntfy::proxy_caddy':
  domain   => 'ntfy.yourdomain.com',
  upstream => '127.0.0.1:2586',
  email    => 'admin@yourdomain.com',
}
```

---

## Puppet Report Processor (Automated Failure Alerts)

This module includes a Ruby report processor (`lib/puppet/reports/ntfy.rb`) that sends push notifications whenever a Puppet agent run finishes with a `failed` status.

1. **Configure `/etc/puppetlabs/puppet/ntfy.yaml`** on your Puppet Server using the `ntfy::report_processor` class:

```puppet
class { 'ntfy::report_processor':
  server_url => 'https://ntfy.yourdomain.com',
  topic      => 'puppet-alerts',
  token      => Sensitive('tk_a1b2c3d4e5f6g7h8i9j0k1l2m3n4o'),
  statuses   => ['failed'],
}
```

2. **Enable the report processor** in `/etc/puppetlabs/puppet/puppet.conf` under the `[main]` or `[server]` section and reload `puppetserver`:

```ini
[server]
reports = store, ntfy
```

---

## Hiera Configuration

Example node configuration in Hiera YAML (compatible with `hiera-eyaml`):

```yaml
---
classes:
  - ntfy
  - ntfy::proxy_apache

ntfy::base_url: 'https://ntfy.yourdomain.com'
ntfy::listen_http: '127.0.0.1:2586'
ntfy::behind_proxy: true
ntfy::auth_default_access: 'deny-all'

ntfy::users:
  admin:
    password: 'SuperSecureAdminPassword!'
    role: 'admin'
  puppet_bot:
    password: 'SecureBotPassword123!'
    role: 'user'

ntfy::access_rules:
  bot_write_alerts:
    user: 'puppet_bot'
    topic: 'server-alerts'
    permission: 'write-only'

ntfy::proxy_apache::domain: 'ntfy.yourdomain.com'
ntfy::proxy_apache::ssl_cert: '/etc/ssl/certs/ntfy.yourdomain.com.crt'
ntfy::proxy_apache::ssl_key: '/etc/ssl/private/ntfy.yourdomain.com.key'
```

---

## Development, Testing & Release

### Running Tests Locally

GitHub Actions runs these checks on every push and pull request. Use Ruby 2.5 or 2.6 for Puppet 5.5:

```bash
bundle install
bundle exec rake validate
bundle exec rake lint
bundle exec rake spec
```

To execute tests on development machine, use `podman` to spawn a container:

```bash
podman run --rm -v "$PWD":/module:Z -v ntfy-gems:/usr/local/bundle -w /module docker.io/library/ruby:2.5-buster bash -c 'bundle install && bundle exec rake test'
```

### Automated Puppet Forge Release

Pushing a version tag matching `v*` triggers `.github/workflows/release.yml`, which validates the module, verifies that the Git tag matches `metadata.json`, builds the `.tar.gz` package, publishes it to **Puppet Forge**, and creates a **GitHub Release**.

1. Create an API key in your [Puppet Forge Account Settings](https://forge.puppet.com/).
2. Add it to your GitHub repository under **Settings -> Secrets and variables -> Actions** as `PUPPET_FORGE_API_KEY`.
3. Update `"version"` in `metadata.json` and `CHANGELOG.md`, commit, and push a matching Git tag:

```bash
git tag -a v1.1.0 -m "Release v1.1.0"
git push origin v1.1.0
```

---

## Parameter Reference

Passwords, tokens and keys accept `Sensitive` values. This keeps them out of logs and reports, not out of the compiled catalog.

Every parameter is documented with `@param` in the manifests. Generate the HTML or Markdown reference with [puppet-strings](https://github.com/puppetlabs/puppet-strings):

```bash
puppet strings generate --format markdown --out REFERENCE.md
```

Even better, to generate `REFERENCE.md`, spawn a container (as it installs gems):

```bash
podman run --rm -v "$PWD":/module:Z -w /module docker.io/library/ruby:3.2-bookworm bin/reference.sh
```

Server options left unset are omitted from `server.yml`; see the [ntfy configuration reference](https://ntfy.sh/docs/config/) for their defaults and formats.

## For the lazy developer:

Just:

```bash
make
```

will execute tests and generate `REFERENCE.md`.