# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Manages directories and configuration file for ntfy
class ntfy::config (
  String  $cache_dir            = $ntfy::params::cache_dir,
  String  $attachment_cache_dir = $ntfy::params::attachment_cache_dir,
  String  $lib_dir              = $ntfy::params::lib_dir,
  String  $user                 = $ntfy::params::user,
  String  $group                = $ntfy::params::group,
  String  $config_file          = $ntfy::params::config_file,
  String  $root_user            = $ntfy::params::root_user,
  String  $package_version      = $ntfy::params::package_version,
) inherits ntfy::params {
  file { ["${cache_dir}", "${attachment_cache_dir}", "${lib_dir}"]:
    ensure => directory,
    owner  => $user,
    group  => $group,
    mode   => '0750',
  }

  file { "${config_file}":
    ensure  => file,
    owner   => $root_user,
    group   => $group,
    mode    => '0640',
    content => epp("ntfy/server_${package_version}.yml.epp"),
  }
}
