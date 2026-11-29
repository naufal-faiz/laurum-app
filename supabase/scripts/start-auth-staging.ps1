# Local fixture stack. Run in a private development network.
param([switch]$UseRealTurnstile, [switch]$UseGmailBudgetAlerts)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$supabase = Join-Path $repo 'supabase'
$cli = Join-Path $supabase 'node_modules/.bin/supabase.cmd'
$stage = Join-Path $env:TEMP 'laurum-auth-staging'
$target = Join-Path $stage 'supabase'
$captchaSecret = '1x0000000000000000000000000000000AA'
if ($UseRealTurnstile) {
    $secretFile = Join-Path $repo '.env.staging.turnstile'
    $entry = Select-String -LiteralPath $secretFile -Pattern '^\s*LAURUM_STAGING_TURNSTILE_SECRET\s*=' |
        Select-Object -First 1
    if (!$entry) { throw 'Missing staging Turnstile secret' }
    $captchaSecret = ($entry.Line -split '=', 2)[1].Trim().Trim('"', "'")
    if ($captchaSecret -notmatch '^0x[A-Za-z0-9_-]+$') { throw 'Invalid staging Turnstile secret format' }
}
New-Item -ItemType Directory -Force $target | Out-Null
Copy-Item -LiteralPath (Join-Path $supabase 'migrations') -Destination $target -Recurse -Force
Copy-Item -LiteralPath (Join-Path $supabase 'templates') -Destination $target -Recurse -Force

$config = (Get-Content (Join-Path $supabase 'config.toml') -Raw).
    Replace('laurum-local', 'laurum-staging').Replace('5432', '5532')
$config = $config -replace '(?m)^health_timeout = "[^"]+"', 'health_timeout = "5m"'
$config = $config.Replace('laurum://auth-callback', 'laurum-staging://auth-callback')
$config = $config.Replace('["laurum-staging://auth-callback"]',
    '["laurum-staging://auth-callback", "laurum-staging-beta://auth-callback"]')
$config = $config -replace '(?m)(^\[db.seed\]\r?\n(?:#[^\r\n]*\r?\n)*)enabled = true', '$1enabled = false'
$config = $config -replace '(?m)^(token_refresh|sign_in_sign_ups|token_verifications) = \d+', '$1 = 15'
$config = $config -replace '(?ms)^# \[auth.captcha\].*?^# secret = ""', @'
[auth.captcha]
enabled = true
provider = "turnstile"
secret = "env(LAURUM_STAGING_TURNSTILE_TEST_SECRET)"
'@
$config = $config -replace '(?ms)^\[functions\..*\z', ''
$config += @'

[auth.hook.send_email]
enabled = true
uri = "http://host.docker.internal:55328/auth-email"
secrets = "env(LAURUM_STAGING_HOOK_SECRET)"
'@
$config | Set-Content (Join-Path $target 'config.toml') -Encoding utf8NoBOM

$keyFile = Join-Path $stage '.hook-key'
if (!(Test-Path $keyFile)) {
    [Convert]::ToBase64String([System.Security.Cryptography.RandomNumberGenerator]::GetBytes(32)) |
        Set-Content $keyFile -NoNewline
}
$env:LAURUM_STAGING_HOOK_KEY = (Get-Content $keyFile -Raw).Trim()
$env:LAURUM_STAGING_HOOK_SECRET = 'v1,whsec_' + $env:LAURUM_STAGING_HOOK_KEY
$env:LAURUM_STAGING_TURNSTILE_TEST_SECRET = $captchaSecret
& $cli --workdir $stage start -x studio,edge-runtime,realtime,imgproxy,postgres-meta,logflare,vector,supavisor -o json | Out-Null
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& (Join-Path $PSScriptRoot 'enable-auth-staging-rate-limit.ps1')
$status = (& $cli --workdir $stage status -o json 2>$null | Out-String) | ConvertFrom-Json
if ($status.API_URL -ne 'http://127.0.0.1:55321' -or !$status.SERVICE_ROLE_KEY) {
    throw 'The local staging API is unavailable'
}
$env:LAURUM_STAGING_SERVICE_KEY = $status.SERVICE_ROLE_KEY
$env:LAURUM_STAGING_ALERT_STATE_DIR = $stage
$env:LAURUM_STAGING_GMAIL_BUDGET_ALERTS = if ($UseGmailBudgetAlerts) { '1' } else { '0' }
$smtpConfig = Join-Path $repo '.env.staging.smtp'
if (Test-Path -LiteralPath $smtpConfig) {
    foreach ($line in Get-Content -LiteralPath $smtpConfig) {
        if ($line -match '^(LAURUM_STAGING_(?:GMAIL_USER|GMAIL_APP_PASSWORD|EMAIL_RECIPIENT|PUBLIC_API))=(.*)$') {
            [Environment]::SetEnvironmentVariable($Matches[1], $Matches[2].Trim(), 'Process')
        }
    }
}
node (Join-Path $PSScriptRoot 'staging-email-hook.mjs')
exit $LASTEXITCODE
