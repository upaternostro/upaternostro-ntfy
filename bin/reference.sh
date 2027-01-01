#!/usr/bin/env bash
# Generates the parameter reference. Used both by hand and by CI: the pinned
# versions keep the output identical. Run it from the module root, in a
# throwaway container (Ruby 3.2), because it installs gems.
#
# Usage: bin/reference.sh [output file, default REFERENCE.md]
set -euo pipefail

gem install --no-document puppet -v 8.10.0
gem install --no-document rgen -v 0.10.2
gem install --no-document yard -v 0.9.45
gem install --no-document puppet-strings -v 5.1.0

puppet strings generate --format markdown --out "${1:-REFERENCE.md}"
