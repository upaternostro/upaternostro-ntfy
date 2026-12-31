# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Manages the ntfy systemd service
#
# @param service_name
#   Name of the systemd service.
# @param service_ensure
#   Desired service state.
# @param service_enable
#   Whether the service starts at boot.
class ntfy::service (
  String  $service_name   = $ntfy::params::service_name,
  String  $service_ensure = $ntfy::params::service_ensure,
  Boolean $service_enable = $ntfy::params::service_enable,
) inherits ntfy::params {
  service { "${service_name}":
    ensure => $service_ensure,
    enable => $service_enable,
  }
}
