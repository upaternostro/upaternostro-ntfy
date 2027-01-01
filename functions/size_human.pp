# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Formats an ntfy size ("15M") the way "ntfy tier list" prints it ("15.0 MB")
#
# @param size
#   Number with an optional K, M or G suffix.
#
# @return The formatted size.
function ntfy::size_human(Pattern[/\A\d+[KMG]?\z/] $size) >> String {
  $factor = $size ? {
    /K\z/   => 1024,
    /M\z/   => 1048576,
    /G\z/   => 1073741824,
    default => 1,
  }
  $bytes = Integer(regsubst($size, '[KMG]\z', ''), 10) * $factor

  if $bytes >= 1073741824 {
    sprintf('%.1f GB', $bytes / 1073741824.0)
  } elsif $bytes >= 1048576 {
    sprintf('%.1f MB', $bytes / 1048576.0)
  } elsif $bytes >= 1024 {
    sprintf('%.1f KB', $bytes / 1024.0)
  } else {
    "${bytes} bytes"
  }
}
