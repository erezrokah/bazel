# Temporary benchmark for the split_test() change. Not meant for upstream.
param([Parameter(Mandatory)][ValidateSet('split', 'baseline')][string]$Variant)
$ErrorActionPreference = 'Stop'

$targets = @(
  '//src/test/py/bazel:launcher_test'
  '//src/test/py/bazel:runfiles_test'
  '//src/test/py/bazel:bazel_windows_cpp_test'
  '//src/test/py/bazel:bazel_module_test'
  '//src/test/py/bazel:bazel_yanked_versions_test'
  '//src/test/shell/bazel:bazel_windows_example_test'
  '//src/test/shell/bazel:python_version_test'
)
$flags = @('--config=ci-windows', '--repository_cache=D:/b/rc', '--test_env=REPOSITORY_CACHE=D:/b/rc',
  '--test_env=TEST_INSTALL_BASE=D:/b/ib', '--keep_going')

Write-Host '--- :git: checkout'
if ($Variant -eq 'baseline') {
  git fetch -q origin bk-baseline
  git -c advice.detachedHead=false checkout -f FETCH_HEAD
  if ($LASTEXITCODE) { throw 'checkout failed' }
}
git log -1 --format='%H %s'

Write-Host '--- :windows: set up'
New-Item -ItemType Directory -Force D:\b, D:\out, C:\tools | Out-Null
& C:\msys64\usr\bin\pacman.exe -S --noconfirm --needed zip unzip patch diffutils gcc mingw-w64-x86_64-gcc
if ($LASTEXITCODE) { throw 'pacman failed' }
# Bazel CI keeps msys64 at C:\tools\msys64 and some nested actions hard-code that path.
if (-not (Test-Path C:\tools\msys64)) { New-Item -ItemType Junction -Path C:\tools\msys64 -Target C:\msys64 | Out-Null }
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -property installationPath
$env:BAZEL_VC = "$vs\VC"
$env:BAZEL_SH = 'C:\tools\msys64\usr\bin\bash.exe'
$env:JAVA_HOME = $env:JAVA_HOME_21_X64
# msys64 must come before Git for Windows: mixing the two MSYS runtimes drops the environment.
$env:PATH = "C:\tools\msys64\usr\bin;$env:PATH"
Get-Command bash, python, bazelisk | Format-Table Name, Source
"cpus: $((Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors)"

function Invoke-Bazel([string]$Log, [string[]]$BazelArgs) {
  $start = Get-Date
  bazelisk --output_user_root=D:/o @BazelArgs 2>&1 | Tee-Object -FilePath $Log | Out-Host
  $rc = $LASTEXITCODE
  return @{ rc = $rc; seconds = [int]((Get-Date) - $start).TotalSeconds }
}

Write-Host '--- :bazel: build'
$build = Invoke-Bazel D:\out\build.log (@('build') + $flags + @('--build_tests_only', '--profile=D:/out/build.profile.gz') + $targets)
if ($build.rc) { throw "build failed: $($build.rc)" }

Write-Host '--- :bazel: test'
$test = Invoke-Bazel D:\out\test.log (@('test') + $flags + @('--test_output=errors', '--test_summary=detailed',
  '--test_timeout=3600', '--profile=D:/out/test.profile.gz', '--build_event_json_file=D:/out/test_bep.json') + $targets)

Write-Host '--- :bar_chart: results'
$lines = Select-String -Path D:\out\test.log -Pattern '^//\S+\s+(PASSED|FAILED|FLAKY|TIMEOUT|NO STATUS)\b.*' |
  ForEach-Object { $_.Line.Trim() }
$cases = Select-String -Path D:\out\test.log -Pattern '^Test cases: .*' | ForEach-Object { $_.Line }
$md = @("**$Variant** ($(git rev-parse --short HEAD)): build $($build.seconds)s, test $($test.seconds)s, test exit $($test.rc)", '',
  '```') + $lines + $cases + @('```')
$md -join "`n" | Tee-Object -FilePath D:\out\summary.md | Out-Host
$md -join "`n" | buildkite-agent annotate --context $Variant --style info

Get-ChildItem D:\o\*\execroot\_main\bazel-out\*\testlogs -Directory -ErrorAction SilentlyContinue | ForEach-Object {
  $root = $_.FullName
  Get-ChildItem -LiteralPath $root -Recurse -File -Include test.xml, test.log | ForEach-Object {
    $dst = Join-Path D:\out\testlogs $_.FullName.Substring($root.Length).TrimStart('\')
    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    Copy-Item -LiteralPath $_.FullName $dst
  }
}
Push-Location D:\out
buildkite-agent artifact upload '**/*'
Pop-Location
exit $test.rc
