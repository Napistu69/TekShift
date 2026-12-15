<#
TekShift Windows build: the same steps as .github/workflows/build-windows.yml, for running on your own PC.

Run from the project folder in PowerShell:
    powershell -ExecutionPolicy Bypass -File build_windows.ps1
Options:
    -SkipTests     build without running the tests (faster; not what CI does)
    -Python <cmd>  Python 3.12 to use: a full path to python.exe, or a launcher command (default "py -3.12")

Downloads (all pinned or checksum-checked):
    * Python packages from PyPI into .venv-build\ (PySide6-Essentials, Pillow, PyInstaller, pytest)
    * the LGPL ffmpeg, pinned BtbN build, SHA-256 checked (~83 MB)   -> vendor\ffmpeg\
Makes: dist\TekShift\TekShift.exe (with LICENSE and NOTICE beside it), and in release\ the Windows Installer
(TekShift-<version>-win64-setup.exe), the portable zip (TekShift-<version>-win64-portable.zip) and SHA256SUMS.txt.
The installer needs Inno Setup 6 (free, open source); -SkipInstaller makes only the zip. Touches nothing outside this folder except pip's download cache. It refuses to run inside
C:\TekTribe or a Proton Drive folder, so a build never writes into your release or synced folders.
#>
param(
    [switch]$SkipTests,
    [switch]$SkipInstaller,
    [string]$Python = "py -3.12"
)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
$here = (Get-Location).Path
if ($here -like "C:\TekTribe*" -or $here -match "Proton ?Drive") {
    throw "Build from a working copy, not from $here (C:\TekTribe and Proton Drive are never written to by a build)."
}
function Step($t) { Write-Host "`n== $t ==" -ForegroundColor DarkYellow }
function Run($cmd) {
    # Windows PowerShell 5.1 treats any stderr text as an error under Stop; judge by the exit code instead.
    Write-Host "> $cmd"
    $prev = $ErrorActionPreference; $ErrorActionPreference = "Continue"
    try { Invoke-Expression $cmd } finally { $ErrorActionPreference = $prev }
    if ($LASTEXITCODE -ne 0) { throw "Failed (exit $LASTEXITCODE): $cmd" }
}
function PythonCmd($spec) {
    if (Test-Path -LiteralPath $spec) { return "& '$((Resolve-Path -LiteralPath $spec).Path)'" }
    return $spec
}

Step "1/7  Python virtual environment (.venv-build)"
if (!(Test-Path .venv-build\Scripts\python.exe)) { Run "$(PythonCmd $Python) -m venv .venv-build" }
$ver = & .venv-build\Scripts\python.exe -c "import sys; print('%d.%d' % sys.version_info[:2])"
if ($ver -ne "3.12") { throw "Need Python 3.12 (found $ver). Delete .venv-build and run again with -Python <path to python 3.12>." }
$py = (Resolve-Path .venv-build\Scripts\python.exe).Path
Run "& '$py' -m pip install --upgrade pip"
Run "& '$py' -m pip install -r requirements-build.txt"
$mut = & $py -c "import importlib.util; print(bool(importlib.util.find_spec('mutagen')))"
if ($mut -ne "False") { throw "mutagen (GPL) is installed in .venv-build; TekShift must not ship it. Delete .venv-build." }

Step "2/7  Pinned LGPL ffmpeg (SHA-256 checked)"
if (!(Test-Path vendor\ffmpeg\bin\ffmpeg.exe)) { Run "& '$py' tools\fetch_ffmpeg.py" }
else { Get-Content vendor\ffmpeg\SOURCE.txt }

if (-not $SkipTests) {
    Step "3/7  Tests (offscreen, real conversions with the bundled ffmpeg)"
    $env:QT_QPA_PLATFORM = "offscreen"
    $env:TEKSHIFT_TEST_FFMPEG = (Resolve-Path vendor\ffmpeg\bin\ffmpeg.exe).Path
    Run "& '$py' -m pytest -q"
    Remove-Item Env:QT_QPA_PLATFORM, Env:TEKSHIFT_TEST_FFMPEG
} else { Step "3/7  Tests skipped (-SkipTests)" }

Step "4/7  PyInstaller one-folder build"
Run "& '$py' -m PyInstaller tekshift.spec --noconfirm"

Step "5/7  Check and smoke-test the built program"
$app = "dist\TekShift"
if (!(Test-Path "$app\_internal\ffmpeg\bin\ffmpeg.exe")) { throw "ffmpeg not bundled" }
if (Get-ChildItem -Recurse $app -Filter "mutagen*") { throw "mutagen (GPL) must not be bundled" }
foreach ($f in "opengl32sw.dll", "qtuiotouchplugin.dll", "Qt6Network.dll") {
    if (Get-ChildItem -Recurse $app -Filter $f) { throw "$f should have been left out" }
}
Copy-Item LICENSE, NOTICE $app -Force
$p = Start-Process -FilePath "$app\TekShift.exe" -ArgumentList "--diagnose", "$env:TEMP\tekshift-diagnose.json" -Wait -PassThru
if ($p.ExitCode -ne 0) { throw "Self-check failed (exit $($p.ExitCode)); see $env:TEMP\tekshift-diagnose.json" }
Write-Host "Self-check passed"

Step "6/7  Installer, portable zip and SHA256SUMS.txt"
$v = (& $py -c "from tekshift import APP_VERSION; print(APP_VERSION)").Trim()
& "$PSScriptRoot\packaging\make_release.ps1" -AppDir $app -Version $v -OutDir release -SkipInstaller:$SkipInstaller

Step "7/7  Done"
Write-Host "`nDone: release\  (installer, portable zip, SHA256SUMS.txt)" -ForegroundColor Green
