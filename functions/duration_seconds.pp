# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Converts an ntfy duration ("12h") to seconds
#
# @param duration
#   Number followed by s, m, h or d.
#
# @return The duration in seconds.
function ntfy::duration_seconds(Pattern[/\A\d+[smhd]\z/] $duration) >> Integer {
  $factor = $duration ? {
    /s\z/   => 1,
    /m\z/   => 60,
    /h\z/   => 3600,
    default => 86400,
  }
  Integer(regsubst($duration, '[smhd]\z', ''), 10) * $factor
}
