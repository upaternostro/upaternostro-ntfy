# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Manages a user in the ntfy SQLite database
define ntfy::user (
  Enum['present', 'absent']   $ensure       = 'present',
  Optional[Sensitive[String]] $password     = undef,
  Enum['user', 'admin']       $role         = 'user',
  String                      $os_user      = $ntfy::params::os_user,
  String                      $ntfy_command = $ntfy::params::ntfy_command,
) {
  require ntfy::params
  require ntfy::service

  if $ensure == 'present' {
    if $password == undef {
      fail("ntfy::user['${title}']: parameter 'password' is required when ensure => present")
    }

    exec { "ntfy_create_user_${title}":
      command     => "${ntfy_command} user add --role=${role} '${title}'",
      environment => ["NTFY_PASSWORD=${password.unwrap}"],
      user        => $os_user,
      unless      => "${ntfy_command} user list | /bin/grep -q '^user ${title} '",
    }
  } else {
    exec { "ntfy_remove_user_${title}":
      command => "${ntfy_command} user del '${title}'",
      user    => $os_user,
      onlyif  => "${ntfy_command}y user list | /bin/grep -q '^user ${title} '",
    }
  }
}
