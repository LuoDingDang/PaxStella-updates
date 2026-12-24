param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^\d+(\.\d+){1,3}$')]
    [string]$Version,

    [string]$Notes = "",

    [string]$SourceDir = ""
)

$ErrorActionPreference = "Stop"
$repoRoot = $PSScriptRoot

if (-not $SourceDir) {
    $SourceDir = Join-Path $repoRoot "..\..\work\Neptune"
}
$SourceDir = (Resolve-Path -LiteralPath $SourceDir).Path

if ($SourceDir -match '(?i)\\Desktop\\Neptune$') {
    throw "拒绝修改桌面原始源码目录；请使用工作区中的源码副本。"
}

$project = Join-Path $SourceDir "PaxStella1111D.vcxproj"
$versionHeader = Join-Path $SourceDir "recovered\application_owner\paxstella_version.hpp"
if (-not (Test-Path -LiteralPath $project) -or -not (Test-Path -LiteralPath $versionHeader)) {
    throw "源码目录无效：$SourceDir"
}

$vswhere = "C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe"
if (-not (Test-Path -LiteralPath $vswhere)) {
    throw "找不到 vswhere.exe，请确认已安装 Visual Studio。"
}
$vsRoot = & $vswhere -latest -products * -property installationPath
$msbuild = Join-Path $vsRoot "MSBuild\Current\Bin\amd64\MSBuild.exe"
if (-not (Test-Path -LiteralPath $msbuild)) {
    throw "找不到 MSBuild：$msbuild"
}

$text = [IO.File]::ReadAllText($versionHeader, [Text.Encoding]::UTF8)
$pattern = '#define PAXSTELLA_CLIENT_VERSION L"\d+(?:\.\d+){1,3}"'
if ($text -notmatch $pattern) {
    throw "无法在版本头文件中找到 PAXSTELLA_CLIENT_VERSION。"
}
$text = [Text.RegularExpressions.Regex]::Replace(
    $text, $pattern, "#define PAXSTELLA_CLIENT_VERSION L`"$Version`""
)
[IO.File]::WriteAllText($versionHeader, $text, [Text.UTF8Encoding]::new($false))

& $msbuild $project /t:Build /p:Configuration=Release /p:Platform=x64 /m /v:minimal /nologo
if ($LASTEXITCODE -ne 0) {
    throw "编译失败，退出码 $LASTEXITCODE"
}

$built = Join-Path $SourceDir "bin\x64\Release\PaxStella.exe"
$dist = Join-Path $repoRoot "dist"
New-Item -ItemType Directory -Path $dist -Force | Out-Null
$asset = Join-Path $dist "PaxStella.exe"
Copy-Item -LiteralPath $built -Destination $asset -Force

$python = "C:\Program Files\Python314\python.exe"
if (-not (Test-Path -LiteralPath $python)) {
    $python = "python"
}
if (-not $Notes) {
    $Notes = "PaxStella v$Version"
}

Push-Location $repoRoot
try {
    & $python "tools\publish.py" `
        --version $Version `
        --files $asset `
        --notes $Notes `
        --push-manifest
    if ($LASTEXITCODE -ne 0) {
        throw "发布失败，退出码 $LASTEXITCODE"
    }
}
finally {
    Pop-Location
}
