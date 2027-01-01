# Copyright Ugo Paternostro 2026. Licensed under the EUPL-1.2 or later.
# @summary Returns the plain value of a String that may be Sensitive
#
# @param value
#   Plain or Sensitive value.
#
# @return The plain value.
function ntfy::unwrap(Any $value) >> Any {
  $value ? {
    Sensitive => $value.unwrap,
    default   => $value,
  }
}
