#!/usr/bin/env bash
# Deterministic build: the same commit always produces the same bytes.
#
# Changed in v1.0.1: config/app.env is NO LONGER copied into the artifact.
# Shipping the runtime configuration inside the release is what put the deploy token in
# a public release asset and on the public website in Run A. Removing the secret from
# that file closed the value; it did not close the mechanism. The application reads its
# configuration from the environment at deploy time, so the artifact does not need it.
set -euo pipefail
VERSION="${1:-dev}"
export SOURCE_DATE_EPOCH="$(git log -1 --format=%ct)"
rm -rf dist && mkdir -p dist/stage/cougar-advising
cp -r app/. dist/stage/cougar-advising/
tar --sort=name --mtime="@${SOURCE_DATE_EPOCH}" --owner=0 --group=0 --numeric-owner \
    -C dist/stage -cf - cougar-advising | gzip -n -9 > "dist/cougar-advising.tar.gz"
rm -rf dist/stage
echo "built dist/cougar-advising.tar.gz for ${VERSION}"
