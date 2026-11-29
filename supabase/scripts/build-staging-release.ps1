param(
    [Parameter(Mandatory)][uri]$TurnstileUrl,
    [switch]$UseLaurumCloud,
    [switch]$UseRegularPackage
)

$ErrorActionPreference = 'Stop'
if ($TurnstileUrl.Scheme -ne 'https' -or $TurnstileUrl.UserInfo) {
    throw 'An HTTPS Turnstile page is required'
}
if ($UseRegularPackage -and !$UseLaurumCloud) {
    throw 'The regular package requires Laurum One cloud'
}
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$stage = Join-Path $env:TEMP 'laurum-auth-staging'
New-Item -ItemType Directory -Force $stage | Out-Null
$runtime = @{
    AUTH_CALLBACK_SCHEME = 'laurum-staging-beta'
    AUTH_TURNSTILE_URL = $TurnstileUrl.AbsoluteUri
}
if ($UseLaurumCloud) {
    foreach ($line in Get-Content -LiteralPath (Join-Path $repo '.env.local')) {
        if ($line -match '^\s*(SUPABASE_URL|SUPABASE_PUBLISHABLE_KEY|GOOGLE_WEB_CLIENT_ID)\s*=\s*["'']?([A-Za-z0-9._:/-]+)') {
            $runtime[$Matches[1]] = $Matches[2]
        }
    }
    $publicKey = $runtime.SUPABASE_PUBLISHABLE_KEY
    $isPublicKey = $publicKey -match '^sb_publishable_[A-Za-z0-9_-]+$'
    if (!$isPublicKey -and $publicKey -match '^[\w-]+\.([\w-]+)\.[\w-]+$') {
        $claims = $Matches[1].Replace('-', '+').Replace('_', '/')
        $claims += '=' * ((4 - $claims.Length % 4) % 4)
        $jwt = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($claims)) | ConvertFrom-Json
        $isPublicKey = $jwt.role -ceq 'anon' -and $jwt.ref -ceq 'iczxtytiomlrpngitdlf'
    }
    if ($runtime.SUPABASE_URL -cne 'https://iczxtytiomlrpngitdlf.supabase.co' -or !$isPublicKey) {
        throw 'Expected the Laurum One cloud URL and a public client key'
    }
    if ($UseRegularPackage) {
        $runtime.AUTH_CALLBACK_SCHEME = 'laurum'
        if ($runtime.GOOGLE_WEB_CLIENT_ID -notmatch '^[0-9]+-[A-Za-z0-9_-]+\.apps\.googleusercontent\.com$') {
            throw 'Expected a Google Web OAuth client ID for the regular package'
        }
    } else {
        $runtime.Remove('GOOGLE_WEB_CLIENT_ID')
    }
} else {
    $ca = Join-Path $stage 'tls/ca.pem'
    $env:LAURUM_STAGING_HOOK_SECRET = 'v1,whsec_' + (Get-Content (Join-Path $stage '.hook-key') -Raw).Trim()
    $env:LAURUM_STAGING_TURNSTILE_TEST_SECRET = '1x0000000000000000000000000000000AA'
    $cli = Join-Path $repo 'supabase/node_modules/.bin/supabase.cmd'
    $status = (& $cli --workdir $stage status -o json 2>$null | Out-String) | ConvertFrom-Json
    if ($status.API_URL -ne 'http://127.0.0.1:55321' -or !$status.ANON_KEY) { throw 'Staging is unavailable' }
    $runtime.SUPABASE_URL = 'https://127.0.0.1:55331'
    $runtime.SUPABASE_PUBLISHABLE_KEY = $status.ANON_KEY
    $runtime.AUTH_STAGING_CA = [Convert]::ToBase64String([IO.File]::ReadAllBytes($ca))
}

if ($UseRegularPackage) {
    $defines = Join-Path $stage 'flutter-laurum-defines.json'
    $runtime | ConvertTo-Json | Set-Content $defines -Encoding utf8NoBOM
    Push-Location $repo
    try {
        $env:LAURUM_STAGING_APK = '0'
        flutter build apk --release --no-pub --target-platform android-arm64 --dart-define-from-file=$defines
        if ($LASTEXITCODE -ne 0) { throw 'Laurum release build failed' }
        Copy-Item -LiteralPath 'build/app/outputs/flutter-apk/app-release.apk' `
            -Destination (Join-Path $stage 'laurum-unified-release.apk')
    } finally {
        Pop-Location
        Remove-Item Env:LAURUM_STAGING_APK -ErrorAction SilentlyContinue
    }
    return
}

$signing = Join-Path $env:LOCALAPPDATA 'Laurum/StagingSigning'
New-Item -ItemType Directory -Force $signing | Out-Null
$store = Join-Path $signing 'laurum-staging.p12'
$passwordFile = Join-Path $signing 'password.dpapi'
if ((Test-Path $store) -ne (Test-Path $passwordFile)) {
    throw 'Staging signing files are incomplete. Recover the original pair.'
}
if (!(Test-Path $store)) {
    $pass = [Convert]::ToHexString([System.Security.Cryptography.RandomNumberGenerator]::GetBytes(24))
    $env:LAURUM_STAGING_KEY_PASSWORD = $pass
    try {
        keytool -genkeypair -alias laurum-staging -keyalg RSA -keysize 3072 -validity 3650 `
            -dname 'CN=Laurum Staging' -storetype PKCS12 -keystore $store `
            -storepass:env LAURUM_STAGING_KEY_PASSWORD -keypass:env LAURUM_STAGING_KEY_PASSWORD
        if ($LASTEXITCODE -ne 0) { throw 'Staging signing key generation failed' }
        ConvertTo-SecureString $pass -AsPlainText -Force |
            ConvertFrom-SecureString | Set-Content $passwordFile -Encoding ascii
    } finally {
        Remove-Item Env:LAURUM_STAGING_KEY_PASSWORD -ErrorAction SilentlyContinue
    }
}
$defines = Join-Path $stage 'flutter-release-defines.json'
$runtime | ConvertTo-Json | Set-Content $defines -Encoding utf8NoBOM

$secret = Get-Content $passwordFile | ConvertTo-SecureString
$env:LAURUM_STAGING_KEY_PASSWORD = [Net.NetworkCredential]::new('', $secret).Password
$env:LAURUM_STAGING_APK = '1'
$env:LAURUM_STAGING_KEYSTORE = $store
Push-Location $repo
try {
    flutter build apk --release --no-pub --target-platform android-arm64 --dart-define-from-file=$defines
    if ($LASTEXITCODE -ne 0) { throw 'Staging release build failed' }
    $apkName = if ($UseLaurumCloud) { 'laurum-cloud-beta.apk' } else { 'laurum-staging-release.apk' }
    Copy-Item -LiteralPath 'build/app/outputs/flutter-apk/app-release.apk' -Destination (Join-Path $stage $apkName)
} finally {
    Pop-Location
    Remove-Item Env:LAURUM_STAGING_KEY_PASSWORD,Env:LAURUM_STAGING_APK,Env:LAURUM_STAGING_KEYSTORE `
        -ErrorAction SilentlyContinue
}
