# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Manages topic ACL rules in ntfy
#
# @param user
#   ntfy user name.
# @param topic
#   Target topic.
# @param ensure
#   Whether the object must exist.
# @param permission
#   Access level.
# @param os_user
#   System user running ntfy.
# @param ntfy_command
#   Path of the ntfy CLI.
define ntfy::access (
  String                                                $user,
  String                                                $topic,
  Enum['present', 'absent']                             $ensure       = 'present',
  Enum['read-write', 'read-only', 'write-only', 'deny'] $permission   = 'read-write',
  String                                                $os_user      = $ntfy::params::os_user,
  String                                                $ntfy_command = $ntfy::params::ntfy_command,
) {
  require ntfy::params
  require ntfy::service

  if $ensure == 'present' {
    exec { "ntfy_access_${user}_${topic}":
      command => "${ntfy_command} access '${user}' '${topic}' '${permission}'",
      user    => $os_user,
      unless  => "${ntfy_command} user list | /bin/grep -qE '^user ${user} .*${topic}: ${permission}'",
    }
  } else {
    exec { "ntfy_revoke_${user}_${topic}":
      command => "${ntfy_command} access --reset '${user}' '${topic}'",
      user    => $os_user,
      onlyif  => "${ntfy_command} user list | /bin/grep -qE '^user ${user} .*${topic}:'",
    }
  }
}
