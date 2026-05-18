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
    throw "Refusing to create subscriptions with AWS_PROFILE=$AwsProfile. Expected AWS_PROFILE=dev."
}

$AwsRegion = $EnvValues["AWS_REGION"]
if (-not $AwsRegion) {
    $AwsRegion = "us-east-1"
}

$EmailsRaw = $SecretValues["SNS_ALERT_EMAILS"]
if (-not $EmailsRaw) {
    throw "SNS_ALERT_EMAILS was not found in .secrets. Use a comma-separated list."
}

$Emails = @($EmailsRaw.Split(",") | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })
if ($Emails.Count -eq 0) {
    throw "SNS_ALERT_EMAILS does not contain any email address."
}

$InfraPath = Resolve-Path (Join-Path $ProjectRoot $InfraDir)
$TopicArn = (& terraform -chdir="$InfraPath" output -raw sns_topic_arn).Trim()
if (-not $TopicArn) {
    throw "Terraform output sns_topic_arn is empty. Run terraform apply first."
}

foreach ($Email in $Emails) {
    & aws sns subscribe `
        --profile $AwsProfile `
        --region $AwsRegion `
        --topic-arn $TopicArn `
        --protocol email `
        --notification-endpoint $Email `
        | Out-Null

    Write-Host "Subscription requested for: $Email"
}

Write-Host "Confirm each SNS subscription from the email messages sent by AWS."
