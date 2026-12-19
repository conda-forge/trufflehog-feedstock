#!/usr/bin/env bash
set -euxo pipefail

cd "${SRC_DIR}"

rm -rf "${SRC_DIR}/library_licenses"
mkdir -p "${SRC_DIR}/library_licenses"

go build \
    -trimpath \
    -ldflags "${GO_LDFLAGS}" \
    -o "${PREFIX}/bin/${PKG_NAME}" \
    .

go-licenses save . \
    --save_path "${SRC_DIR}/library_licenses" \
    --force \
    --ignore github.com/trufflesecurity/trufflehog/v3 \
    --ignore github.com/couchbase/goprotostellar/genproto \
    --ignore github.com/xi2/xz \
    --ignore github.com/mattn/go-localereader

# go-licenses can't classify these, so ship their licenses explicitly:
# xi2/xz is public domain; goprotostellar and go-localereader have no LICENSE
# in the tagged versions used (pinned copies come in as extra sources).
LIC="${SRC_DIR}/library_licenses/github.com"
mkdir -p "${LIC}/xi2/xz" "${LIC}/couchbase/goprotostellar" "${LIC}/mattn/go-localereader"
cp "$(go list -m -f '{{.Dir}}' github.com/xi2/xz)/LICENSE" "${LIC}/xi2/xz/LICENSE"
cp "${SRC_DIR}/goprotostellar-LICENSE" "${LIC}/couchbase/goprotostellar/LICENSE"
cp "${SRC_DIR}/go-localereader-LICENSE" "${LIC}/mattn/go-localereader/LICENSE"
