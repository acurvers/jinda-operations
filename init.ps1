#Requires -Version 5.1
# Auteur: Alexander (eerste Git-commit), Codex (AI) (deze wijziging)
# Datum aanmaak: 2026-10-11
# Laatste wijziging: 2026-12-16
# Doel: Jinda-installatie en optionele Windows-configuratie starten.
# AI-chatnaam: Onbekend
# AI-chatlink: Onbekend
# Wijzigingshistorie:
# 2026-12-16 - Vraag eenmalig om de NAS-uploadreferentie en bied Tailscale apart aan - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Gebruik HTTPS voor alle loguploads en bied Win11Debloat aan in een apart venster - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Verstuur setup-logs via HTTPS naar Web Station - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Gebruik de DS218-share JindaLogs als standaard - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Exporteer setup-transcripts optioneel naar een NAS-share - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Bied systeembrede PowerShell 7 aan voor WinRM - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Voeg zes privacykeuzes voor het huidige profiel toe - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Verwijder Discord in de oorspronkelijke gebruikerssessie - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-15 - Maak de installatie van PowerShell 7 een aparte keuze - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-09 - Voeg de keuze toe om VS Code voor een update te sluiten - Controleer SSH- en WinRM-toegang - codex://threads/01a259e7-82e1-74e1-9e92-ee564da4390d
# 2026-12-09 - Vraag zo nodig om WinGet-registratie voor het uitvoerende account - Controleer SSH- en WinRM-toegang - codex://threads/01a259e7-82e1-74e1-9e92-ee564da4390d
<#
.SYNOPSIS
Start Jinda setup: choose options first, optionally install software, then configure Windows.
.DESCRIPTION
Requests administrator privileges when needed and collects all choices up front.
Uses the two scripts from the same GitHub ZIP package and selects PowerShell again
after the optional software installation.
Setup uploads logs over HTTPS to the DS218 and keeps a local copy. The uploader
uses the Windows-protected credential at %LOCALAPPDATA%\JindaOperations\JindaLogs.credential.xml.
If the credential is missing or unreadable, interactive setup offers to save it before elevation.
Interactive setup can open Win11Debloat in a separate window without waiting for it.
.PARAMETER Keyboard
USInternational (default) or US.
.PARAMETER RepairWinGet
Repairs WinGet using Microsoft.WinGet.Client and checks its source before installing
software. Only runs when this switch is specified and app installation is enabled.
.PARAMETER RegisterWinGet
Ask (default), Yes or No. Register the existing App Installer for this Windows
account if WinGet apps were selected and the package is missing for this account.
The prompt defaults to Yes. Without an interactive console, Ask skips WinGet apps.
.PARAMETER InstallApps
Legacy choice for both app groups. Yes or No fills in any group whose choice is still Ask.
.PARAMETER InstallEssentialApps
Ask (default), Yes or No. The question defaults to Yes.
.PARAMETER CloseVSCodeForUpdate
Ask (default), Yes or No. Allows a normal close if a VS Code update is available. Defaults to Yes at the prompt.
.PARAMETER InstallOptionalApps
Ask (default), Yes or No. The question defaults to No.
.PARAMETER InstallPowerShell7
Ask (default), Yes or No. Installs or upgrades PowerShell 7 independently of both app groups. Defaults to No.
.PARAMETER InstallTailscale
Ask (default), Yes or No. Installs Tailscale if needed and offers browser sign-in before NAS log uploads. Defaults to No.
.PARAMETER InstallProjectionPlayers
Ask (default), Yes or No. Enables the separate Yodeck and Xibo choices.
.PARAMETER InstallYodeck
Ask (default), Yes or No. The question defaults to No.
.PARAMETER InstallXibo
Ask (default), Yes or No. The question defaults to No.
.PARAMETER InstallClamAV
Ask (default), Yes or No. Installs ClamAV for manual scans. The question defaults to No.
.PARAMETER RemoteDesktop
Ask (default), Yes or No. Enables Remote Desktop for the selected LAN and WireGuard client.
.PARAMETER PowerShellRemoting
Ask (default), Yes or No. Enables Windows PowerShell remoting (WinRM). Offers the system-wide PowerShell 7 MSI if needed.
.PARAMETER OpenSSH
Ask (default), Yes or No. Installs the OpenSSH client/server and enables SSH on the selected IPv4 LAN.
The question defaults to No and is independent of the apps choice.
.PARAMETER RemoveBundledApps
Ask (default), Yes or No. Removes LinkedIn and Microsoft Solitaire Collection. Defaults to No.
.PARAMETER DisableRecommendationsAndOffers
Ask (default), Yes or No. Turns off the six Recommendations & offers settings for the current Windows user before elevation. Defaults to No.
.PARAMETER RemoveDiscord
Ask (default), Yes or No. Offers to remove Discord if installed. The question defaults to No.
.PARAMETER LockChromeDownloads
Ask (default), Yes or No. Sets the mandatory Chrome Downloads folder. The question defaults to Yes.
.PARAMETER CheckWindowsUpdates
Ask (default), Yes or No. Searches for available Windows updates. The question defaults to No.
.PARAMETER WindowsHelloPin
Ask (default), Yes or No. Offers to open Windows Hello setup for the signed-in desktop user.
The question defaults to No and only appears when Windows Hello is not configured.
.PARAMETER LanIPAddress
Optional active IPv4 address of the target PC. Otherwise, the LAN is selected at startup.
.PARAMETER SshPublicKey
Overrides the salon Ed25519 public key installed for local Windows accounts when OpenSSH is selected.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [ValidateSet('US', 'USInternational')]
    [string]$Keyboard = 'USInternational',
    [switch]$RepairWinGet,
    [ValidateSet('Ask', 'Yes', 'No')][string]$RegisterWinGet = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$InstallApps = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$RemoteDesktop = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$PowerShellRemoting = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$OpenSSH = 'Ask',
    [string]$LanIPAddress,
    [string]$SshPublicKey,
    [ValidateSet('Ask', 'Yes', 'No')][string]$RemoveBundledApps = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$InstallEssentialApps = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$CloseVSCodeForUpdate = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$InstallOptionalApps = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$InstallPowerShell7 = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$InstallTailscale = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$WindowsHelloPin = 'Ask',
    [Parameter(DontShow = $true)]
    [ValidateSet('Not checked', 'Skipped', 'No desktop session', 'Already available', 'Unavailable', 'Settings opened', 'Error')]
    [string]$WindowsHelloStatus = 'Not checked',
    [Parameter(DontShow = $true)][switch]$RuntimeReady,
    [ValidateSet('Ask', 'Yes', 'No')][string]$DisableRecommendationsAndOffers = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$RemoveDiscord = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$InstallProjectionPlayers = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$InstallYodeck = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$InstallXibo = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$InstallClamAV = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$LockChromeDownloads = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$CheckWindowsUpdates = 'Ask'
)

# BEGIN shared runtime (kept identical in all entry scripts).
function Test-JindaAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-JindaWindowsPowerShell {
    $systemDirectory = if ([Environment]::Is64BitProcess) { 'System32' } else { 'Sysnative' }
    return Join-Path $env:WINDIR "$systemDirectory\WindowsPowerShell\v1.0\powershell.exe"
}

function Get-JindaPowerShellCandidates {
    $paths = @()
    $paths += Join-Path $PSHOME 'pwsh.exe'
    foreach ($root in @($env:ProgramW6432, $env:ProgramFiles) | Select-Object -Unique) {
        if ($root) {
            $folder = Join-Path $root 'PowerShell'
            foreach ($directory in (Get-ChildItem -LiteralPath $folder -Directory -ErrorAction SilentlyContinue)) {
                $paths += Join-Path $directory.FullName 'pwsh.exe'
            }
        }
    }
    $paths += @(Get-Command pwsh.exe -CommandType Application -All -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source)
    if (Get-Command Get-AppxPackage -ErrorAction SilentlyContinue) {
        $paths += @(Get-AppxPackage -Name Microsoft.PowerShell -ErrorAction SilentlyContinue |
            Where-Object InstallLocation | ForEach-Object { Join-Path $_.InstallLocation 'pwsh.exe' })
    }
    $architecture = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
    $nativeMachine = if ($architecture -eq 'ARM64') { 0xAA64 } else { 0x8664 }
    foreach ($path in ($paths | Select-Object -Unique)) {
        $reader = $null
        try {
            if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { continue }
            $info = [Diagnostics.FileVersionInfo]::GetVersionInfo($path)
            $versionText = $info.ProductVersion
            if ($versionText -match '(?i)preview|alpha|beta|rc' -or
                $versionText -notmatch '^(\d+\.\d+\.\d+(?:\.\d+)?)') { continue }
            $version = [version]$matches[1]
            if ($version.Major -lt 7) { continue }
            # Read PE architecture: do not select an x86 runtime.
            $reader = New-Object IO.BinaryReader([IO.File]::OpenRead($path))
            $null = $reader.BaseStream.Seek(0x3C, [IO.SeekOrigin]::Begin)
            $peOffset = $reader.ReadInt32()
            $null = $reader.BaseStream.Seek($peOffset, [IO.SeekOrigin]::Begin)
            if ($reader.ReadUInt32() -ne 0x00004550 -or $reader.ReadUInt16() -ne $nativeMachine) { continue }
            [pscustomobject]@{ Path = $path; Version = $version }
        }
        catch { Write-Verbose "Skipped PowerShell candidate: $path ($($_.Exception.Message))" }
        finally { if ($reader) { $reader.Dispose() } }
    }
}

function Get-JindaPowerShell {
    param([switch]$WindowsPowerShell)
    if (-not $WindowsPowerShell) {
        $latest = Get-JindaPowerShellCandidates | Sort-Object Version -Descending | Select-Object -First 1
        if ($latest) { return $latest.Path }
    }
    return Get-JindaWindowsPowerShell
}

function Get-JindaCurrentPowerShell {
    return (Get-Process -Id $PID).Path
}

function Invoke-JindaChildProcess {
    param(
        [string]$Executable,
        [string]$ScriptPath,
        [string[]]$ScriptArguments = @(),
        [switch]$Elevate,
        [switch]$NonInteractive
    )
    $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass')
    if ($NonInteractive) { $arguments += '-NonInteractive' }
    $arguments += @('-File', $ScriptPath) + $ScriptArguments
    if ($Elevate) {
        # Start-Process joins its arguments, so explicitly quote paths and values.
        if (@($arguments | Where-Object { $_ -match '["\r\n]' }).Count) {
            throw 'A script path or argument contains invalid characters.'
        }
        $argumentLine = ($arguments | ForEach-Object { '"' + $_ + '"' }) -join ' '
        try {
            $process = Start-Process -FilePath $Executable -ArgumentList $argumentLine -Verb RunAs -Wait -PassThru -ErrorAction Stop
            return [int]$process.ExitCode
        }
        catch {
            throw "Could not start as administrator. Accept the Windows UAC prompt. $($_.Exception.Message)"
        }
    }
    $PSNativeCommandUseErrorActionPreference = $false
    $ErrorActionPreference = 'Continue'
    & $Executable @arguments 2>&1 | Out-Host
    return $LASTEXITCODE
}

function Get-JindaUploadCredentialPath {
    Join-Path $env:LOCALAPPDATA 'JindaOperations\JindaLogs.credential.xml'
}

function Get-JindaUploadCredential {
    $credentialPath = Get-JindaUploadCredentialPath
    if (-not (Test-Path -LiteralPath $credentialPath -PathType Leaf)) {
        throw 'No DS218 upload credential is configured for this Windows account.'
    }
    $credential = Import-Clixml -LiteralPath $credentialPath -ErrorAction Stop
    if ($credential -isnot [pscredential] -or $credential.UserName -notmatch '^[A-Za-z0-9._-]+$' -or
        $credential.Password.Length -eq 0) {
        throw 'The DS218 upload credential is invalid.'
    }
    return $credential
}

function Initialize-JindaUploadCredential {
    if (-not (Test-JindaInteractiveConsole)) { return }
    try { $null = Get-JindaUploadCredential; return }
    catch { Write-Verbose 'No usable DS218 upload credential was found.' }

    if (-not (Read-JindaYesNo -Prompt 'Save the DS218 log upload username and password for this Windows account?')) { return }
    $credential = Get-Credential -Message 'Enter the JindaLogs upload account for the DS218.'
    if (-not $credential) { return }
    if ($credential.UserName -notmatch '^[A-Za-z0-9._-]+$' -or $credential.Password.Length -eq 0) {
        throw 'Enter a JindaLogs username and a non-empty password.'
    }

    $credentialPath = Get-JindaUploadCredentialPath
    $null = New-Item -ItemType Directory -Path (Split-Path -Parent $credentialPath) -Force -ErrorAction Stop
    $temporaryPath = "$credentialPath.$([guid]::NewGuid().ToString('N')).tmp"
    try {
        $credential | Export-Clixml -LiteralPath $temporaryPath -ErrorAction Stop
        Move-Item -LiteralPath $temporaryPath -Destination $credentialPath -Force -ErrorAction Stop
        Write-Host 'The DS218 upload credential has been saved for this Windows account.'
    }
    finally {
        if (Test-Path -LiteralPath $temporaryPath) { Remove-Item -LiteralPath $temporaryPath -ErrorAction SilentlyContinue }
    }
}

function Send-JindaSetupLog {
    param([string]$Path, [string]$Name)

    $credential = Get-JindaUploadCredential
    $pair = '{0}:{1}' -f $credential.UserName, $credential.GetNetworkCredential().Password
    $authorization = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($pair))
    $curl = Get-Command -Name curl.exe -CommandType Application -ErrorAction Stop
    $curlConfig = 'header = "Authorization: Basic {0}"' -f $authorization
    $PSNativeCommandUseErrorActionPreference = $false
    $status = $curlConfig | & $curl.Source --disable --config - --silent --output NUL --write-out '%{http_code}' `
        --proto '=https' --noproxy '*' --resolve 'jinda-logs.ds218ac.synology.me:443:100.111.212.67' `
        --connect-timeout 4 --max-time 25 --header "X-Jinda-Log: $Name" --data-binary "@$Path" `
        'https://jinda-logs.ds218ac.synology.me/'
    if ($status -eq '401') {
        throw 'The DS218 rejected the upload credential (HTTP 401). To enter it again, remove the saved JindaLogs.credential.xml from the JindaOperations folder in LocalAppData and rerun setup.'
    }
    if ($LASTEXITCODE -ne 0 -or $status -ne '201') {
        throw "DS218 log upload failed (curl $LASTEXITCODE, HTTP $status)."
    }
}

function Publish-JindaSetupLog {
    param([string]$Path)

    try {
        $addresses = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object {
            $_.AddressState -eq 'Preferred' -and $_.IPAddress -notmatch '^(127\.|169\.254\.|0\.)'
        } | Select-Object -ExpandProperty IPAddress -Unique | Sort-Object)
        $addressLabel = if ($addresses) { ($addresses | Select-Object -First 4) -join '_' } else { 'no-ipv4' }
        $computer = $env:COMPUTERNAME -replace '[^a-zA-Z0-9._-]', '_'
        $name = '{0}-{1}-{2}-{3}' -f $computer, $addressLabel, ([guid]::NewGuid().ToString('N')), (Split-Path -Leaf $Path)
        Send-JindaSetupLog -Path $Path -Name $name
        Write-Host "NAS log saved: $name"
    }
    catch {
        Write-Warning "Could not save the log on the DS218. Local copy: $Path. $($_.Exception.Message)"
    }
}

function Invoke-JindaManagedScript {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param(
        [string]$ScriptPath,
        [string[]]$ScriptArguments = @(),
        [switch]$RuntimeReady,
        [switch]$WindowsPowerShell,
        [scriptblock]$Work
    )
    $ErrorActionPreference = 'Stop'
    # WhatIf causes no elevation, download, log creation or settings changes.
    if (-not $PSCmdlet.ShouldProcess($env:COMPUTERNAME, "Run $(Split-Path -Leaf $ScriptPath) as administrator")) { return 0 }
    $executable = Get-JindaPowerShell -WindowsPowerShell:$WindowsPowerShell
    $administrator = Test-JindaAdministrator
    if (-not $administrator -or (Get-JindaCurrentPowerShell) -ne $executable) {
        if ($RuntimeReady) { throw 'The relaunched process does not have the required administrator privileges or PowerShell version.' }
        Write-Host "Starting with administrator privileges using $executable"
        return Invoke-JindaChildProcess -Executable $executable -ScriptPath $ScriptPath -ScriptArguments ($ScriptArguments + @('-RuntimeReady')) -Elevate:(-not $administrator)
    }
    $transcriptStarted = $false
    $logPath = $null
    try {
        $logFolder = Join-Path $env:LOCALAPPDATA 'JindaOperations\Logs'
        $null = New-Item -ItemType Directory -Path $logFolder -Force
        $logName = '{0}-{1}-{2}.log' -f [IO.Path]::GetFileNameWithoutExtension($ScriptPath), (Get-Date -Format 'yyyyMMdd-HHmmss'), $PID
        $logPath = Join-Path $logFolder $logName
        $null = Start-Transcript -LiteralPath $logPath -Force
        $transcriptStarted = $true
        Write-Host "Log file: $logPath"
        Write-Host "PowerShell $($PSVersionTable.PSVersion); administrator privileges active."
        return (& $Work)
    }
    catch {
        Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host $_.ScriptStackTrace
        if ($logPath) { Write-Host "Details: $logPath" }
        return 1
    }
    finally {
        if ($transcriptStarted) {
            $null = Stop-Transcript -ErrorAction SilentlyContinue
            Publish-JindaSetupLog -Path $logPath
        }
    }
}
function Get-JindaWireGuardManagementAddress {
    param([string]$LanAddress)

    switch -Wildcard ($LanAddress) {
        '192.168.50.*' { '10.6.0.3' }
        '192.168.52.*' { '10.6.0.2' }
    }
}

# END shared runtime.

function Test-JindaWinGetRegistrationNeeded {
    if (Get-Command -Name winget.exe -CommandType Application -ErrorAction SilentlyContinue) { return $false }
    if (Get-AppxPackage -Name Microsoft.DesktopAppInstaller -ErrorAction Stop) { return $false }
    return [bool](Get-AppxPackage -AllUsers -Name Microsoft.DesktopAppInstaller -ErrorAction Stop)
}

function Register-JindaExistingWinGet {
    $ErrorActionPreference = 'Stop'
    $PSNativeCommandUseErrorActionPreference = $false
    Write-Host "Registering the existing App Installer for $env:USERNAME..."
    $windowsPowerShell = Get-JindaWindowsPowerShell
    & $windowsPowerShell -NoProfile -NonInteractive -Command '$ErrorActionPreference = "Stop"; Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe' | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "App Installer registration failed (exit code $LASTEXITCODE)." }

    $winget = $null
    for ($attempt = 0; $attempt -lt 10; $attempt++) {
        $winget = Get-Command -Name winget.exe -CommandType Application -ErrorAction SilentlyContinue
        if ($winget) { break }
        Start-Sleep -Seconds 1
    }
    if (-not $winget) { throw 'WinGet is unavailable after registration. Reopen PowerShell and run setup again.' }
    & $winget.Source --version | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "WinGet verification failed after registration (exit code $LASTEXITCODE)." }
}

function Repair-JindaWinGet {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()

    $ErrorActionPreference = 'Stop'
    if (-not $PSCmdlet.ShouldProcess('This PC', 'Repair WinGet and update it to the latest stable version')) { return }

    Write-Host 'Repairing WinGet using the official Microsoft module...'
    # Windows PowerShell 5.1 may still need the NuGet provider to use PSGallery.
    if ($PSVersionTable.PSEdition -eq 'Desktop') {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $nuget = Get-PackageProvider -Name NuGet -ListAvailable -ErrorAction SilentlyContinue |
            Where-Object { [version]$_.Version -ge [version]'2.8.5.201' }
        if (-not $nuget) {
            Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Scope CurrentUser -Force -ErrorAction Stop | Out-Host
        }
    }
    Install-Module -Name Microsoft.WinGet.Client -Repository PSGallery -Scope CurrentUser -Force -ErrorAction Stop | Out-Host
    Import-Module -Name Microsoft.WinGet.Client -Force -ErrorAction Stop
    Repair-WinGetPackageManager -Force -Latest -Verbose -ErrorAction Stop | Out-Host

    Write-Host 'WinGet repair completed. Setup will verify the package index before installing apps.'
}

function Read-JindaYesNo {
    param(
        [string]$Prompt,
        [ValidateSet('Ask', 'Yes', 'No')][string]$Choice = 'Ask',
        [bool]$Default = $false
    )
    if ($Choice -ne 'Ask') { return ($Choice -eq 'Yes') }
    $hint = if ($Default) { '[Y/n]' } else { '[y/N]' }
    while ($true) {
        $answer = ([string](Read-Host "$Prompt $hint")).Trim().ToLowerInvariant()
        if ($answer -eq '') { return $Default }
        if ($answer -in @('y', 'yes', 'j', 'ja')) { return $true }
        if ($answer -in @('n', 'no', 'nee')) { return $false }
        Write-Host 'Please enter y or n.'
    }
}

function Test-JindaInteractiveConsole {
    return ([Environment]::UserInteractive -and -not [Console]::IsInputRedirected -and
        [Environment]::GetCommandLineArgs() -notcontains '-NonInteractive')
}

function Test-JindaDesktopSession {
    if (-not (Test-JindaInteractiveConsole)) { return $false }

    $sessionId = (Get-Process -Id $PID -ErrorAction Stop).SessionId
    if ($sessionId -eq 0) { return $false }
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    # An alternate administrator can share the desktop session but owns a different account.
    $shells = Get-CimInstance Win32_Process -Filter "Name='explorer.exe' AND SessionId=$sessionId" -ErrorAction Stop
    foreach ($shell in $shells) {
        $owner = Invoke-CimMethod -InputObject $shell -MethodName GetOwnerSid -ErrorAction Stop
        if ($owner.ReturnValue -eq 0 -and $owner.Sid -eq $sid) { return $true }
    }
    return $false
}

function Install-JindaTailscaleClient {
    $architecture = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
    $package = @{
        AMD64 = @{ Architecture = 'amd64'; Sha256 = '9b7bef47bc3b6eb717118fc591413321eb0737c59b801c5347ec71dd25cab38b' }
        ARM64 = @{ Architecture = 'arm64'; Sha256 = 'a1eee062b29e7cb4464e212d29aa7f2c7dad526ba2ac710d1d8070515e0b0e99' }
        x86 = @{ Architecture = 'x86'; Sha256 = '3a0e9ac581a2e2e98b7ce4347beb3f6d81d1e73fab65c170c0e93fe8cce0ce71' }
    }[$architecture]
    if (-not $package) { throw "Tailscale installation is unavailable for Windows architecture $architecture." }

    $release = '1.106.6'
    $uri = "https://pkgs.tailscale.com/stable/tailscale-setup-$release-$($package.Architecture).msi"
    $installer = Join-Path ([IO.Path]::GetTempPath()) ('Jinda-Tailscale-' + [guid]::NewGuid().ToString('N') + '.msi')
    try {
        Write-Host "Downloading Tailscale $release ($($package.Architecture))..."
        Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $installer -MaximumRedirection 0 -TimeoutSec 300 -ErrorAction Stop
        if ((Get-FileHash -LiteralPath $installer -Algorithm SHA256).Hash -ne $package.Sha256) {
            throw 'The Tailscale installer does not match the published SHA-256.'
        }
        $msiexec = Join-Path $env:WINDIR 'System32\msiexec.exe'
        $process = Start-Process -FilePath $msiexec -ArgumentList "/i ""$installer"" /qn /norestart" -Wait -PassThru -ErrorAction Stop
        if ($process.ExitCode -notin @(0, 3010)) { throw "Tailscale MSI installation failed (exit code $($process.ExitCode))." }
        return [int]$process.ExitCode
    }
    finally {
        if (Test-Path -LiteralPath $installer) { Remove-Item -LiteralPath $installer -ErrorAction SilentlyContinue }
    }
}

function Initialize-JindaUploadTailscale {
    # Import the existing CLI helpers in this function's scope, without applying the standalone setup preferences.
    . (Join-Path $PSScriptRoot 'configure-tailscale.ps1')
    $newInstall = $false
    try { $path = Get-JindaTailscaleCliPath }
    catch {
        if ((Install-JindaTailscaleClient) -eq 3010) {
            Write-Warning 'Tailscale needs a Windows restart before sign-in. Setup will continue.'
            return 3010
        }
        $newInstall = $true
        $path = Get-JindaTailscaleCliPath
    }
    $service = Get-Service -Name Tailscale -ErrorAction Stop
    if ($service.Status -ne 'Running') {
        Start-Service -Name Tailscale -ErrorAction Stop
        $service.WaitForStatus([ServiceProcess.ServiceControllerStatus]::Running, [TimeSpan]::FromSeconds(20))
    }
    Connect-JindaUploadTailscale -Path $path -NewInstall:$newInstall
    return 0
}

function Connect-JindaUploadTailscale {
    param([string]$Path, [switch]$NewInstall)

    $status = Get-JindaTailscaleStatus $Path
    if ($status.BackendState -eq 'Running') {
        Write-Host 'Tailscale is already connected. Keeping the current tailnet.'
        return
    }

    $arguments = @('up', '--json', '--timeout=5s')
    if ($NewInstall) { $arguments += @('--accept-dns=false', '--accept-routes=false') }
    $result = Invoke-JindaTailscaleCli $Path $arguments
    $status = Get-JindaTailscaleStatus $Path
    if ($result.ExitCode -ne 0 -and $status.BackendState -notin @('Running', 'NeedsLogin', 'NeedsMachineAuth')) {
        throw "Tailscale could not connect (state: $($status.BackendState))."
    }
    if ($status.BackendState -eq 'NeedsLogin') {
        $uri = $null
        if (-not [Uri]::TryCreate([string]$status.AuthURL, [UriKind]::Absolute, [ref]$uri) -or
            $uri.Scheme -ne 'https' -or $uri.Host -ne 'login.tailscale.com' -or $uri.Port -ne 443 -or $uri.UserInfo -ne '') {
            throw 'Tailscale did not provide an official browser sign-in URL. Sign in from the Tailscale icon in the system tray.'
        }
        if (-not (Test-JindaInteractiveConsole)) {
            Write-Warning 'Sign in to Tailscale from the system tray on this PC. Setup will continue.'
            return
        }
        Start-Process -FilePath $uri.AbsoluteUri -ErrorAction Stop | Out-Null
        Write-Host 'Finish Tailscale sign-in in the browser. Setup waits up to 90 seconds.'
        $timer = [Diagnostics.Stopwatch]::StartNew()
        while ($status.BackendState -eq 'NeedsLogin' -and $timer.Elapsed.TotalSeconds -lt 90) {
            Start-Sleep -Seconds 3
            $status = Get-JindaTailscaleStatus $Path
        }
    }
    if ($status.BackendState -eq 'Running') {
        Write-Host 'Tailscale connected.'
    } elseif ($status.BackendState -eq 'NeedsMachineAuth') {
        Write-Warning 'The selected tailnet requires device approval. Setup will continue.'
    } else {
        Write-Warning "Tailscale is not connected (state: $($status.BackendState)). Setup will continue."
    }
}

function Start-JindaWin11Debloat {
    # Download and verify in the child so the main setup can continue immediately.
    $launcher = {
        $ErrorActionPreference = 'Stop'
        $Host.UI.RawUI.WindowTitle = 'Win11Debloat'
        $release = '2026.12.09'
        $sha256 = '6BF14F2DBB1A243CED370064F99A7F5505A5B31F05C7E9903611E475D0E2ED45'
        $uri = "https://github.com/Raphire/Win11Debloat/releases/download/$release/Win11Debloat.zip"
        $folder = Join-Path ([IO.Path]::GetTempPath()) ('Jinda-Win11Debloat-' + [guid]::NewGuid().ToString('N'))
        $archive = "$folder.zip"
        try {
            Write-Host "Downloading Win11Debloat $release..."
            $curl = Join-Path $env:WINDIR 'System32\curl.exe'
            $downloadArguments = @(
                '--disable', '--proto', '=https', '--proto-redir', '=https', '--location', '--fail', '--silent',
                '--show-error', '--max-time', '120', '--output', $archive, '--write-out', '%{url_effective}', $uri
            )
            $downloadUrl = & $curl @downloadArguments
            if ($LASTEXITCODE -ne 0) { throw "Download failed with curl exit code $LASTEXITCODE." }
            if (([uri]$downloadUrl).Host -notin @('github.com', 'release-assets.githubusercontent.com')) {
                throw 'Unexpected Win11Debloat download host.'
            }
            if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $sha256) {
                throw 'The Win11Debloat ZIP does not match the published SHA-256.'
            }
            Expand-Archive -LiteralPath $archive -DestinationPath $folder
            $scriptPath = Join-Path $folder "Win11Debloat-$release\Win11Debloat.ps1"
            Set-Location -LiteralPath (Split-Path -Parent $scriptPath)
            & $scriptPath -SkipExplorerRestart
        }
        catch {
            Write-Host "Win11Debloat error: $($_.Exception.Message)" -ForegroundColor Red
        }
        finally {
            if (Test-Path -LiteralPath $archive) { Remove-Item -LiteralPath $archive -ErrorAction SilentlyContinue }
        }
    }

    $command = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($launcher.ToString()))
    try {
        Start-Process -FilePath (Get-JindaWindowsPowerShell) -WindowStyle Normal -ArgumentList @(
            '-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-NoExit', '-EncodedCommand', $command
        ) -ErrorAction Stop
        Write-Host 'Win11Debloat opened separately. Review and apply your selections in that window.'
    }
    catch {
        Write-Warning "Could not open Win11Debloat: $($_.Exception.Message)"
    }
}

function Get-JindaWindowsHelloAvailability {
    $checkAvailability = {
        $ErrorActionPreference = 'Stop'
        $ProgressPreference = 'SilentlyContinue'
        Add-Type -AssemblyName System.Runtime.WindowsRuntime
        $verifier = [Windows.Security.Credentials.UI.UserConsentVerifier,Windows.Security.Credentials.UI,ContentType=WindowsRuntime]
        $availability = [Windows.Security.Credentials.UI.UserConsentVerifierAvailability,Windows.Security.Credentials.UI,ContentType=WindowsRuntime]
        $asTask = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
            $_.Name -eq 'AsTask' -and $_.IsGenericMethodDefinition -and $_.GetParameters().Count -eq 1 -and
            $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
        }
        $task = $asTask.MakeGenericMethod($availability).Invoke($null, @($verifier::CheckAvailabilityAsync()))
        if (-not $task.Wait([TimeSpan]::FromSeconds(10))) { throw 'Windows Hello availability check timed out.' }
        return [string]$task.Result
    }

    if ($PSVersionTable.PSEdition -eq 'Desktop') { return (& $checkAvailability) }
    # Windows PowerShell 5.1 provides the .NET Framework WinRT projection.
    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($checkAvailability.ToString()))
    $result = & (Get-JindaWindowsPowerShell) -NoProfile -NonInteractive -EncodedCommand $encoded
    if ($LASTEXITCODE -ne 0) { throw "Windows Hello availability check failed (exit code $LASTEXITCODE)." }
    return $result
}

function Invoke-JindaWindowsHelloPinSetup {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param([ValidateSet('Ask', 'Yes', 'No')][string]$Choice = 'Ask')

    if ($Choice -eq 'No') { return 'Skipped' }
    if (-not $PSCmdlet.ShouldProcess('Windows Hello', 'Offer PIN setup for the signed-in desktop user')) { return 'Not checked' }
    try {
        if (-not (Test-JindaDesktopSession)) {
            if ($Choice -eq 'Yes') { Write-Warning 'Start setup from the desktop of the Windows account that needs the PIN.' }
            return 'No desktop session'
        }
        $availability = Get-JindaWindowsHelloAvailability
        if ($availability -eq 'Available') { return 'Already available' }
        if ($availability -ne 'NotConfiguredForUser') {
            Write-Warning "Windows Hello PIN setup was skipped (availability: $availability)."
            return 'Unavailable'
        }
        if (-not (Read-JindaYesNo -Prompt 'Set up a Windows Hello PIN for this Windows account?' -Choice $Choice)) { return 'Skipped' }

        # https://learn.microsoft.com/windows/apps/develop/launch/launch-settings
        Start-Process 'ms-settings:signinoptions-launchpinenrollment' -ErrorAction Stop
        $null = Read-Host 'Complete or close PIN setup in Windows Settings, then press Enter here'
        return 'Settings opened'
    }
    catch {
        Write-Warning "Could not complete the Windows Hello PIN setup step: $($_.Exception.Message)"
        return 'Error'
    }
}

function Select-JindaLanAddress {
    param([string]$Address)
    $candidates = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction Stop |
        Where-Object {
            $_.AddressState -eq 'Preferred' -and $_.PrefixLength -ge 1 -and $_.PrefixLength -le 30 -and
            $_.IPAddress -notmatch '^(127\.|169\.254\.|0\.)'
        } | Sort-Object InterfaceIndex, IPAddress)
    if ($Address) {
        $parsed = [Net.IPAddress]::Parse($Address)
        if ($parsed.AddressFamily -ne [Net.Sockets.AddressFamily]::InterNetwork) { throw 'Please select an IPv4 LAN address.' }
        $selected = @($candidates | Where-Object IPAddress -eq $parsed.IPAddressToString)
        if ($selected.Count -ne 1) { throw "LAN address $Address must match exactly one active interface on this PC." }
    }
    elseif ($candidates.Count -eq 0) { throw 'No active IPv4 LAN found. Nothing has been installed or configured.' }
    elseif ($candidates.Count -eq 1) { $selected = @($candidates[0]) }
    else {
        Write-Host 'Select the LAN for the enabled remote access options:'
        for ($i = 0; $i -lt $candidates.Count; $i++) {
            Write-Host ('{0}: {1} - {2}/{3}' -f ($i + 1), $candidates[$i].InterfaceAlias, $candidates[$i].IPAddress, $candidates[$i].PrefixLength)
        }
        while ($true) {
            $number = 0
            $answer = Read-Host 'LAN number'
            if ([int]::TryParse($answer, [ref]$number) -and $number -ge 1 -and $number -le $candidates.Count) {
                $selected = @($candidates[$number - 1])
                break
            }
            Write-Host 'Please select a number from the list.'
        }
    }
    return $selected[0]
}

function Disable-JindaRecommendationsAndOffers {
    $currentVersion = 'HKCU:\Software\Microsoft\Windows\CurrentVersion'
    $settings = @(
        @{ Path = "$currentVersion\Privacy"; Name = 'TailoredExperiencesWithDiagnosticDataEnabled'; Value = 0 }
        @{ Path = 'HKCU:\Control Panel\International\User Profile'; Name = 'HttpAcceptLanguageOptOut'; Value = 1 }
        @{ Path = "$currentVersion\Explorer\Advanced"; Name = 'Start_TrackProgs'; Value = 0 }
        @{ Path = "$currentVersion\SystemSettings\AccountNotifications"; Name = 'EnableAccountNotifications'; Value = 0 }
        @{ Path = "$currentVersion\ContentDeliveryManager"; Name = 'SubscribedContent-338393Enabled'; Value = 0 }
        @{ Path = "$currentVersion\ContentDeliveryManager"; Name = 'SubscribedContent-353694Enabled'; Value = 0 }
        @{ Path = "$currentVersion\ContentDeliveryManager"; Name = 'SubscribedContent-353696Enabled'; Value = 0 }
        @{ Path = "$currentVersion\ContentDeliveryManager"; Name = 'SubscribedContent-353698Enabled'; Value = 0 }
        @{ Path = "$currentVersion\AdvertisingInfo"; Name = 'Enabled'; Value = 0 }
    )
    foreach ($setting in $settings) {
        if (-not (Test-Path -LiteralPath $setting.Path)) {
            New-Item -Path $setting.Path -Force -ErrorAction Stop | Out-Null
        }
        New-ItemProperty @setting -PropertyType DWord -Force -ErrorAction Stop | Out-Null
    }
    Write-Host 'Recommendations & offers settings applied for the current Windows user.'
}

function Test-JindaDiscordInstalled {
    param([ValidateSet('user', 'machine')][string]$Scope = 'machine')
    $uninstallPaths = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    if ($Scope -eq 'user') {
        $uninstallPaths = @('HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*')
    }
    $discord = Get-ItemProperty -Path $uninstallPaths -ErrorAction SilentlyContinue | Where-Object {
        $_.DisplayName -eq 'Discord' -and $_.Publisher -match '^Discord(?:,? Inc\.?)?$'
    } | Select-Object -First 1
    return [bool]$discord
}

function Uninstall-JindaDiscord {
    param([ValidateSet('user', 'machine')][string]$Scope = 'machine')
    if (-not (Test-JindaDiscordInstalled -Scope $Scope)) {
        Write-Host 'Discord is already absent.'
        return
    }

    $winget = Get-Command -Name 'winget.exe' -CommandType Application -ErrorAction SilentlyContinue
    if (-not $winget) { throw 'WinGet is unavailable. Remove Discord from Windows Settings > Apps > Installed apps.' }

    Write-Host 'Uninstalling Discord using WinGet...'
    $PSNativeCommandUseErrorActionPreference = $false
    & $winget.Source uninstall --id Discord.Discord --exact --scope $Scope --source winget --silent --accept-source-agreements --disable-interactivity | Out-Host
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        $exitCodeHex = '{0:X8}' -f ($exitCode -band 0xFFFFFFFFL)
        throw "Discord: WinGet uninstall failed (exit code $exitCode / 0x$exitCodeHex)."
    }
    if (Test-JindaDiscordInstalled -Scope $Scope) { throw 'Discord is still registered as installed after WinGet returned success.' }
    Write-Host 'Discord was uninstalled.'
}

function Write-JindaWindows11Support {
    param([string]$EditionId, [string]$DisplayVersion)

    $product = switch -Regex ($EditionId) {
        '^(Core(N|SingleLanguage|CountrySpecific)?|Professional(Education|Workstation)?N?)$' { 'windows-11-home-and-pro' }
        '^(EnterpriseN?|EducationN?|ServerRdsh)$' { 'windows-11-enterprise-and-education' }
    }
    if (-not $product) {
        Write-Host "Windows release support: Unknown for edition '$EditionId'."
        return
    }

    $uri = "https://learn.microsoft.com/en-us/lifecycle/products/$product"
    try {
        $response = Invoke-WebRequest -Uri $uri -Headers @{ Accept = 'text/markdown' } -UseBasicParsing -TimeoutSec 8 -ErrorAction Stop
        $rows = [regex]::Matches($response.Content, '(?m)^\|[ \t]*Version[ \t]+(\d{2}H[12])[ \t]*\|[ \t]*([^|\r\n]+)\|[ \t]*([^|\r\n]+)\|')
        $culture = [Globalization.CultureInfo]::InvariantCulture
        $dateFormat = 'M/d/yyyy h:mm:ss tt'
        $releases = foreach ($row in $rows) {
            [pscustomobject]@{
                Version = $row.Groups[1].Value
                Start = [datetime]::ParseExact($row.Groups[2].Value.Trim(), $dateFormat, $culture)
                End = [datetime]::ParseExact($row.Groups[3].Value.Trim(), $dateFormat, $culture)
            }
        }

        # Microsoft publishes lifecycle timestamps in Pacific Time.
        $pacific = [TimeZoneInfo]::FindSystemTimeZoneById('Pacific Standard Time')
        $now = [TimeZoneInfo]::ConvertTimeFromUtc((Get-Date).ToUniversalTime(), $pacific)
        # 26H1 is limited to new devices and is not an in-place feature update.
        $latest = $releases | Where-Object { $_.Version -ne '26H1' -and $_.Start -le $now -and $_.End -ge $now } |
            Sort-Object Start -Descending | Select-Object -First 1
        if (-not $latest) { throw 'No current general release was found in the Microsoft Lifecycle table.' }

        $installed = $releases | Where-Object { $_.Version -eq $DisplayVersion } | Select-Object -First 1
        if ($installed -and $installed.Start -le $now) {
            $endDate = $installed.End.ToString('yyyy-MM-dd HH:mm', $culture)
            $status = if ($installed.End -ge $now) { 'Supported until' } else { 'Support ended on' }
            Write-Host "Windows release support: $status $endDate PT."
        }
        else { Write-Host "Windows release support: Unknown for version '$DisplayVersion'." }
        Write-Host "Latest general Windows 11 release from Microsoft: $($latest.Version)"
    }
    catch {
        Write-Warning "Could not verify Windows release support or the latest general release against Microsoft Lifecycle: $($_.Exception.Message)"
    }
}

function Write-JindaWindowsVersion {
    param([switch]$IncludeSupport)

    try {
        $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
        $version = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction Stop
        $build = $os.BuildNumber
        if ($null -ne $version.UBR) { $build = "$build.$($version.UBR)" }
        $displayVersion = if ($version.DisplayVersion) { " $($version.DisplayVersion)" }
        Write-Host "Windows: $($os.Caption)$displayVersion (build $build)"
        if ($IncludeSupport) {
            if ($version.InstallationType -eq 'Client' -and [int]$os.BuildNumber -ge 22000) {
                Write-JindaWindows11Support -EditionId $version.EditionID -DisplayVersion $version.DisplayVersion
            }
            else { Write-Host 'Windows release support: This check covers standard Windows 11 client editions.' }
        }
    }
    catch { Write-Warning "Could not read the Windows version: $($_.Exception.Message)" }
}

function Write-JindaWindowsUpdateStatus {
    param([switch]$CheckForUpdates)

    if ($CheckForUpdates) {
        Write-Host 'Windows Update: checking for available updates. This may take a few minutes.'
        try {
            $session = New-Object -ComObject Microsoft.Update.Session -ErrorAction Stop
            $searcher = $session.CreateUpdateSearcher()
            $searcher.Online = $true
            $result = $searcher.Search('IsInstalled = 0 and IsHidden = 0')
            # WUA OperationResultCode 2 is success, 3 can contain partial results.
            if ($result.ResultCode -notin @(2, 3)) { throw "Search returned result code $($result.ResultCode)." }
            if ($result.ResultCode -eq 3) {
                Write-Warning 'Windows Update completed the search with errors. The results may be incomplete.'
            }
            $updates = $result.Updates
            Write-Host "Windows Update: $($updates.Count) available update(s) returned."
            for ($index = 0; $index -lt $updates.Count; $index++) {
                $update = $updates.Item($index)
                $articles = foreach ($id in $update.KBArticleIDs) {
                    if ($update.Title -notlike "*KB$id*") { "KB$id" }
                }
                $suffix = if ($articles) { " ($($articles -join ', '))" }
                Write-Host "  - $($update.Title)$suffix"
            }
        }
        catch { Write-Warning "Windows Update check failed: $($_.Exception.Message)" }
    }

    try {
        $info = New-Object -ComObject Microsoft.Update.SystemInfo -ErrorAction Stop
        $answer = if ($info.RebootRequired) { 'Yes' } else { 'No' }
        Write-Host "Windows Update restart required: $answer"
    }
    catch { Write-Warning "Could not read the Windows Update restart status: $($_.Exception.Message)" }
}

function Get-JindaSetupOptions {
    param(
        [string]$InstallApps = 'Ask', [string]$RemoteDesktop = 'Ask',
        [string]$PowerShellRemoting = 'Ask', [string]$OpenSSH = 'Ask',
        [string]$LanIPAddress, [string]$RemoveBundledApps = 'Ask', [string]$RemoveDiscord = 'Ask',
        [string]$InstallEssentialApps = 'Ask', [string]$CloseVSCodeForUpdate = 'Ask', [string]$InstallOptionalApps = 'Ask',
        [string]$InstallPowerShell7 = 'Ask',
        [string]$InstallProjectionPlayers = 'Ask', [string]$InstallYodeck = 'Ask', [string]$InstallXibo = 'Ask',
        [string]$InstallClamAV = 'Ask', [string]$LockChromeDownloads = 'Ask', [string]$CheckWindowsUpdates = 'Ask'
    )
    Write-Host 'Choose the setup options now. Setup will then continue without further questions.'
    if ($InstallEssentialApps -eq 'Ask') { $InstallEssentialApps = $InstallApps }
    if ($InstallOptionalApps -eq 'Ask') { $InstallOptionalApps = $InstallApps }
    $essential = Read-JindaYesNo -Prompt 'Install essential apps (TeamViewer, VS Code, Everything, Notepad++, Chrome, LastPass and Git Bash)?' -Choice $InstallEssentialApps -Default $true
    $closeVSCode = $false
    if ($essential -and ($CloseVSCodeForUpdate -ne 'Ask' -or (Test-JindaDesktopSession))) {
        $closeVSCode = Read-JindaYesNo -Prompt 'Stop VS Code if needed for update?' -Choice $CloseVSCodeForUpdate -Default $true
    }
    $optional = Read-JindaYesNo -Prompt 'Install optional apps?' -Choice $InstallOptionalApps
    $powerShell7 = Read-JindaYesNo -Prompt 'Install or update PowerShell 7?' -Choice $InstallPowerShell7
    $yodeck = $false
    $xibo = $false
    if (Read-JindaYesNo -Prompt 'Install projection players?' -Choice $InstallProjectionPlayers) {
        $yodeck = Read-JindaYesNo -Prompt 'Install Yodeck Player?' -Choice $InstallYodeck
        $xibo = Read-JindaYesNo -Prompt 'Install Xibo Player?' -Choice $InstallXibo
    }
    $clamAV = Read-JindaYesNo -Prompt 'Install ClamAV for on-demand scans?' -Choice $InstallClamAV
    $rdp = Read-JindaYesNo -Prompt 'Enable Remote Desktop (RDP) on the LAN? (N = skip; leave existing settings unchanged)' -Choice $RemoteDesktop
    $winrm = Read-JindaYesNo -Prompt 'Enable PowerShell remoting (WinRM) on the LAN? (N = skip; leave existing settings unchanged)' -Choice $PowerShellRemoting
    $ssh = Read-JindaYesNo -Prompt 'Install OpenSSH for the selected LAN and authorize the salon SSH key for local users? (N = skip)' -Choice $OpenSSH
    $removeApps = Read-JindaYesNo -Prompt 'Uninstall unwanted apps?' -Choice $RemoveBundledApps
    $uninstallDiscord = $false
    if ($RemoveDiscord -ne 'No' -and (Test-JindaDiscordInstalled)) {
        $uninstallDiscord = Read-JindaYesNo -Prompt 'Uninstall Discord?' -Choice $RemoveDiscord
    }
    $lockDownloads = Read-JindaYesNo -Prompt 'Restrict Chrome downloads to the Downloads folder?' -Choice $LockChromeDownloads -Default $true
    $checkUpdates = Read-JindaYesNo -Prompt 'Check for Windows updates?' -Choice $CheckWindowsUpdates
    $lan = $null
    if ($rdp -or $winrm -or $ssh) { $lan = Select-JindaLanAddress -Address $LanIPAddress }
    [pscustomobject]@{
        InstallEssentialApps = $essential; InstallOptionalApps = $optional
        InstallPowerShell7 = $powerShell7
        CloseVSCodeForUpdate = $closeVSCode
        InstallYodeck = $yodeck; InstallXibo = $xibo
        InstallClamAV = $clamAV
        RemoteDesktop = $rdp; PowerShellRemoting = $winrm
        OpenSSH = $ssh; RemoveBundledApps = $removeApps
        RemoveDiscord = $uninstallDiscord
        LockChromeDownloads = $lockDownloads
        CheckWindowsUpdates = $checkUpdates
        LanIPAddress = [string]$lan.IPAddress
        LanInterfaceAlias = $lan.InterfaceAlias
        LanPrefixLength = $lan.PrefixLength
    }
}

function Test-JindaSystemPowerShell7 {
    $programFiles = if ($env:ProgramW6432) { $env:ProgramW6432 } else { $env:ProgramFiles }
    $installRoot = (Join-Path $programFiles 'PowerShell') + '\'
    return [bool](Get-JindaPowerShellCandidates | Where-Object {
        $_.Version.Major -eq 7 -and $_.Path.StartsWith($installRoot, [StringComparison]::OrdinalIgnoreCase)
    } | Select-Object -First 1)
}

function Install-JindaWinRMPowerShell7 {
    $winget = Get-Command -Name 'winget.exe' -CommandType Application -ErrorAction Stop
    $architecture = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
    $nativeArchitecture = if ($architecture -eq 'ARM64') { 'arm64' } else { 'x64' }
    $PSNativeCommandUseErrorActionPreference = $false
    & $winget.Source install --id Microsoft.PowerShell --exact --source winget --installer-type wix --scope machine --architecture $nativeArchitecture --silent --accept-package-agreements --accept-source-agreements --disable-interactivity | Out-Host
    $code = $LASTEXITCODE
    if ($code -notin @(0, 3010)) {
        throw ('WinGet PowerShell 7 MSI installation failed (0x{0:X8}).' -f ($code -band 0xFFFFFFFFL))
    }
    if ($code -ne 0) { return 3010 }
    return 0
}

function Invoke-JindaInitialization {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param(
        [ValidateSet('US', 'USInternational')]
        [string]$Keyboard = 'USInternational',
        [switch]$RepairWinGet,
        [ValidateSet('Ask', 'Yes', 'No')][string]$RegisterWinGet = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$InstallApps = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$RemoteDesktop = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$PowerShellRemoting = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$OpenSSH = 'Ask',
        [string]$LanIPAddress,
        [string]$SshPublicKey,
        [ValidateSet('Ask', 'Yes', 'No')][string]$RemoveBundledApps = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$RemoveDiscord = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$InstallEssentialApps = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$CloseVSCodeForUpdate = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$InstallOptionalApps = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$InstallPowerShell7 = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$InstallTailscale = 'Ask',
        [string]$WindowsHelloStatus = 'Not checked',
        [ValidateSet('Ask', 'Yes', 'No')][string]$InstallProjectionPlayers = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$InstallYodeck = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$InstallXibo = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$InstallClamAV = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$LockChromeDownloads = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$CheckWindowsUpdates = 'Ask'
    )

    $ErrorActionPreference = 'Stop'
    if (-not $PSCmdlet.ShouldProcess('This PC', 'Install Jinda software and configure Windows')) { return 0 }

    Write-JindaWindowsVersion

    # The start command downloads one complete source archive. Children never prompt.
    $choices = @{
        InstallApps = $InstallApps
        InstallEssentialApps = $InstallEssentialApps
        CloseVSCodeForUpdate = $CloseVSCodeForUpdate
        InstallOptionalApps = $InstallOptionalApps
        InstallPowerShell7 = $InstallPowerShell7
        InstallProjectionPlayers = $InstallProjectionPlayers
        InstallYodeck = $InstallYodeck
        InstallXibo = $InstallXibo
        InstallClamAV = $InstallClamAV
        RemoteDesktop = $RemoteDesktop
        PowerShellRemoting = $PowerShellRemoting
        OpenSSH = $OpenSSH
        RemoveBundledApps = $RemoveBundledApps
        RemoveDiscord = $RemoveDiscord
        LockChromeDownloads = $LockChromeDownloads
        CheckWindowsUpdates = $CheckWindowsUpdates
        LanIPAddress = $LanIPAddress
    }
    $options = Get-JindaSetupOptions @choices
    $configureUploadTailscale = $InstallTailscale -eq 'Yes'
    if ($InstallTailscale -eq 'Ask' -and (Test-JindaInteractiveConsole)) {
        $configureUploadTailscale = Read-JindaYesNo -Prompt 'Install Tailscale if needed and sign in before uploading DS218 logs?'
    }
    $openWin11Debloat = (Test-JindaDesktopSession) -and
        (Read-JindaYesNo -Prompt 'Open the interactive Win11Debloat tool in a separate window?')
    $installWinRMPowerShell7 = $false
    if ($options.PowerShellRemoting -and -not (Test-JindaSystemPowerShell7)) {
        if (Test-JindaInteractiveConsole) {
            $installWinRMPowerShell7 = Read-JindaYesNo -Prompt 'Install the system-wide 64-bit PowerShell 7 MSI required for WinRM?'
        }
        if (-not $installWinRMPowerShell7) {
            Write-Warning 'WinRM skipped because system-wide PowerShell 7 is unavailable and its installation was not selected.'
            $options.PowerShellRemoting = $false
        }
    }
    $registerExistingWinGet = $false
    $wingetAppsRequested = $installWinRMPowerShell7 -or $options.InstallEssentialApps -or $options.InstallOptionalApps -or $options.InstallPowerShell7 -or $options.InstallClamAV
    if ($wingetAppsRequested -and (Test-JindaWinGetRegistrationNeeded)) {
        if ($RegisterWinGet -ne 'Ask' -or (Test-JindaInteractiveConsole)) {
            $registerExistingWinGet = Read-JindaYesNo -Prompt 'Register WinGet for this Windows account?' -Choice $RegisterWinGet -Default $true
        }
        if (-not $registerExistingWinGet) {
            Write-Warning 'WinGet registration was not selected. Skipping WinGet apps and continuing setup.'
            if ($installWinRMPowerShell7) {
                $installWinRMPowerShell7 = $false
                $options.PowerShellRemoting = $false
            }
            $options.InstallEssentialApps = $false
            $options.InstallOptionalApps = $false
            $options.InstallPowerShell7 = $false
            $options.InstallClamAV = $false
            $options.CloseVSCodeForUpdate = $false
        }
    }
    $installAppsSelected = $options.InstallEssentialApps -or $options.InstallOptionalApps
    $wingetAppsSelected = $installWinRMPowerShell7 -or $installAppsSelected -or $options.InstallPowerShell7 -or $options.InstallClamAV
    $installSoftwareSelected = $installAppsSelected -or $options.InstallPowerShell7 -or $options.InstallClamAV -or $options.InstallYodeck -or $options.InstallXibo -or $options.OpenSSH

    $selectedActions = [ordered]@{
        'Install essential apps' = $options.InstallEssentialApps
        'Stop VS Code if needed for update' = $options.CloseVSCodeForUpdate
        'Install optional apps' = $options.InstallOptionalApps
        'Install or update PowerShell 7' = $options.InstallPowerShell7
        'Set up Tailscale for DS218 log uploads' = $configureUploadTailscale
        'Install Yodeck Player' = $options.InstallYodeck
        'Install Xibo Player' = $options.InstallXibo
        'Install ClamAV for on-demand scans' = $options.InstallClamAV
        'Enable Remote Desktop (RDP)' = $options.RemoteDesktop
        'Install system-wide PowerShell 7 for WinRM' = $installWinRMPowerShell7
        'Enable PowerShell remoting (WinRM)' = $options.PowerShellRemoting
        'Install OpenSSH' = $options.OpenSSH
        'Uninstall unwanted apps' = $options.RemoveBundledApps
        'Uninstall Discord' = $options.RemoveDiscord
        'Open Win11Debloat' = $openWin11Debloat
        'Restrict Chrome downloads to the Downloads folder' = $options.LockChromeDownloads
        'Check for Windows updates' = $options.CheckWindowsUpdates
        'Register WinGet for this Windows account' = $registerExistingWinGet
        'Repair WinGet' = ($RepairWinGet -and $wingetAppsSelected)
    }
    Write-Host ''
    Write-Host 'Setup choices'
    foreach ($action in $selectedActions.GetEnumerator()) {
        $answer = if ($action.Value) { 'Yes' } else { 'No' }
        Write-Host "  $($action.Key): $answer"
    }
    Write-Host "  Keyboard: $Keyboard"
    Write-Host "  Windows Hello: $WindowsHelloStatus"
    if ($options.LanIPAddress) {
        Write-Host ('  LAN for remote access: {0} - {1}/{2}' -f $options.LanInterfaceAlias, $options.LanIPAddress, $options.LanPrefixLength)
    }
    Write-Host ''

    if ($SshPublicKey -and -not $options.OpenSSH) {
        throw 'Select OpenSSH when providing -SshPublicKey.'
    }
    $folder = $PSScriptRoot
    $install = Join-Path $folder 'install-software.ps1'
    $config = Join-Path $folder 'set-windows-english.ps1'
    $requiredScripts = @($config)
    if ($installSoftwareSelected) { $requiredScripts = @($install, $config, (Join-Path $folder 'skip-apps.conf')) }
    foreach ($path in $requiredScripts) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
            throw "Incomplete script package: $path is missing. Use the new startup command from the GitHub README."
        }
    }
    Write-Host "Using scripts from GitHub package: $folder"

    $tailscaleCode = 0
    if ($configureUploadTailscale) {
        try { $tailscaleCode = Initialize-JindaUploadTailscale }
        catch { Write-Warning "Tailscale setup failed. Setup will continue: $($_.Exception.Message)" }
    }

    if ($options.RemoveDiscord) { Uninstall-JindaDiscord }

    if ($registerExistingWinGet) { Register-JindaExistingWinGet }
    if ($RepairWinGet -and $wingetAppsSelected) { Repair-JindaWinGet }

    $winrmPowerShellCode = 0
    if ($installWinRMPowerShell7) {
        try {
            $winrmPowerShellCode = Install-JindaWinRMPowerShell7
            if ($winrmPowerShellCode -eq 3010 -or -not (Test-JindaSystemPowerShell7)) {
                Write-Warning 'WinRM skipped. Once the system-wide PowerShell 7 MSI is ready, run setup again to enable WinRM.'
                $options.PowerShellRemoting = $false
            }
        }
        catch {
            Write-Warning "WinRM skipped because PowerShell 7 installation failed: $($_.Exception.Message)"
            $options.PowerShellRemoting = $false
        }
    }

    $installCode = 0
    if ($installSoftwareSelected) {
        $installArguments = @()
        if ($options.OpenSSH) {
            if (-not $SshPublicKey) {
                $SshPublicKey = 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIMeP3VEDigCWmNhjGp6BnNldtmax6GKg1Ge5xgJ5lGg salon-oss-admin'
            }
            $installArguments += @('-EnableOpenSSH', '-LanIPAddress', $options.LanIPAddress, '-SshPublicKey', $SshPublicKey)
        }
        if (-not $installAppsSelected) { $installArguments += '-SkipApps' }
        elseif (-not $options.InstallOptionalApps) { $installArguments += @('-AppGroup', 'Essential') }
        elseif (-not $options.InstallEssentialApps) { $installArguments += @('-AppGroup', 'Optional') }
        if ($options.InstallPowerShell7) { $installArguments += '-InstallPowerShell7' }
        if ($options.InstallYodeck) { $installArguments += '-InstallYodeck' }
        if ($options.InstallXibo) { $installArguments += '-InstallXibo' }
        if ($options.InstallClamAV) { $installArguments += '-InstallClamAV' }
        if ($options.CloseVSCodeForUpdate) { $installArguments += '-CloseVSCodeForUpdate' }
        Write-Host 'Step 1/2: installing the selected software components.'
        $installCode = Invoke-JindaChildProcess -Executable (Get-JindaPowerShell) -ScriptPath $install -ScriptArguments $installArguments -NonInteractive
        if ($installCode -notin @(0, 3010)) { throw "Software installation failed (exit code $installCode). Configuration has not started." }
    }
    elseif (-not $wingetAppsSelected) { Write-Host 'Software installation and any WinGet repair have been skipped as requested.' }

    # Let software installation and the optional bundled-app removal finish before Win11Debloat can modify apps.
    if ($openWin11Debloat -and -not $options.RemoveBundledApps) { Start-JindaWin11Debloat }

    # PowerShell may have just been installed or upgraded; select it again.
    Write-Host 'Step 2/2: configuring Windows.'
    $configArguments = @('-Keyboard', $Keyboard)
    if ($options.RemoteDesktop) { $configArguments += '-EnableRemoteDesktop' }
    if ($options.PowerShellRemoting) { $configArguments += '-EnableWinRM' }
    if ($options.RemoveBundledApps) { $configArguments += '-RemoveBundledApps' }
    if ($options.LockChromeDownloads) { $configArguments += '-LockChromeDownloads' }
    if ($options.RemoteDesktop -or $options.PowerShellRemoting) {
        $configArguments += @('-LanIPAddress', $options.LanIPAddress)
    }
    $configCode = Invoke-JindaChildProcess -Executable (Get-JindaPowerShell) -ScriptPath $config -ScriptArguments $configArguments -NonInteractive
    if ($configCode -notin @(0, 3010)) { throw "Windows configuration failed (exit code $configCode)." }
    if ($openWin11Debloat -and $options.RemoveBundledApps) { Start-JindaWin11Debloat }

    Write-Host ''
    Write-JindaWindowsUpdateStatus -CheckForUpdates:$options.CheckWindowsUpdates
    Write-Host ''
    Write-JindaWindowsVersion -IncludeSupport

    if ($tailscaleCode -eq 3010 -or $winrmPowerShellCode -eq 3010 -or $installCode -eq 3010 -or $configCode -eq 3010) {
        Write-Host 'Jinda setup completed. Restart Windows to apply the changes.'
        return 3010
    }
    Write-Host 'Jinda setup completed.'
    return 0
}

# Dot-sourcing defines functions only, for tests.
if ($MyInvocation.InvocationName -ne '.') {
    $startupLog = $null
    $startupTranscript = $false
    $exitCode = 1
    try {
        if (-not $RuntimeReady) { Write-Host "Jinda init 1.7.0 | Last modified: 2026-12-16 12:31:06 +01:00" }
        if (-not $RuntimeReady -and -not $WhatIfPreference) {
            try { Initialize-JindaUploadCredential }
            catch { Write-Warning "Could not save the DS218 upload credential: $($_.Exception.Message)" }
            try {
                $startupFolder = Join-Path $env:LOCALAPPDATA 'JindaOperations\Logs'
                New-Item -ItemType Directory -Path $startupFolder -Force -ErrorAction Stop | Out-Null
                $startupLog = Join-Path $startupFolder ("init-startup-{0}-{1}.log" -f (Get-Date -Format 'yyyyMMdd-HHmmss'), $PID)
                Start-Transcript -LiteralPath $startupLog -ErrorAction Stop | Out-Null
                $startupTranscript = $true
            } catch {
                $startupLog = $null
                Write-Warning "Could not start the pre-UAC log: $($_.Exception.Message)"
            }
        }
        if (-not $RuntimeReady -and -not $WhatIfPreference -and
            (Read-JindaYesNo -Prompt 'Turn off the six Windows Recommendations & offers settings for the current user?' -Choice $DisableRecommendationsAndOffers)) {
            Disable-JindaRecommendationsAndOffers
        }
        if (-not $RuntimeReady -and -not $WhatIfPreference -and $RemoveDiscord -ne 'No' -and
            (Test-JindaDiscordInstalled -Scope user)) {
            if (Read-JindaYesNo -Prompt 'Uninstall Discord for the current Windows user?' -Choice $RemoveDiscord) {
                Uninstall-JindaDiscord -Scope user
                $RemoveDiscord = 'Yes'
            } else {
                $RemoveDiscord = 'No'
            }
        }
        # Keep PIN enrollment in the original desktop user's context before any UAC relaunch.
        if (-not $RuntimeReady) {
            $pinSetupStatus = Invoke-JindaWindowsHelloPinSetup -Choice $WindowsHelloPin -WhatIf:$WhatIfPreference
            if ($pinSetupStatus) { $WindowsHelloStatus = $pinSetupStatus }
        }
        $scriptArguments = @('-Keyboard', $Keyboard, '-InstallApps', $InstallApps, '-RemoteDesktop', $RemoteDesktop, '-PowerShellRemoting', $PowerShellRemoting, '-OpenSSH', $OpenSSH)
        if ($WindowsHelloStatus -ne 'Not checked') { $scriptArguments += @('-WindowsHelloStatus', $WindowsHelloStatus) }
        if ($InstallEssentialApps -ne 'Ask') { $scriptArguments += @('-InstallEssentialApps', $InstallEssentialApps) }
        if ($CloseVSCodeForUpdate -ne 'Ask') { $scriptArguments += @('-CloseVSCodeForUpdate', $CloseVSCodeForUpdate) }
        if ($InstallOptionalApps -ne 'Ask') { $scriptArguments += @('-InstallOptionalApps', $InstallOptionalApps) }
        if ($InstallPowerShell7 -ne 'Ask') { $scriptArguments += @('-InstallPowerShell7', $InstallPowerShell7) }
        if ($InstallTailscale -ne 'Ask') { $scriptArguments += @('-InstallTailscale', $InstallTailscale) }
        if ($InstallProjectionPlayers -ne 'Ask') { $scriptArguments += @('-InstallProjectionPlayers', $InstallProjectionPlayers) }
        if ($InstallYodeck -ne 'Ask') { $scriptArguments += @('-InstallYodeck', $InstallYodeck) }
        if ($InstallXibo -ne 'Ask') { $scriptArguments += @('-InstallXibo', $InstallXibo) }
        if ($InstallClamAV -ne 'Ask') { $scriptArguments += @('-InstallClamAV', $InstallClamAV) }
        if ($RemoveBundledApps -ne 'Ask') { $scriptArguments += @('-RemoveBundledApps', $RemoveBundledApps) }
        if ($RemoveDiscord -ne 'Ask') { $scriptArguments += @('-RemoveDiscord', $RemoveDiscord) }
        if ($LockChromeDownloads -ne 'Ask') { $scriptArguments += @('-LockChromeDownloads', $LockChromeDownloads) }
        if ($CheckWindowsUpdates -ne 'Ask') { $scriptArguments += @('-CheckWindowsUpdates', $CheckWindowsUpdates) }
        if ($RepairWinGet) { $scriptArguments += '-RepairWinGet' }
        if ($RegisterWinGet -ne 'Ask') { $scriptArguments += @('-RegisterWinGet', $RegisterWinGet) }
        if ($LanIPAddress) { $scriptArguments += @('-LanIPAddress', $LanIPAddress) }
        if ($SshPublicKey) { $scriptArguments += @('-SshPublicKey', $SshPublicKey) }
        if ($startupTranscript) {
            Stop-Transcript | Out-Null
            $startupTranscript = $false
        }
        $exitCode = Invoke-JindaManagedScript -ScriptPath $PSCommandPath -ScriptArguments $scriptArguments -RuntimeReady:$RuntimeReady -WhatIf:$WhatIfPreference -Work {
            $setup = @{
                Keyboard = $Keyboard
                RepairWinGet = $RepairWinGet
                RegisterWinGet = $RegisterWinGet
                InstallApps = $InstallApps
                InstallEssentialApps = $InstallEssentialApps
                CloseVSCodeForUpdate = $CloseVSCodeForUpdate
                InstallOptionalApps = $InstallOptionalApps
                InstallPowerShell7 = $InstallPowerShell7
                InstallTailscale = $InstallTailscale
                InstallProjectionPlayers = $InstallProjectionPlayers
                InstallYodeck = $InstallYodeck
                InstallXibo = $InstallXibo
                InstallClamAV = $InstallClamAV
                RemoteDesktop = $RemoteDesktop
                PowerShellRemoting = $PowerShellRemoting
                OpenSSH = $OpenSSH
                RemoveBundledApps = $RemoveBundledApps
                RemoveDiscord = $RemoveDiscord
                LockChromeDownloads = $LockChromeDownloads
                CheckWindowsUpdates = $CheckWindowsUpdates
                LanIPAddress = $LanIPAddress
                SshPublicKey = $SshPublicKey
                WindowsHelloStatus = $WindowsHelloStatus
            }
            Invoke-JindaInitialization @setup
        }
    }
    catch {
        Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
        if ($startupLog -and -not $startupTranscript) {
            Add-Content -LiteralPath $startupLog -Value "ERROR: $($_.Exception.Message)" -ErrorAction SilentlyContinue
        }
    }
    finally {
        if ($startupTranscript) { Stop-Transcript -ErrorAction SilentlyContinue | Out-Null }
        if ($startupLog) { Publish-JindaSetupLog -Path $startupLog }
    }
    exit $exitCode
}
