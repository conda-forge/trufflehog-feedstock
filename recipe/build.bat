@echo off
setlocal

cd /d "%SRC_DIR%"

if exist "%SRC_DIR%\library_licenses" rmdir /s /q "%SRC_DIR%\library_licenses"
mkdir "%SRC_DIR%\library_licenses"

if not exist "%LIBRARY_BIN%" mkdir "%LIBRARY_BIN%"

call go build -trimpath -ldflags "%GO_LDFLAGS%" -o "%LIBRARY_BIN%\trufflehog.exe" .
if errorlevel 1 exit /b 1

call go-licenses save . --save_path "%SRC_DIR%\library_licenses" --force --ignore github.com/trufflesecurity/trufflehog/v3 --ignore github.com/couchbase/goprotostellar/genproto --ignore github.com/xi2/xz --ignore github.com/mattn/go-localereader
if errorlevel 1 exit /b 1

rem go-licenses can't classify these, so ship their licenses explicitly:
rem xi2/xz is public domain; goprotostellar and go-localereader have no LICENSE
rem in the tagged versions used (pinned copies come in as extra sources).
set "LIC=%SRC_DIR%\library_licenses\github.com"
for /f "delims=" %%i in ('go list -m -f "{{.Dir}}" github.com/xi2/xz') do set "XZ_DIR=%%i"
if not defined XZ_DIR exit /b 1
mkdir "%LIC%\xi2\xz" "%LIC%\couchbase\goprotostellar" "%LIC%\mattn\go-localereader"
copy /y "%XZ_DIR%\LICENSE" "%LIC%\xi2\xz\LICENSE"
if errorlevel 1 exit /b 1
copy /y "%SRC_DIR%\goprotostellar-LICENSE" "%LIC%\couchbase\goprotostellar\LICENSE"
if errorlevel 1 exit /b 1
copy /y "%SRC_DIR%\go-localereader-LICENSE" "%LIC%\mattn\go-localereader\LICENSE"
if errorlevel 1 exit /b 1
