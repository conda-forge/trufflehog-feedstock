@echo on
set CGO_ENABLED=0
set GOTOOLCHAIN=local

go build -v -trimpath -o "%LIBRARY_BIN%\trufflehog.exe" -ldflags="-s -w -X github.com/trufflesecurity/trufflehog/v3/pkg/version.BuildVersion=%PKG_VERSION%" .
if errorlevel 1 exit 1

rem See build.sh for why these modules are ignored and added by hand.
go-licenses save . --save_path=library_licenses --ignore github.com/trufflesecurity/trufflehog/v3 --ignore github.com/xi2/xz --ignore github.com/couchbase/goprotostellar --ignore github.com/mattn/go-localereader
if errorlevel 1 exit 1

for /f "delims=" %%i in ('go list -m -f "{{.Dir}}" github.com/xi2/xz') do set XZ_DIR=%%i
mkdir library_licenses\github.com\xi2\xz
copy "%XZ_DIR%\LICENSE" library_licenses\github.com\xi2\xz\
if errorlevel 1 exit 1
mkdir library_licenses\github.com\couchbase\goprotostellar
copy goprotostellar-LICENSE library_licenses\github.com\couchbase\goprotostellar\LICENSE
if errorlevel 1 exit 1
mkdir library_licenses\github.com\mattn\go-localereader
copy go-localereader-LICENSE library_licenses\github.com\mattn\go-localereader\LICENSE
if errorlevel 1 exit 1
