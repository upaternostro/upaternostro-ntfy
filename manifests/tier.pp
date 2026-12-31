# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Manages an ntfy tier. The title is the tier code.
#
# Parameters left undef are not managed: ntfy applies its default at creation.
# A tier still assigned to users cannot be removed. ntfy may need a restart
# before changed limits apply to every visitor.
#
# @param ensure
#   Whether the tier must exist.
# @param display_name
#   Tier name; must be unique, as ntfy lists users by tier name.
# @param message_limit
#   Daily message limit.
# @param message_expiry_duration
#   How long messages are kept, e.g. 12h.
# @param email_limit
#   Daily email limit.
# @param call_limit
#   Daily phone call limit.
# @param reservation_limit
#   Number of reservable topics.
# @param attachment_file_size_limit
#   Maximum size of one attachment, e.g. 15M.
# @param attachment_total_size_limit
#   Attachment storage per user.
# @param attachment_expiry_duration
#   How long attachments are kept.
# @param attachment_bandwidth_limit
#   Daily attachment bandwidth.
# @param stripe_monthly_price_id
#   Stripe monthly price; requires the yearly one.
# @param stripe_yearly_price_id
#   Stripe yearly price; requires the monthly one.
# @param os_user
#   System user running the CLI.
# @param ntfy_command
#   Path of the ntfy CLI.
define ntfy::tier (
  Enum['present', 'absent']               $ensure                      = 'present',
  Pattern[/\A[^'\n]+\z/]                  $display_name                = $title,
  Optional[Integer[0]]                    $message_limit               = undef,
  Optional[Pattern[/\A\d+[smhd]\z/]]      $message_expiry_duration     = undef,
  Optional[Integer[0]]                    $email_limit                 = undef,
  Optional[Integer[0]]                    $call_limit                  = undef,
  Optional[Integer[0]]                    $reservation_limit           = undef,
  Optional[Pattern[/\A\d+[KMG]?\z/]]      $attachment_file_size_limit  = undef,
  Optional[Pattern[/\A\d+[KMG]?\z/]]      $attachment_total_size_limit = undef,
  Optional[Pattern[/\A\d+[smhd]\z/]]      $attachment_expiry_duration  = undef,
  Optional[Pattern[/\A\d+[KMG]?\z/]]      $attachment_bandwidth_limit  = undef,
  Optional[Pattern[/\A[A-Za-z0-9_]+\z/]]  $stripe_monthly_price_id     = undef,
  Optional[Pattern[/\A[A-Za-z0-9_]+\z/]]  $stripe_yearly_price_id      = undef,
  String                                  $os_user                     = $ntfy::params::os_user,
  String                                  $ntfy_command                = $ntfy::params::ntfy_command,
) {
  require ntfy::params
  require ntfy::service

  if $title !~ /\A[-_A-Za-z0-9]+\z/ {
    fail("ntfy::tier['${title}']: invalid tier code")
  }

  # Prints the "ntfy tier list" block of this tier
  $show = "${ntfy_command} tier list | /bin/sed -n '/^tier ${title} (id: /,/^tier /p'"

  if $ensure == 'absent' {
    exec { "ntfy_remove_tier_${title}":
      command  => "${ntfy_command} tier remove '${title}'",
      provider => shell,
      user     => $os_user,
      onlyif   => "${show} | /bin/grep -q .",
    }
  } else {
    if ($stripe_monthly_price_id == undef) != ($stripe_yearly_price_id == undef) {
      fail("ntfy::tier['${title}']: set both Stripe price IDs or neither")
    }

    # [option, value, expected line of "tier list"]
    $settings = [
      ['name', $display_name, "- Name: ${display_name}"],
      ['message-limit', $message_limit, "- Message limit: ${message_limit}"],
      ['message-expiry-duration', $message_expiry_duration, $message_expiry_duration ? {
        undef   => undef,
        default => "(${ntfy::duration_seconds($message_expiry_duration)} seconds)",
      }],
      ['email-limit', $email_limit, "- Email limit: ${email_limit}"],
      ['call-limit', $call_limit, "- Phone call limit: ${call_limit}"],
      ['reservation-limit', $reservation_limit, "- Reservation limit: ${reservation_limit}"],
      ['attachment-file-size-limit', $attachment_file_size_limit, $attachment_file_size_limit ? {
        undef   => undef,
        default => "- Attachment file size limit: ${ntfy::size_human($attachment_file_size_limit)}",
      }],
      ['attachment-total-size-limit', $attachment_total_size_limit, $attachment_total_size_limit ? {
        undef   => undef,
        default => "- Attachment total size limit: ${ntfy::size_human($attachment_total_size_limit)}",
      }],
      ['attachment-expiry-duration', $attachment_expiry_duration, $attachment_expiry_duration ? {
        undef   => undef,
        default => "(${ntfy::duration_seconds($attachment_expiry_duration)} seconds)",
      }],
      ['attachment-bandwidth-limit', $attachment_bandwidth_limit, $attachment_bandwidth_limit ? {
        undef   => undef,
        default => "- Attachment daily bandwidth limit: ${ntfy::size_human($attachment_bandwidth_limit)}",
      }],
      ['stripe-monthly-price-id', $stripe_monthly_price_id,
        "- Stripe prices (monthly/yearly): ${stripe_monthly_price_id} / ${stripe_yearly_price_id}"],
      ['stripe-yearly-price-id', $stripe_yearly_price_id,
        "- Stripe prices (monthly/yearly): ${stripe_monthly_price_id} / ${stripe_yearly_price_id}"],
    ].filter |$s| { $s[1] =~ NotUndef }

    $flags = $settings.map |$s| { "--${s[0]}='${s[1]}'" }.join(' ')

    # Durations are printed twice on the same line: match only the seconds
    $checks = $settings.map |$s| {
      $line_match = $s[2] ? {
        /\A\(/  => $s[0] ? {
          'message-expiry-duration' => "^- Message expiry duration: .*\\${s[2][0, -2]}\\)$",
          default                   => "^- Attachment expiry duration: .*\\${s[2][0, -2]}\\)$",
        },
        default => undef,
      }
      $line_match ? {
        undef   => "printf '%s\\n' \"\$t\" | /bin/grep -qxF -e '${s[2]}'",
        default => "printf '%s\\n' \"\$t\" | /bin/grep -qE -e '${line_match}'",
      }
    }.join(' && ')

    exec { "ntfy_create_tier_${title}":
      command  => "${ntfy_command} tier add ${flags} '${title}'",
      provider => shell,
      user     => $os_user,
      unless   => "${show} | /bin/grep -q .",
    }
    -> exec { "ntfy_change_tier_${title}":
      command  => "${ntfy_command} tier change ${flags} '${title}'",
      provider => shell,
      user     => $os_user,
      unless   => "t=\$(${show}); ${checks}",
    }
  }
}
