# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Creates or removes an API access token via the ntfy CLI
#
# @param user
#   ntfy user name.
# @param ensure
#   Whether the object must exist.
# @param label
#   Token label, used to identify it.
# @param expires
#   Token lifetime, e.g. 90d.
# @param os_user
#   System user running ntfy.
# @param ntfy_command
#   Path of the ntfy CLI.
define ntfy::token (
  String                    $user,
  Enum['present', 'absent'] $ensure       = 'present',
  String                    $label        = $title,
  Optional[String]          $expires      = undef,
  String                    $os_user      = $ntfy::params::os_user,
  String                    $ntfy_command = $ntfy::params::ntfy_command,
) {
  require ntfy::params
  require ntfy::service

  if $ensure == 'present' {
    $expires_flag = $expires ? {
      undef   => '',
      default => "--expires='${expires}'",
    }

    exec { "ntfy_create_token_${user}_${label}":
      command => "${ntfy_command} token add ${expires_flag} --label='${label}' '${user}'",
      user    => $os_user,
      unless  => "${ntfy_command} token list '${user}' | /bin/grep -qF '(${label})'",
    }
  } else {
    exec { "ntfy_remove_token_${user}_${label}":
      command  => "${ntfy_command} token list '${user}' | /bin/grep -F '(${label})' | /usr/bin/awk '{print \$2}' | /usr/bin/xargs -r -n1 ${ntfy_command} token remove '${user}'",
      provider => shell,
      user     => $os_user,
      onlyif   => "${ntfy_command} token list '${user}' | /bin/grep -qF '(${label})'",
    }
  }

  Ntfy::User <| title == $user |> -> Ntfy::Token[$title]
}
