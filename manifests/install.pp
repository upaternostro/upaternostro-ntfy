# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Configures the official APT repository and installs the ntfy package
#
# @param keyrings_dir
#   Directory holding APT keyrings.
# @param keyrings_file
#   Path of the ntfy APT keyring.
# @param keyring_source
#   URL of the ntfy APT signing key.
# @param apt_list_file
#   Path of the ntfy APT source list.
# @param apt_update_command
#   Command refreshing the APT index.
# @param package_name
#   Name of the ntfy package.
# @param package_ensure
#   "installed", "latest" or an exact version, which is also pinned in APT.
class ntfy::install (
  String  $keyrings_dir       = $ntfy::params::keyrings_dir,
  String  $keyrings_file      = $ntfy::params::keyrings_file,
  String  $keyring_source     = $ntfy::params::keyring_source,
  String  $apt_list_file      = $ntfy::params::apt_list_file,
  String  $apt_update_command = $ntfy::params::apt_update_command,
  String  $package_name       = $ntfy::params::package_name,
  String  $package_ensure     = $ntfy::params::package_ensure,
) {
  $arch = $facts['os']['architecture'] ? {
    'aarch64' => 'arm64',
    default   => 'amd64',
  }

  file { $keyrings_dir:
    ensure => directory,
    mode   => '0755',
  }

  file { $keyrings_file:
    ensure => file,
    source => $keyring_source,
    mode   => '0644',
  }

  file { $apt_list_file:
    ensure  => file,
    content => "deb [arch=${arch} signed-by=${keyrings_file}] https://archive.ntfy.sh/apt stable main\n",
    mode    => '0644',
    require => File[$keyrings_file],
    notify  => Exec['ntfy_apt_update'],
  }

  exec { 'ntfy_apt_update':
    command     => $apt_update_command,
    refreshonly => true,
  }

  # An APT pin keeps a manual "apt upgrade" from moving past the chosen version
  $pinned = !($package_ensure in ['installed', 'present', 'latest'])

  $pin_ensure = $pinned ? {
    true    => 'file',
    default => 'absent',
  }

  file { "/etc/apt/preferences.d/${package_name}":
    ensure  => $pin_ensure,
    content => "Package: ${package_name}\nPin: version ${package_ensure}\nPin-Priority: 1001\n",
    mode    => '0644',
    before  => Package[$package_name],
  }

  package { $package_name:
    ensure  => $package_ensure,
    require => [
      File[$apt_list_file],
      Exec['ntfy_apt_update'],
    ],
  }
}
