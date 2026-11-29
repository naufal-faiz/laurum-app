# The CLI sets a token budget but does not wire the GoTrue IP header.
$ErrorActionPreference = 'Stop'
$name = 'supabase_auth_laurum-staging'
$network = 'supabase_network_laurum-staging'
$backup = $name + '-previous'
$original = (docker inspect $name | Out-String | ConvertFrom-Json)[0]
if ($LASTEXITCODE -ne 0 -or $original.HostConfig.NetworkMode -ne $network -or
    $original.HostConfig.PortBindings.psobject.Properties.Name -or $original.Mounts.Count) {
    throw 'Expected an unpublished, stateless staging Auth container'
}
if ($original.State.Running -and
    $original.Config.Env -contains "GOTRUE_SECURITY_CAPTCHA_SECRET=$env:LAURUM_STAGING_TURNSTILE_TEST_SECRET" -and
    $original.Config.Env -contains 'GOTRUE_RATE_LIMIT_HEADER=X-Real-IP' -and
    ($original.Config.Env | Where-Object { $_ -like 'GOTRUE_URI_ALLOW_LIST=*laurum-staging-beta://auth-callback*' })) { return }

$variables = @{}
$options = @('run', '-d', '--pull', 'never', '--name', $name,
    '--network', $network, '--network-alias', 'auth',
    '--health-cmd', $original.Config.Healthcheck.Test[1])
try {
    foreach ($setting in $original.Config.Env) {
        $key, $value = $setting -split '=', 2
        if ($key -notmatch '^(GOTRUE_.*|API_EXTERNAL_URL)$' -or $key -eq 'GOTRUE_RATE_LIMIT_HEADER') {
            continue
        }
        if ($key -in @('GOTRUE_SITE_URL', 'GOTRUE_URI_ALLOW_LIST')) {
            $value = $value.Replace('laurum://auth-callback', 'laurum-staging://auth-callback')
        }
        if ($key -eq 'GOTRUE_URI_ALLOW_LIST' -and $value -notmatch 'laurum-staging-beta://auth-callback') {
            $value += ',laurum-staging-beta://auth-callback'
        }
        if ($key -eq 'GOTRUE_SECURITY_CAPTCHA_SECRET' -and $env:LAURUM_STAGING_TURNSTILE_TEST_SECRET) {
            $value = $env:LAURUM_STAGING_TURNSTILE_TEST_SECRET
        }
        $variables[$key] = [Environment]::GetEnvironmentVariable($key, 'Process')
        [Environment]::SetEnvironmentVariable($key, $value, 'Process')
        $options += @('--env', $key)
    }
    foreach ($label in $original.Config.Labels.psobject.Properties) {
        $options += @('--label', "$($label.Name)=$($label.Value)")
    }
    $options += @('--env', 'GOTRUE_RATE_LIMIT_HEADER=X-Real-IP', $original.Config.Image)
    if ($original.State.Running) {
        docker stop $name | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'Could not stop staging Auth' }
    }
    docker rename $name $backup
    if ($LASTEXITCODE -ne 0) {
        docker start $name | Out-Null
        throw 'Could not prepare the staging rollback container'
    }
    try {
        docker @options | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'Could not replace staging Auth' }
        for ($i = 0; $i -lt 40; $i++) {
            $health = docker inspect --format '{{.State.Health.Status}}' $name
            if ($health -eq 'healthy') { break }
            Start-Sleep -Seconds 2
        }
        if ($health -ne 'healthy') { throw 'Replacement staging Auth is unhealthy' }
    } catch {
        docker rm -f $name 2>$null | Out-Null
        docker rename $backup $name
        docker start $name | Out-Null
        throw
    }
    docker rm $backup | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Could not clean up the old staging container' }
    'Staging Auth uses the IP supplied by Kong'
} finally {
    foreach ($key in $variables.Keys) {
        [Environment]::SetEnvironmentVariable($key, $variables[$key], 'Process')
    }
}
