# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Manages a user in the ntfy SQLite database
#
# @param ensure
#   Whether the object must exist.
# @param password
#   Password, required when creating; later changes are not applied.
# @param role
#   User role. Changed on existing users too; promoting to admin drops their ACLs.
# @param tier
#   Tier code to assign, "-" to remove it; unmanaged if undef.
# @param os_user
#   System user running ntfy.
# @param ntfy_command
#   Path of the ntfy CLI.
define ntfy::user (
  Enum['present', 'absent']                   $ensure       = 'present',
  Optional[Sensitive[String]]                 $password     = undef,
  Enum['user', 'admin']                       $role         = 'user',
  Optional[Pattern[/\A([-_A-Za-z0-9]+|-)\z/]] $tier         = undef,
  String                                      $os_user      = $ntfy::params::os_user,
  String                                      $ntfy_command = $ntfy::params::ntfy_command,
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
      onlyif  => "${ntfy_command} user list | /bin/grep -q '^user ${title} '",
    }
  }

  if $ensure == 'present' {
    exec { "ntfy_user_role_${title}":
      command  => "${ntfy_command} user change-role '${title}' '${role}'",
      provider => shell,
      user     => $os_user,
      unless   => "${ntfy_command} access '${title}' 2>&1 | /usr/bin/head -n1 | /bin/grep -qF '(role: ${role}, '",
      require  => Exec["ntfy_create_user_${title}"],
    }
  }

  if $ensure == 'present' and $tier != undef {
    # ntfy lists the tier name, not its code: look the name up first
    $name_of = "${ntfy_command} tier list | /bin/sed -n '/^tier ${tier} (id: /,/^- Name: /s/^- Name: //p'"
    $wanted = $tier ? {
      '-'     => 'none',
      default => "\$(${name_of})",
    }
    $header = "${ntfy_command} access '${title}' 2>&1 | /usr/bin/head -n1"

    exec { "ntfy_user_tier_${title}":
      command  => "${ntfy_command} user change-tier '${title}' '${tier}'",
      provider => shell,
      user     => $os_user,
      unless   => "n=\"${wanted}\"; ${header} | /bin/grep -qF -e \"tier: \$n)\" -e \"tier: \$n, \"",
      require  => Exec["ntfy_create_user_${title}"],
    }

    Ntfy::Tier <| title == $tier |> -> Ntfy::User[$title]
  }
}
