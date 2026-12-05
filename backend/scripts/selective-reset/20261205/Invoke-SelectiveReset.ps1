# USER EXECUTION ONLY. Reconcile uses SELECT/locks; never replays Reset.
# Database COMMIT and filesystem receipt publication are separate operations.
param(
    [Parameter(Mandatory = $true)][ValidateSet('Inspect', 'Reset', 'Reconcile')][string]$Phase,
    [string]$ReviewedCatalogMd5, [string]$ManifestBaselineMd5, [string]$ReviewedManifestSha256,
    [string]$ExpectedStorageRoot = '/app/storage', [switch]$WritersStopped
)
$ErrorActionPreference = 'Stop'
$bundle = $PSScriptRoot
$backend = (Resolve-Path -LiteralPath (Join-Path $bundle '../../..')).Path
$project = (Resolve-Path -LiteralPath (Join-Path $backend '..')).Path
$privateDirectory = Join-Path $backend '.selective-reset-private'
$utf8 = New-Object Text.UTF8Encoding($false, $true)
$policyBase64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $bundle 'policy.json')))
$snapshot = [IO.File]::ReadAllText((Join-Path $bundle '00_snapshot.sql'), $utf8)
function Read-Phase([string]$name) {
    return [IO.File]::ReadAllText((Join-Path $bundle $name), $utf8).Replace('\ir 00_snapshot.sql', $snapshot)
}
function Hash-File([string]$file) { return (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant() }
function Assert-SafeDirectory {
    $directory = New-Object IO.DirectoryInfo($privateDirectory)
    while ($null -ne $directory) {
        if ($directory.Exists -and ($directory.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Unsafe receipt directory ancestor.' }
        $directory = $directory.Parent
    }
    if ((Test-Path -LiteralPath $privateDirectory) -and -not (Test-Path -LiteralPath $privateDirectory -PathType Container)) { throw 'Receipt directory is not a directory.' }
}
function Write-Exclusive([string]$name, [string]$text) {
    Assert-SafeDirectory
    $bytes = $utf8.GetBytes($text + "`n")
    $stream = New-Object IO.FileStream((Join-Path $privateDirectory $name), [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
    try { $stream.Write($bytes, 0, $bytes.Length); $stream.Flush($true) } finally { $stream.Dispose() }
}
function Read-Evidence([string]$name) {
    Assert-SafeDirectory
    $item = Get-Item -LiteralPath (Join-Path $privateDirectory $name) -Force
    if ($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Unsafe evidence file.' }
    return ([IO.File]::ReadAllText($item.FullName, $utf8) | ConvertFrom-Json)
}
function Quote-Argument([string]$value) {
    # Windows CreateProcess escaping; never invoke a shell.
    return '"' + [regex]::Replace([regex]::Replace($value, '(\\*)"', '$1$1\"'), '(\\+)$', '$1$1') + '"'
}
function Invoke-Docker([string[]]$arguments, [string]$inputText = '') {
    $info = New-Object Diagnostics.ProcessStartInfo
    $info.FileName = 'docker.exe'
    $info.Arguments = (($arguments | ForEach-Object { Quote-Argument $_ }) -join ' ')
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.RedirectStandardInput = $true
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    $info.StandardInputEncoding = $utf8
    $info.StandardOutputEncoding = $utf8
    $process = New-Object Diagnostics.Process
    $process.StartInfo = $info
    try {
        [void]$process.Start()
        $outputTask = $process.StandardOutput.ReadToEndAsync()
        $errorTask = $process.StandardError.ReadToEndAsync()
        if ($inputText) { $process.StandardInput.WriteLine($inputText) }
        $process.StandardInput.Close()
        $process.WaitForExit()
        return [pscustomobject]@{ Code = $process.ExitCode; Output = $outputTask.GetAwaiter().GetResult(); Error = $errorTask.GetAwaiter().GetResult() }
    } finally { $process.Dispose() }
}
function Invoke-Maintenance([string]$mode, [string]$intentHash) {
    # Pin the project to the user-verified fitm-intern_intern_storage volume/network.
    $arguments = @('compose', '--project-name', 'fitm-intern', '--project-directory', $project, '-f', (Join-Path $project 'docker-compose.yml'),
        'run', '--rm', '--no-deps', '--pull', 'never', '-T', '--entrypoint', 'node', 'backend',
        'scripts/selective-reset/20261205/storage.cjs', $mode, '--expected-root', $ExpectedStorageRoot,
        '--reviewed-manifest-sha256', $ReviewedManifestSha256, '--catalog-md5', $ReviewedCatalogMd5,
        '--baseline-md5', $ManifestBaselineMd5, '--intent-sha256', $intentHash, '--writers-stopped')
    $result = Invoke-Docker $arguments
    if ($result.Code -ne 0) {
        $safe = [regex]::Match($result.Error, '"code":"([A-Z0-9_]+)"').Groups[1].Value
        throw "Maintenance verification failed ($safe). Preserve evidence; storage cleanup is not authorized."
    }
    return $result.Output
}
function Publish-Receipt([string]$json) {
    # Flush a new staging file, then same-directory non-overwriting Windows Move.
    # Failed staging files remain as evidence. A second publication never replaces a receipt.
    $staging = 'receipt-publication-' + [guid]::NewGuid().ToString('N') + '.json'
    Write-Exclusive $staging $json
    Assert-SafeDirectory
    [IO.File]::Move((Join-Path $privateDirectory $staging), (Join-Path $privateDirectory 'reset-receipt.json'))
}
function Unique-Payload([string]$outputText, [string]$prefix) {
    $lines = @($outputText -split '\r?\n' | Where-Object { $_.StartsWith($prefix) })
    if ($lines.Count -ne 1) { throw 'No unique verification payload. Keep writers stopped; reconcile.' }
    return $lines[0].Substring($prefix.Length)
}
Assert-SafeDirectory
[void][IO.Directory]::CreateDirectory($privateDirectory)
Assert-SafeDirectory
$sqlStarted = $false; $sqlFinished = $false; $knownPsqlStop = $false; $commitAttempted = $false; $commitConfirmed = $false
$receiptVerified = $false; $intentCreated = $false
try {
    if ($Phase -ne 'Inspect') {
        if (-not $WritersStopped -or $ExpectedStorageRoot -cne '/app/storage') { throw 'Stop ALL writers and supply -WritersStopped with the verified /app/storage root.' }
        if ($ReviewedCatalogMd5 -cnotmatch '^[0-9a-f]{32}$' -or $ManifestBaselineMd5 -cnotmatch '^[0-9a-f]{32}$' -or $ReviewedManifestSha256 -cnotmatch '^[0-9a-f]{64}$') { throw 'Supply reviewed catalog MD5 and actual manifest baseline MD5 / SHA-256.' }
        $stopped = Invoke-Docker @('inspect', '--format', '{{.State.Running}}', 'intern_backend', 'intern_frontend', 'intern_nlp_service')
        $states = @($stopped.Output -split '\r?\n' | Where-Object { $_ -ne '' })
        if ($stopped.Code -ne 0 -or $states.Count -ne 3 -or @($states | Where-Object { $_ -cne 'false' }).Count -ne 0) { throw 'All three application containers must exist and be stopped. Keep PostgreSQL running.' }
        if ($Phase -eq 'Reset') {
            $evidence = @(Get-ChildItem -LiteralPath $privateDirectory -Force)
            if (@($evidence | Where-Object { $_.Name -ne 'preflight.json' }).Count -ne 0) { throw 'Completed or ambiguous reset evidence exists. Reconcile; never blindly rerun Reset.' }
            $hashes = [ordered]@{}
            foreach ($name in @('00_snapshot.sql', '01_preflight.sql', '02_selective_reset.sql', '03_postflight.sql', 'Invoke-SelectiveReset.ps1', 'policy.json', 'storage.cjs')) { $hashes[$name] = Hash-File (Join-Path $bundle $name) }
            $intent = [ordered]@{ version = 1; nonce = [guid]::NewGuid().ToString('N'); database = 'intern_system'; root = $ExpectedStorageRoot
                manifest_sha256 = $ReviewedManifestSha256; catalog_md5 = $ReviewedCatalogMd5; baseline_md5 = $ManifestBaselineMd5
                policy_sha256 = $hashes['policy.json']; bundle_hashes = $hashes }
            # Host exclusive write and fsync BEFORE destructive SQL.
            Write-Exclusive 'reset-intent.json' ($intent | ConvertTo-Json -Depth 12 -Compress)
            $intentCreated = $true
            $intentHash = Hash-File (Join-Path $privateDirectory 'reset-intent.json')
            $verification = Invoke-Maintenance 'verify-reset' $intentHash
            if ($verification -notmatch '(?m)^FITM_MAINTENANCE_READY\r?$') { throw 'Maintenance readiness marker missing.' }
        } else {
            if (Test-Path -LiteralPath (Join-Path $privateDirectory 'reset-receipt.json')) { throw 'Completed receipt exists. Preserve it; use storage dry-run instead of Reconcile.' }
            $intent = Read-Evidence 'reset-intent.json'
            if ($intent.manifest_sha256 -cne $ReviewedManifestSha256 -or $intent.catalog_md5 -cne $ReviewedCatalogMd5 -or $intent.baseline_md5 -cne $ManifestBaselineMd5) { throw 'Recovery hashes differ from durable intent.' }
            $intentHash = Hash-File (Join-Path $privateDirectory 'reset-intent.json')
        }
        # Read the actual maintenance-container write back through the Windows backend bind.
        $ready = Read-Evidence 'maintenance-ready.json'
        $readyHash = Hash-File (Join-Path $privateDirectory 'maintenance-ready.json')
        if ($ready.status -cne 'READY_FOR_SQL' -or $ready.intent_sha256 -cne $intentHash -or $ready.nonce -cne $intent.nonce -or $ready.manifest_sha256 -cne $ReviewedManifestSha256 -or
            $ready.catalog_md5 -cne $ReviewedCatalogMd5 -or $ready.baseline_md5 -cne $ManifestBaselineMd5 -or $ready.root -cne $ExpectedStorageRoot -or $ready.database -cne 'intern_system') { throw 'Host/maintenance evidence visibility or binding mismatch.' }
        if ($Phase -eq 'Reconcile') {
            $json = Unique-Payload (Invoke-Maintenance 'reconcile' $intentHash) 'FITM_RECOVERY_RECEIPT:'
            $recovered = $json | ConvertFrom-Json
            if ($recovered.status -cne 'COMMITTED_AND_POSTFLIGHT_VERIFIED' -or $recovered.intent_sha256 -cne $intentHash -or $recovered.readiness_sha256 -cne $readyHash) { throw 'Invalid recovery verification.' }
            $receiptVerified = $true
            Publish-Receipt $json
            Write-Output 'RECONCILED: exact database poststate verified; recovered receipt published. No reset SQL replayed. Run storage dry-run next.'
            return
        }
    }
    $sql = "\set ON_ERROR_STOP on`nSELECT set_config('fitm.reset_policy',convert_from(decode('$policyBase64','base64'),'UTF8'),false) AS policy_set`n\gset`n"
    $sql += Read-Phase '01_preflight.sql'
    if ($Phase -eq 'Reset') {
        $sql += "`n\set reset_manifest_verified true`n\set reviewed_catalog_md5 $ReviewedCatalogMd5`n\set manifest_baseline_md5 $ManifestBaselineMd5`n\set reviewed_manifest_sha256 $ReviewedManifestSha256`n"
        $sql += Read-Phase '02_selective_reset.sql'
        $sql += "`n" + (Read-Phase '03_postflight.sql')
    }
    $sqlStarted = $true
    $result = Invoke-Docker @('exec', '-i', 'intern_postgres', 'psql', '-X', '-w', '-U', 'postgres', '-d', 'intern_system', '-Atq', '-v', 'ON_ERROR_STOP=1') $sql
    $sqlFinished = $true
    # psql ON_ERROR_STOP / our explicit guards exit 3. Docker/socket/connection errors
    # are NOT evidence that a server transaction rolled back, even if markers are missing.
    $knownPsqlStop = $result.Code -eq 3
    $commitAttempted = $result.Output -match '(?m)^FITM_RESET_COMMIT_ATTEMPT\r?$'
    $commitConfirmed = $result.Output -match '(?m)^FITM_RESET_COMMIT_CONFIRMED\r?$'
    if ($result.Code -ne 0) {
        $safe = [regex]::Match($result.Error, '(?m)ERROR:\s+([A-Z][A-Z0-9_]{3,})').Groups[1].Value
        throw "SQL stopped (exit $($result.Code), guard $safe)."
    }
    if ($Phase -eq 'Inspect') {
        $json = Unique-Payload $result.Output 'FITM_PREFLIGHT:'
        $receipt = $json | ConvertFrom-Json
        Write-Exclusive 'preflight.json' $json
        Write-Output "Catalog MD5: $($receipt.catalog_md5) / Baseline MD5: $($receipt.baseline_md5)"
        foreach ($property in $receipt.counts.PSObject.Properties | Sort-Object Name) { Write-Output "$($property.Name): $($property.Value.count) / $($property.Value.action)" }
    } else {
        $receipt = (Unique-Payload $result.Output 'FITM_RESET_RECEIPT:') | ConvertFrom-Json
        if (-not $commitConfirmed -or $receipt.status -cne 'COMMITTED_AND_POSTFLIGHT_VERIFIED' -or $receipt.database -cne 'intern_system' -or
            $receipt.catalog_md5 -cne $ReviewedCatalogMd5 -or $receipt.baseline_md5 -cne $ManifestBaselineMd5 -or $receipt.manifest_sha256 -cne $ReviewedManifestSha256) { throw 'Invalid SQL COMMIT/postflight verification.' }
        $receipt | Add-Member -NotePropertyMembers @{ intent_sha256 = $intentHash; readiness_sha256 = $readyHash; cluster = $ready.cluster; root = $ExpectedStorageRoot; evidence = 'SQL_COMMIT_AND_POSTFLIGHT' }
        $receiptVerified = $true
        Publish-Receipt ($receipt | ConvertTo-Json -Depth 30 -Compress)
        Write-Output 'COMMIT_CONFIRMED: database postflight and receipt publication succeeded. Run storage dry-run next.'
    }
} catch {
    if ($Phase -eq 'Inspect') { throw }
    $status = if ($receiptVerified) { 'POSTSTATE_VERIFIED_RECEIPT_PUBLICATION_FAILED' }
        elseif ($commitConfirmed) { 'COMMIT_CONFIRMED_POSTFLIGHT_FAILED' }
        elseif ($commitAttempted -or ($sqlStarted -and (-not $sqlFinished -or -not $knownPsqlStop))) { 'COMMIT_UNCERTAIN' }
        elseif ($sqlStarted -and $knownPsqlStop) { 'SQL_STOPPED_BEFORE_COMMIT_TRANSACTION_ROLLED_BACK' }
        else { 'STOPPED_BEFORE_SQL' }
    if ($Phase -eq 'Reset' -and $intentCreated) {
        try { Write-Exclusive 'reset-outcome.json' (([ordered]@{ status = $status; commit_confirmed = $commitConfirmed; commit_attempted = $commitAttempted }) | ConvertTo-Json -Compress) }
        catch { Write-Warning 'Outcome persistence failed; preserve evidence and treat COMMIT as uncertain unless confirmed output exists.' }
    }
    Write-Warning "$status. Keep ALL writers stopped. Preserve evidence. Never rerun Reset blindly. Reconcile verifies exact database poststate without mutation; storage deletion requires a valid published receipt."
    throw
}
