$ErrorActionPreference = "Stop"

$ProjectRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$BuildRoot = Join-Path $ProjectRoot "build"
$TempRoot = Join-Path $BuildRoot "package_tmp"

function Package-Lambda {
    param(
        [string]$Name,
        [string]$SourceDir
    )

    $PackageDir = Join-Path $TempRoot $Name
    $ZipPath = Join-Path $BuildRoot "$Name.zip"
    $HandlerPath = Join-Path $SourceDir "lambda_function.py"

    if (-not (Test-Path $HandlerPath)) {
        throw "Missing handler file: $HandlerPath"
    }

    if (Test-Path $PackageDir) {
        Remove-Item -LiteralPath $PackageDir -Recurse -Force
    }
    New-Item -ItemType Directory -Force $PackageDir | Out-Null

    Copy-Item -LiteralPath $HandlerPath -Destination (Join-Path $PackageDir "lambda_function.py")

    if (Test-Path $ZipPath) {
        Remove-Item -LiteralPath $ZipPath -Force
    }

    Push-Location $PackageDir
    try {
        Compress-Archive -Path * -DestinationPath $ZipPath -Force
    }
    finally {
        Pop-Location
    }

    Write-Host "Created $ZipPath"
}

New-Item -ItemType Directory -Force $BuildRoot | Out-Null
New-Item -ItemType Directory -Force $TempRoot | Out-Null

Package-Lambda -Name "producer" -SourceDir (Join-Path $ProjectRoot "lambda/producer")
Package-Lambda -Name "alert_consumer" -SourceDir (Join-Path $ProjectRoot "lambda/alert_consumer")

Remove-Item -LiteralPath $TempRoot -Recurse -Force

Write-Host "Lambda packages completed."
