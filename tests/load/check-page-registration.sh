#!/bin/sh
# Run from the repository root after building the current Composer image.
set -eu
compose() {
    "${COMPOSE:-podman-compose}" -f compose.yaml --profile load "$@"
}
compose up -d composer
for run in 1 2 3; do
    echo "Page registration run $run of 3"
    compose run --rm --no-deps test-load run --quiet /scripts/page-registration.js
done
