# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Default values for the module based on OS/version
class ntfy::params {
  case $facts['os']['family'] {
    'Debian': {
      # init.pp parameters (also used in config.pp)
      $attachment_cache_dir = '/var/cache/ntfy/attachments'
      # install.pp parameters
      $keyrings_dir         = '/etc/apt/keyrings'
      $keyrings_file        = "${keyrings_dir}/ntfy.gpg"
      $keyring_source       = 'https://archive.ntfy.sh/apt/keyring.gpg'
      $apt_list_file        = '/etc/apt/sources.list.d/ntfy.list'
      $apt_update_command   = '/usr/bin/apt-get update'
      $package_name         = 'ntfy'
      $package_ensure       = 'installed'
      # config.pp parameters
      $cache_dir            = '/var/cache/ntfy'
      $lib_dir              = '/var/lib/ntfy'
      $os_user              = 'ntfy'
      $os_group             = 'ntfy'
      $config_file          = '/etc/ntfy/server.yml'
      $root_user            = 'root'
      $package_version      = '2.41.0'
      # service.pp parameters
      $service_name         = 'ntfy'
      $service_ensure       = 'running'
      $service_enable       = true
      # user.pp, access.pp and token.pp parameters (also use $os_user above)
      $ntfy_command         = '/usr/bin/ntfy'
    }
    default: {
      fail("OS ${facts['os']['family']} not supported.")
    }
  }
}
