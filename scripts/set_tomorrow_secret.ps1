param(
    [string]$InfraDir = "infra"
)

$ErrorActionPreference = "Stop"

function Read-DotEnvFile {
    param([string]$Path)

    $Values = @{}
    if (-not (Test-Path $Path)) {
        return $Values
    }

    foreach ($Line in Get-Content -LiteralPath $Path) {
        $Trimmed = $Line.Trim()
        if ($Trimmed -eq "" -or $Trimmed.StartsWith("#")) {
            continue
        }

        $Parts = $Trimmed.Split("=", 2)
        if ($Parts.Count -eq 2) {
            $Values[$Parts[0].Trim()] = $Parts[1].Trim().Trim('"').Trim("'")
        }
    }

    return $Values
}

$ProjectRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$EnvValues = Read-DotEnvFile (Join-Path $ProjectRoot ".env")
$SecretValues = Read-DotEnvFile (Join-Path $ProjectRoot ".secrets")

$AwsProfile = $EnvValues["AWS_PROFILE"]
if (-not $AwsProfile) {
    $AwsProfile = "dev"
}

if ($AwsProfile -ne "dev") {
    throw "Refusing to write secret with AWS_PROFILE=$AwsProfile. Expected AWS_PROFILE=dev."
}

$AwsRegion = $EnvValues["AWS_REGION"]
if (-not $AwsRegion) {
    $AwsRegion = "us-east-1"
}

$TomorrowApiKey = $SecretValues["TOMORROW_API_KEY"]
if (-not $TomorrowApiKey) {
    throw "TOMORROW_API_KEY was not found in .secrets."
}

$InfraPath = Resolve-Path (Join-Path $ProjectRoot $InfraDir)
$SecretName = (& terraform -chdir="$InfraPath" output -raw tomorrow_secret_name).Trim()
if (-not $SecretName) {
    throw "Terraform output tomorrow_secret_name is empty. Run terraform apply first."
}

& aws secretsmanager put-secret-value `
    --profile $AwsProfile `
    --region $AwsRegion `
    --secret-id $SecretName `
    --secret-string $TomorrowApiKey `
    | Out-Null

Write-Host "Tomorrow.io secret value was stored in Secrets Manager."
Write-Host "Secret name: $SecretName"
