param(
    [Parameter(Mandatory)][ValidateSet('super_admin', 'teacher')][string]$TargetType,
    [Parameter(Mandatory)][guid]$TargetId,
    [uri]$ApiBase = 'http://localhost:5000'
)

# USER RUN ONLY. Existing admin API owns RBAC, password verification, CAS,
# governance, audit and session invalidation. Never creates an admin membership.
$ErrorActionPreference = 'Stop'
if ($ApiBase.Scheme -ne 'https' -and $ApiBase.Host -notin @('localhost', '127.0.0.1', '::1')) {
    throw 'Use HTTPS except for the existing local development API.'
}
$requiredPermissions = @('week5.read', 'week5.requests.manage', 'week5.confirmations.manage',
    'week5.assignments.manage', 'week5.chairmen.manage', 'week5.delete')
$secureToken = Read-Host 'Existing authorized Admin JWT (not printed)' -AsSecureString
$securePassword = $null
$tokenPointer = [IntPtr]::Zero
$passwordPointer = [IntPtr]::Zero
$headers = @{}
$body = $null
try {
    $tokenPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureToken)
    $headers.Authorization = 'Bearer ' + [Runtime.InteropServices.Marshal]::PtrToStringBSTR($tokenPointer)
    $base = $ApiBase.AbsoluteUri.TrimEnd('/') + '/api/admin'
    $me = Invoke-RestMethod -Uri "$base/me" -Headers $headers
    $target = Invoke-RestMethod -Uri "$base/accounts/$TargetType/$TargetId" -Headers $headers
    if (-not $target.data.active -or ($TargetType -eq 'teacher' -and (-not $target.data.admin_grant_id -or -not $target.data.admin_enabled))) {
        throw 'Target must be an active existing Super Admin or active Teacher Admin membership.'
    }
    if ($me.data.actor_type -eq $TargetType -and $me.data.id -eq $TargetId.ToString()) {
        throw 'Existing policy forbids changing your own permissions. Use a different authorized administrator.'
    }
    if (-not $target.version -or $null -eq $target.data.permissions) { throw 'Missing current permission/version contract.' }
    $catalogue = Invoke-RestMethod -Uri "$base/permissions" -Headers $headers
    foreach ($key in $requiredPermissions) {
        if ($key -notin $catalogue.permissions.PSObject.Properties.Name) { throw 'Deploy the Week 5 permission catalogue first.' }
    }
    $mergedPermissions = @(@($target.data.permissions) + $requiredPermissions | Sort-Object -Unique)
    if (@($requiredPermissions | Where-Object { $_ -notin $target.data.permissions }).Count -eq 0) {
        Write-Output 'All six Week 5 permissions already present. No mutation performed.'
        return
    }
    $securePassword = Read-Host 'Current password of the acting administrator (not printed)' -AsSecureString
    $passwordPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
    $body = @{ confirmed = $true; password = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($passwordPointer); permissions = $mergedPermissions } | ConvertTo-Json -Depth 4 -Compress
    $headers['If-Match'] = $target.version
    $null = Invoke-RestMethod -Uri "$base/accounts/$TargetType/$TargetId/permissions" -Method Put -Headers $headers -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($body))
    Write-Output 'Permission API completed. Target must sign in again; verify effective permissions through the existing UI.'
} catch {
    # Do not print HTTP objects or request payloads containing credentials.
    throw 'Week 5 permission activation stopped. No retry performed; review target, actor permissions and current account version in the existing Admin UI.'
} finally {
    $headers.Clear(); $body = $null
    if ($tokenPointer -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($tokenPointer) }
    if ($passwordPointer -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($passwordPointer) }
    $secureToken.Dispose(); if ($securePassword) { $securePassword.Dispose() }
}
