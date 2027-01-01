all: test REFERENCE.md

test:
	podman run --rm -v "$$PWD":/module:Z -v ntfy-gems:/usr/local/bundle -w /module docker.io/library/ruby:2.5-buster bash -c 'bundle install && bundle exec rake test'

REFERENCE.md: .FORCE
	podman run --rm -v "$$PWD":/module:Z -w /module docker.io/library/ruby:3.2-bookworm bin/reference.sh

.FORCE: