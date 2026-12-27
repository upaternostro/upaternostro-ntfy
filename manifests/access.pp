# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Manages topic ACL rules in ntfy
define ntfy::access (
  String                                                $user,
  String                                                $topic,
  Enum['present', 'absent']                             $ensure       = 'present',
  Enum['read-write', 'read-only', 'write-only', 'deny'] $permission   = 'read-write',
  String                                                $user         = $ntfy::params::user,
  String                                                $ntfy_command = $ntfy::params::ntfy_command,
) inherits ntfy::params {
  require ntfy::service

  if $ensure == 'present' {
    exec { "ntfy_access_${user}_${topic}":
      command => "${ntfy_command} access '${user}' '${topic}' '${permission}'",
      user    => $user,
      unless  => "${ntfy_command} user list | /bin/grep -qE '^user ${user} .*${topic}: ${permission}'",
    }
  } else {
    exec { "ntfy_revoke_${user}_${topic}":
      command => "${ntfy_command} access --reset '${user}' '${topic}'",
      user    => $user,
      onlyif  => "${ntfy_command} user list | /bin/grep -qE '^user ${user} .*${topic}:'",
    }
  }
}
