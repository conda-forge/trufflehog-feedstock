#!/usr/bin/env bash
set -euxo pipefail

export CGO_ENABLED=0
export GOTOOLCHAIN=local

go build -v -trimpath -o "${PREFIX}/bin/trufflehog" \
    -ldflags="-s -w -X github.com/trufflesecurity/trufflehog/v3/pkg/version.BuildVersion=${PKG_VERSION}" .

# trufflehog itself is AGPL (flagged as "forbidden"); xi2/xz is public domain, and
# goprotostellar v1.0.2 and go-localereader v0.0.1 ship no LICENSE file, so
# go-licenses can't classify them. Their licenses are added explicitly below.
go-licenses save . --save_path=library_licenses \
    --ignore github.com/trufflesecurity/trufflehog/v3 \
    --ignore github.com/xi2/xz \
    --ignore github.com/couchbase/goprotostellar \
    --ignore github.com/mattn/go-localereader

mkdir -p library_licenses/github.com/xi2/xz \
    library_licenses/github.com/couchbase/goprotostellar \
    library_licenses/github.com/mattn/go-localereader
cp "$(go list -m -f '{{.Dir}}' github.com/xi2/xz)/LICENSE" library_licenses/github.com/xi2/xz/
cp goprotostellar-LICENSE library_licenses/github.com/couchbase/goprotostellar/LICENSE
cp go-localereader-LICENSE library_licenses/github.com/mattn/go-localereader/LICENSE
