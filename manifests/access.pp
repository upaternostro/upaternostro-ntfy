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

  # "ntfy access <user>" prints only that user's rules, one per line
  $list = "${ntfy_command} access '${user}' 2>&1"

  if $ensure == 'present' {
    $label = $permission ? {
      'deny'  => 'no',
      default => $permission,
    }
    $line = "- ${label} access to topic ${topic}"

    exec { "ntfy_access_${user}_${topic}":
      command => "${ntfy_command} access '${user}' '${topic}' '${permission}'",
      user    => $os_user,
      unless  => "${list} | /bin/grep -qxF -e '${line}' -e '${line} (server config)'",
    }
  } else {
    $pattern = regsubst($topic, '\*', '\\*', 'G')

    exec { "ntfy_revoke_${user}_${topic}":
      command => "${ntfy_command} access --reset '${user}' '${topic}'",
      user    => $os_user,
      onlyif  => "${list} | /bin/grep -qE -e '^- .* access to topic ${pattern}( \\(server config\\))?$'",
    }
  }

  Ntfy::User <| title == $user |> -> Ntfy::Access[$title]
}
