#Requires -Version 5.1
# Auteur: Alexander (eerste Git-commit), Codex (AI) (deze wijziging)
# Datum aanmaak: 2026-10-11
# Laatste wijziging: 2026-12-19
# Doel: Jinda-installatie en optionele Windows-configuratie starten.
# AI-chatnaam: Onbekend
# AI-chatlink: Onbekend
# Wijzigingshistorie:
# 2026-12-19 - Voeg een optionele dagelijkse TeamViewer-update toe - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-19 - Lees afwezig Chrome-webappbeleid zonder fout bij de eerste uitvoering - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-19 - Verberg Aanbevolen in Start en open de Jinda-agenda als Chrome-webapp op touch-plan-pc’s - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-19 - Open de salonagenda in een gemaximaliseerd Chrome-venster met browserbalk, ook bij aanmelden - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-19 - Stel Chrome voor salon in op Engels en schakel vertaalmeldingen uit - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-19 - Toon het pictogram voor het aanraaktoetsenbord altijd in de taakbalk - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-19 - Richt de taakbalk van het salon-account in met de Jinda-agenda en verberg het zoekvak - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-18 - Ruim ook snelkoppelingen op het gedeelde bureaublad op - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-18 - Voeg de touch-plan-pc-keuze voor schermtoetsenbord, voeding en salon-snelkoppelingen toe - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Toon ook de beheerde wifi-SSH-regel van Heesch in het toegangsoverzicht - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Configureer het lokale salon-account zonder Windows-wachtwoord - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Bied een lokaal salon-account met automatisch aanmelden en de Jinda-agenda in Chrome aan - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Toon de gevonden PowerShell 7-installatie in de installatievraag - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Toon releasekanaal en installatietype in de PowerShell 7-installatievraag - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Controleer het DS218-apparaatcredential vóór Tailscale-voorbereiding - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Toon de actieve PowerShell-versie bij de keuze om PowerShell 7 te installeren - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Toon bij start de PowerShell-versie, het releasekanaal en het installatietype - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Bied Remote Computer ID aan voor de aangemelde gebruiker met computernaam onderin en start bij aanmelden - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Configureer gekozen RDP en WinRM vóór de installatie van OpenSSH - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Bied verwijdering van PowerShell 7 uit de Store aan na controle van de systeembrede LTS-MSI - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Gebruik vooraf geplaatste uploadgegevens zonder prompt en controleer de HTTPS-route vóór Tailscale-aanmelding - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Bied uitschakelen van automatisch slapen op netstroom aan als Y/N/O-stap - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Selecteer voor WinRM het geregistreerde MSI-pakket van PowerShell 7.6 LTS en deel de voortgangsweergave - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Publiceer een voortgangsbalk voor de installatie van OpenSSH via DISM - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Bereid DS218-logupload voor voordat de setupvragen beginnen - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Publiceer OpenSSH-herstel via ingebouwde DISM bij een registratiefout - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Benoem de scriptuitvoering en de actieve stap in console en log - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Toon achteraf de RDP-, SSH- en WinRM-status en de beheerde inkomende regels - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Lees de NAS-uploadreferentie uit beveiligde apparaatopslag zonder setupvraag - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Laat O uitsluitend de gekozen installatiestap uitvoeren - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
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
Start Jinda setup, prepare log uploads, collect choices, then install and configure Windows.
.DESCRIPTION
Requests administrator privileges when needed and prepares HTTPS log upload before the setup choices.
Uses the companion scripts from the same GitHub ZIP package and selects PowerShell again
after the optional software installation.
Setup uploads logs over HTTPS to the DS218, including single-step runs and failures, and keeps a local copy.
An administrator provisions the device credential separately with Set-JindaMachineUploadCredential.
If the credential is missing or rejected, setup keeps the local transcript and continues without a credential prompt.
Setup also accepts existing per-user credentials in %LOCALAPPDATA%\JindaOperations\JindaLogs.credential.xml.
Interactive setup can open Win11Debloat in a separate window without waiting for it.
At each setup choice, O selects only that step and clears the earlier selections.
The final report shows the remote access services, listener addresses and inbound rules managed by setup.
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
Accepted for older start commands. Setup prepares Tailscale for DS218 log uploads automatically.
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
Ask (default), Yes or No. Enables Windows PowerShell remoting (WinRM). Offers the system-wide PowerShell 7.6 LTS MSI if needed.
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
.PARAMETER RemoveStorePowerShell7
Ask (default), Yes or No. Removes the stable Store app for all users after the system-wide PowerShell 7.6 LTS MSI passes a startup check.
.PARAMETER InstallRemoteComputerId
Ask (default), Yes or No. Shows the computer name at the bottom right and starts the app when the current user signs in.
.PARAMETER KeepPcOnline
Ask (default), Yes or No. Prevents the PC from sleeping due to inactivity on AC power. The question defaults to No.
.PARAMETER ConfigureTouchPlanPc
Ask (default), Yes, No or Only. Configures the salon touch keyboard and calendar taskbar, tidies the salon and public desktops, and disables idle display and sleep timeouts.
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
    [Parameter(DontShow = $true)][ValidateSet('Ask', 'Yes', 'No')][string]$InstallTailscale = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$WindowsHelloPin = 'Ask',
    [Parameter(DontShow = $true)]
    [ValidateSet('Not checked', 'Skipped', 'No desktop session', 'Already available', 'Unavailable', 'Settings opened', 'Error')]
    [string]$WindowsHelloStatus = 'Not checked',
    [Parameter(DontShow = $true)][switch]$RuntimeReady,
    [Parameter(DontShow = $true)][string]$SetupPlan,
    [Parameter(DontShow = $true)][ValidateSet('Prepare', 'Publish')][string]$LogUploadStage,
    [Parameter(DontShow = $true)][string]$StartupLogPath,
    [ValidateSet('Ask', 'Yes', 'No')][string]$DisableRecommendationsAndOffers = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$RemoveDiscord = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$InstallProjectionPlayers = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$InstallYodeck = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$InstallXibo = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$InstallClamAV = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$LockChromeDownloads = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$CheckWindowsUpdates = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$RemoveStorePowerShell7 = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$InstallRemoteComputerId = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$KeepPcOnline = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No')][string]$ConfigureSalonCalendar = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No', 'Only')][string]$ConfigureTouchPlanPc = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No', 'Only')][string]$ScheduleTeamViewerUpdate = 'Ask'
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

function Get-JindaPowerShellMsiPaths {
    $machine = [Microsoft.Win32.RegistryKey]::OpenBaseKey('LocalMachine', 'Registry64')
    try {
        $versions = $machine.OpenSubKey('SOFTWARE\Microsoft\PowerShellCore\InstalledVersions')
        if (-not $versions) { return }
        try {
            foreach ($name in $versions.GetSubKeyNames()) {
                $entry = $versions.OpenSubKey($name)
                if (-not $entry) { continue }
                try {
                    $location = [string]$entry.GetValue('InstallLocation', '')
                    $productCode = [string]$entry.GetValue('ProductCode', '')
                    if ($location -match '^[A-Za-z]:\\' -and $location -notmatch '[\\/]WindowsApps[\\/]' -and
                        $productCode -match '^\{[a-fA-F0-9-]{36}\}$') {
                        Join-Path $location 'pwsh.exe'
                    }
                }
                finally { $entry.Dispose() }
            }
        }
        finally { $versions.Dispose() }
    }
    finally { $machine.Dispose() }
}

function Get-JindaPowerShellCandidates {
    param([string[]]$CandidatePaths)

    $paths = $CandidatePaths
    if (-not $PSBoundParameters.ContainsKey('CandidatePaths')) {
        $paths = @(Join-Path $PSHOME 'pwsh.exe')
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

function Get-JindaWinRMPowerShellMinimumVersion {
    return [version]'7.6.11'
}

function Get-JindaWinRMPowerShellRuntime {
    $paths = @(Get-JindaPowerShellMsiPaths)
    if (-not $paths.Count) { return }
    $minimum = Get-JindaWinRMPowerShellMinimumVersion
    Get-JindaPowerShellCandidates -CandidatePaths $paths | Where-Object {
        $_.Path -in $paths -and $_.Version.Major -eq 7 -and $_.Version.Minor -eq 6 -and $_.Version -ge $minimum
    } | Sort-Object Version -Descending | Select-Object -First 1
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

function Get-JindaPowerShellRuntimeDescription {
    param(
        $Version = $PSVersionTable.PSVersion,
        [string]$Path = (Get-JindaCurrentPowerShell)
    )

    if ($Version.Major -lt 6) { return "Windows PowerShell $Version (built into Windows)" }

    $channel = if ("$Version" -match '-') {
        'Preview'
    } elseif ($Version.Major -eq 7 -and $Version.Minor -in @(4, 6)) {
        'LTS'
    } else {
        'non-LTS'
    }

    $installation = 'installation type unknown'
    if ($Path -match '[\\/]WindowsApps[\\/]') {
        $installation = 'Store/MSIX'
    } else {
        try {
            if ($Path -in @(Get-JindaPowerShellMsiPaths)) { $installation = 'system-wide MSI' }
        } catch { Write-Verbose "Could not read PowerShell MSI registration: $($_.Exception.Message)" }
    }
    return "PowerShell $Version ($channel, $installation)"
}

function Write-JindaProgress {
    param([string]$Activity, [Diagnostics.Stopwatch]$Timer, [int]$Percent = -1)

    $barWidth = 20
    if ($Percent -lt 0) {
        $position = [int][Math]::Floor($Timer.Elapsed.TotalSeconds / 5) % $barWidth
        $bar = ('-' * $position) + '>' + ('-' * ($barWidth - $position - 1))
        $status = 'working'
    } else {
        $filled = [int][Math]::Floor($Percent * $barWidth / 100)
        $bar = ('=' * $filled) + ('-' * ($barWidth - $filled))
        $status = "$Percent%"
    }
    Write-Host "[PROGRESS] $Activity [$bar] $status | $($Timer.Elapsed.ToString('hh\:mm\:ss')) elapsed"
}

function Invoke-JindaStep {
    param([string]$StepLabel, [scriptblock]$Work)

    $stepStatus = if ($WhatIfPreference) { 'PLAN' } else { 'START' }
    Write-Host "[$stepStatus] $StepLabel"
    try { & $Work }
    catch {
        Write-Host "[FAILED] ${StepLabel}: $($_.Exception.Message)" -ForegroundColor Red
        throw
    }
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
    $mode = if ($Elevate) { 'administrator via UAC' } elseif ($NonInteractive) { 'non-interactive' } else { 'same console' }
    Write-Host ('[START] Launch {0} using "{1}" ({2})' -f (Split-Path -Leaf $ScriptPath), $Executable, $mode)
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

function Get-JindaMachineUploadCredentialPath {
    'HKLM:\SOFTWARE\JindaLogsUpload'
}

function Set-JindaMachineUploadCredentialAcl {
    param([Security.AccessControl.RegistrySecurity]$AclObject)

    $subkey = (Get-JindaMachineUploadCredentialPath).Substring('HKLM:\'.Length)
    $rights = [Security.AccessControl.RegistryRights]::ChangePermissions -bor
        [Security.AccessControl.RegistryRights]::TakeOwnership -bor [Security.AccessControl.RegistryRights]::ReadPermissions
    $key = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey(
        $subkey, [Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree, $rights
    )
    if (-not $key) { throw 'Could not open the DS218 device credential key to restrict access.' }
    try {
        if ($PSVersionTable.PSEdition -eq 'Desktop') { $key.SetAccessControl($AclObject) }
        else { [Microsoft.Win32.RegistryAclExtensions]::SetAccessControl($key, $AclObject) }
    }
    finally { $key.Dispose() }
}

function Set-JindaMachineUploadCredential {
    param([Parameter(Mandatory)][pscredential]$Credential)

    if (-not (Test-JindaAdministrator)) { throw 'Device credential provisioning requires an administrator.' }
    if ($Credential.UserName -notmatch '^[A-Za-z0-9._-]+$' -or $Credential.Password.Length -eq 0) {
        throw 'Enter a JindaLogs username and a non-empty password.'
    }

    $path = Get-JindaMachineUploadCredentialPath
    $administrator = [Security.Principal.SecurityIdentifier]::new('S-1-5-32-544')
    $system = [Security.Principal.SecurityIdentifier]::new('S-1-5-18')
    $acl = [Security.AccessControl.RegistrySecurity]::new()
    $acl.SetOwner($administrator)
    $acl.SetAccessRuleProtection($true, $false)
    foreach ($principal in @($administrator, $system)) {
        $rule = [Security.AccessControl.RegistryAccessRule]::new($principal, 'FullControl', 'Allow')
        $acl.AddAccessRule($rule)
    }
    if (-not (Test-Path -LiteralPath $path)) { New-Item -Path $path -ErrorAction Stop | Out-Null }
    Set-JindaMachineUploadCredentialAcl -AclObject $acl

    Add-Type -AssemblyName System.Security
    $record = @{ UserName = $Credential.UserName; Password = $Credential.GetNetworkCredential().Password }
    $payload = [Text.Encoding]::UTF8.GetBytes(($record | ConvertTo-Json -Compress))
    try {
        $encrypted = [Security.Cryptography.ProtectedData]::Protect($payload, $null, 'LocalMachine')
        New-ItemProperty -LiteralPath $path -Name 'Credential' -Value $encrypted -PropertyType Binary -Force -ErrorAction Stop | Out-Null
    }
    finally { [Array]::Clear($payload, 0, $payload.Length) }
}

function Get-JindaUploadCredential {
    if (Test-JindaAdministrator) {
        $machinePath = Get-JindaMachineUploadCredentialPath
        if (Test-Path -LiteralPath $machinePath) {
            $encrypted = Get-ItemPropertyValue -LiteralPath $machinePath -Name Credential -ErrorAction SilentlyContinue
            if ($encrypted) {
                Add-Type -AssemblyName System.Security
                $payload = [Security.Cryptography.ProtectedData]::Unprotect($encrypted, $null, 'LocalMachine')
                try {
                    $record = [Text.Encoding]::UTF8.GetString($payload) | ConvertFrom-Json -ErrorAction Stop
                    if ($record.UserName -notmatch '^[A-Za-z0-9._-]+$' -or -not $record.Password) {
                        throw 'The provisioned DS218 device credential is invalid.'
                    }
                    return [pscredential]::new($record.UserName, (ConvertTo-SecureString $record.Password -AsPlainText -Force))
                }
                finally { [Array]::Clear($payload, 0, $payload.Length) }
            }
        }
    }

    $credentialPath = Get-JindaUploadCredentialPath
    if (-not (Test-Path -LiteralPath $credentialPath -PathType Leaf)) {
        return
    }
    $credential = Import-Clixml -LiteralPath $credentialPath -ErrorAction Stop
    if ($credential -isnot [pscredential] -or $credential.UserName -notmatch '^[A-Za-z0-9._-]+$' -or
        $credential.Password.Length -eq 0) {
        throw 'The DS218 upload credential is invalid.'
    }
    return $credential
}

function Get-JindaLogEndpointArguments {
    @('--proto', '=https', '--noproxy', '*',
        '--resolve', 'jinda-logs.ds218ac.synology.me:443:100.111.212.67',
        'https://jinda-logs.ds218ac.synology.me/')
}

function Test-JindaLogEndpoint {
    $curl = Get-Command -Name curl.exe -CommandType Application -ErrorAction SilentlyContinue
    if (-not $curl) { return $false }
    $endpoint = Get-JindaLogEndpointArguments
    $PSNativeCommandUseErrorActionPreference = $false
    $status = & $curl.Source --disable --head --silent --output NUL --write-out '%{http_code}' `
        --connect-timeout 4 --max-time 5 @endpoint
    # The upload receiver returns 405 for HEAD after validating the TLS host and ingress.
    return ($LASTEXITCODE -eq 0 -and $status -eq '405')
}

function Send-JindaSetupLog {
    param([string]$Path, [string]$Name, [pscredential]$Credential)

    if (-not $Credential) { $Credential = Get-JindaUploadCredential }
    if (-not $Credential) { throw 'DS218 upload requires a provisioned credential on this PC.' }
    $pair = '{0}:{1}' -f $credential.UserName, $credential.GetNetworkCredential().Password
    $authorization = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($pair))
    $curl = Get-Command -Name curl.exe -CommandType Application -ErrorAction Stop
    $endpoint = Get-JindaLogEndpointArguments
    $curlConfig = 'header = "Authorization: Basic {0}"' -f $authorization
    $PSNativeCommandUseErrorActionPreference = $false
    $status = $curlConfig | & $curl.Source --disable --config - --silent --output NUL --write-out '%{http_code}' `
        --connect-timeout 4 --max-time 25 --header "X-Jinda-Log: $Name" --data-binary "@$Path" @endpoint
    if ($status -eq '401') {
        throw [UnauthorizedAccessException]::new('The DS218 rejected the upload credential (HTTP 401).')
    }
    if ($LASTEXITCODE -ne 0 -or $status -ne '201') {
        throw "DS218 log upload failed (curl $LASTEXITCODE, HTTP $status)."
    }
}

function Publish-JindaSetupLog {
    param([string]$Path)

    try {
        $credential = Get-JindaUploadCredential
        if (-not $credential) { throw 'The DS218 upload credential has not been provisioned on this PC.' }
        $addresses = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object {
            $_.AddressState -eq 'Preferred' -and $_.IPAddress -notmatch '^(127\.|169\.254\.|0\.)'
        } | Select-Object -ExpandProperty IPAddress -Unique | Sort-Object)
        $addressLabel = if ($addresses) { ($addresses | Select-Object -First 4) -join '_' } else { 'no-ipv4' }
        $computer = $env:COMPUTERNAME -replace '[^a-zA-Z0-9._-]', '_'
        $name = '{0}-{1}-{2}-{3}' -f $computer, $addressLabel, ([guid]::NewGuid().ToString('N')), (Split-Path -Leaf $Path)
        Send-JindaSetupLog -Path $Path -Name $name -Credential $credential
        Write-Host "NAS log saved: $name"
    }
    catch {
        Write-Warning "Could not save the log on the DS218. Local copy: $Path. $($_.Exception.Message)"
    }
}

function Publish-JindaStartupLog {
    param([string]$Path)

    try {
        $file = Get-Item -LiteralPath $Path -ErrorAction Stop
        if ($file -isnot [IO.FileInfo] -or $file.FullName -notmatch '^[A-Z]:\\.*\\JindaOperations\\Logs\\init-startup-\d{8}-\d{6}-\d+\.log$' -or
            ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw 'The startup log path does not identify a local Jinda setup transcript.'
        }
        Publish-JindaSetupLog -Path $file.FullName
    } catch { Write-Warning "Could not read the startup log for DS218 upload. Local path: $Path. $($_.Exception.Message)" }
}

function Invoke-JindaManagedScript {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param(
        [string]$ScriptPath,
        [string[]]$ScriptArguments = @(),
        [switch]$RuntimeReady,
        [switch]$WindowsPowerShell,
        [scriptblock]$Work,
        [string]$LogPrefix
    )
    $ErrorActionPreference = 'Stop'
    # WhatIf causes no elevation, download, log creation or settings changes.
    if (-not $PSCmdlet.ShouldProcess($env:COMPUTERNAME, "Run $(Split-Path -Leaf $ScriptPath) as administrator")) { return 0 }
    $executable = Get-JindaPowerShell -WindowsPowerShell:$WindowsPowerShell
    $administrator = Test-JindaAdministrator
    if (-not $administrator -or (Get-JindaCurrentPowerShell) -ne $executable) {
        if ($RuntimeReady) { throw 'The relaunched process does not have the required administrator privileges or PowerShell version.' }
        return Invoke-JindaChildProcess -Executable $executable -ScriptPath $ScriptPath -ScriptArguments ($ScriptArguments + @('-RuntimeReady')) -Elevate:(-not $administrator)
    }
    $transcriptStarted = $false
    $logPath = $null
    try {
        $logFolder = Join-Path $env:LOCALAPPDATA 'JindaOperations\Logs'
        $null = New-Item -ItemType Directory -Path $logFolder -Force
        if (-not $LogPrefix) { $LogPrefix = [IO.Path]::GetFileNameWithoutExtension($ScriptPath) }
        $logName = '{0}-{1}-{2}.log' -f $LogPrefix, (Get-Date -Format 'yyyyMMdd-HHmmss'), $PID
        $logPath = Join-Path $logFolder $logName
        $null = Start-Transcript -LiteralPath $logPath -Force
        $transcriptStarted = $true
        Write-Host "Log file: $logPath"
        Write-Host ('[START] {0} | {1} | administrator' -f
            (Split-Path -Leaf $ScriptPath), (Get-JindaPowerShellRuntimeDescription))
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
    try { return [bool](Get-AppxPackage -AllUsers -Name Microsoft.DesktopAppInstaller -ErrorAction Stop) }
    catch {
        # A standard account cannot enumerate other profiles. Offer registration rather than blocking setup before UAC.
        if (-not (Test-JindaAdministrator)) { return $true }
        throw
    }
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
        [bool]$Default = $false,
        [switch]$AllowOnly
    )
    if ($Choice -ne 'Ask') { return ($Choice -eq 'Yes') }
    $hint = if ($Default) { '[Y/n]' } else { '[y/N]' }
    if ($AllowOnly) { $hint = $hint.Insert($hint.Length - 1, '/o') }
    while ($true) {
        $answer = ([string](Read-Host "$Prompt $hint")).Trim().ToLowerInvariant()
        if ($answer -eq '') { return $Default }
        if ($answer -in @('y', 'yes', 'j', 'ja')) { return $true }
        if ($answer -in @('n', 'no', 'nee')) { return $false }
        if ($AllowOnly -and $answer -in @('o', 'only', 'only this step')) { return 'Only' }
        Write-Host $(if ($AllowOnly) { 'Please enter y, n or o.' } else { 'Please enter y or n.' })
    }
}

function Set-JindaOnlyStep {
    param($Options, [string]$Step)

    foreach ($property in $Options.PSObject.Properties) {
        if ($property.Value -is [bool]) { $property.Value = $property.Name -eq $Step }
    }
    $Options.OnlyStep = $Step
}

function Read-JindaSetupChoice {
    param(
        $Options, [string]$Step, [string]$Prompt, [string]$Choice = 'Ask',
        [bool]$Default = $false, [string]$WithinGroup
    )
    if ($Options.OnlyStep -and $Options.OnlyStep -ne $WithinGroup) { return }
    $answer = Read-JindaYesNo -Prompt $Prompt -Choice $Choice -Default $Default -AllowOnly
    if ('Only' -eq $answer) {
        Set-JindaOnlyStep -Options $Options -Step $Step
        Write-Host "Only this step will run. $Prompt"
    }
    else { $Options.$Step = [bool]$answer }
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

function Save-JindaDownloadWithProgress {
    param([uri]$Uri, [string]$Path, [string]$Activity, [string[]]$RedirectHosts = @())

    Add-Type -AssemblyName System.Net.Http
    $handler = [Net.Http.HttpClientHandler]::new()
    $handler.AllowAutoRedirect = $false
    $client = [Net.Http.HttpClient]::new($handler)
    $deadline = [Threading.CancellationTokenSource]::new([TimeSpan]::FromMinutes(5))
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $nextReport = 5
    Write-JindaProgress $Activity $timer
    try {
        $allowedHosts = @($Uri.Host) + $RedirectHosts
        $current = $Uri
        for ($hop = 0; $hop -le 3; $hop++) {
            if ($current.Scheme -ne 'https' -or $current.Port -ne 443 -or $current.UserInfo -or $current.Host -notin $allowedHosts) {
                throw "Unexpected download destination: $($current.Host)."
            }
            $request = $client.GetAsync($current, [Net.Http.HttpCompletionOption]::ResponseHeadersRead, $deadline.Token)
            while (-not $request.Wait(250)) {
                if ($timer.Elapsed.TotalSeconds -ge $nextReport) {
                    Write-JindaProgress $Activity $timer
                    $nextReport = $timer.Elapsed.TotalSeconds + 5
                }
            }
            $response = $request.GetAwaiter().GetResult()
            try {
                if ([int]$response.StatusCode -in @(301, 302, 303, 307, 308) -and $response.Headers.Location) {
                    if ($RedirectHosts.Count -eq 0) { throw 'Unexpected installer download redirect.' }
                    $current = [uri]::new($current, $response.Headers.Location)
                    continue
                }
                $null = $response.EnsureSuccessStatusCode()
                $length = $response.Content.Headers.ContentLength
                $inputStream = $response.Content.ReadAsStreamAsync().GetAwaiter().GetResult()
                $buffer = [byte[]]::new(65536)
                $written = 0L
                $percent = -1
                $outputStream = [IO.File]::Open($Path, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write)
                try {
                    do {
                        $read = $inputStream.ReadAsync($buffer, 0, $buffer.Length, $deadline.Token)
                        while (-not $read.Wait(250)) {
                            if ($timer.Elapsed.TotalSeconds -ge $nextReport) {
                                Write-JindaProgress $Activity $timer $percent
                                $nextReport = $timer.Elapsed.TotalSeconds + 5
                            }
                        }
                        $count = $read.GetAwaiter().GetResult()
                        if ($count) {
                            $outputStream.Write($buffer, 0, $count)
                            $written += $count
                        }
                        if ($length -gt 0) { $percent = [Math]::Min(99, [Math]::Floor(100.0 * $written / $length)) }
                        if ($timer.Elapsed.TotalSeconds -ge $nextReport) {
                            Write-JindaProgress $Activity $timer $percent
                            $nextReport = $timer.Elapsed.TotalSeconds + 5
                        }
                    } while ($count -gt 0)
                    if ($length -gt 0 -and $written -ne $length) { throw 'The installer download is incomplete.' }
                }
                finally { $outputStream.Dispose() }
                Write-JindaProgress $Activity $timer 100
                return
            }
            finally { $response.Dispose() }
        }
        throw 'Too many installer download redirects.'
    }
    finally { $deadline.Dispose(); $client.Dispose() }
}

function Invoke-JindaMsiWithProgress {
    param([string]$Path, [string]$Activity, [string]$Properties)

    $systemDirectory = if ([Environment]::Is64BitProcess) { 'System32' } else { 'Sysnative' }
    $msiexec = Join-Path $env:WINDIR "$systemDirectory\msiexec.exe"
    $timer = [Diagnostics.Stopwatch]::StartNew()
    Write-JindaProgress $Activity $timer
    $process = Start-Process -FilePath $msiexec -ArgumentList "/i ""$Path"" /qn /norestart $Properties" -WindowStyle Hidden -PassThru -ErrorAction Stop
    try {
        while (-not $process.WaitForExit(5000)) { Write-JindaProgress $Activity $timer }
        $code = $process.ExitCode
        if ($code -in @(0, 3010)) { Write-JindaProgress $Activity $timer 100 }
        return $code
    }
    finally { $process.Dispose() }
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
        Save-JindaDownloadWithProgress -Uri $uri -Path $installer -Activity 'Download Tailscale'
        if ((Get-FileHash -LiteralPath $installer -Algorithm SHA256).Hash -ne $package.Sha256) {
            throw 'The Tailscale installer does not match the published SHA-256.'
        }
        $code = Invoke-JindaMsiWithProgress -Path $installer -Activity 'Install Tailscale'
        if ($code -notin @(0, 3010)) { throw "Tailscale MSI installation failed (exit code $code)." }
        return $code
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

function Get-JindaUploadTailscaleStatus {
    param([string]$Path)

    for ($attempt = 1; $attempt -le 3; $attempt++) {
        try { return Get-JindaTailscaleStatus $Path }
        catch {
            if ($attempt -eq 3) { throw }
            Start-Sleep -Seconds 2
        }
    }
}

function Connect-JindaUploadTailscale {
    param([string]$Path, [switch]$NewInstall)

    $status = Get-JindaUploadTailscaleStatus $Path
    if ($status.BackendState -eq 'Running') {
        Write-Host 'Tailscale is already connected. Keeping the current tailnet.'
        return
    }

    $arguments = @('up', '--json', '--timeout=5s')
    if ($NewInstall) { $arguments += @('--accept-dns=false', '--accept-routes=false') }
    $result = Invoke-JindaTailscaleCli $Path $arguments
    $status = Get-JindaUploadTailscaleStatus $Path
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
            Write-JindaProgress 'Wait for Tailscale sign-in' $timer
            Start-Sleep -Seconds 3
            $status = Get-JindaUploadTailscaleStatus $Path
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

function Invoke-JindaLogUploadPreparation {
    param([string]$ScriptPath, [string]$Build, [switch]$RuntimeReady)

    Invoke-JindaManagedScript -ScriptPath $ScriptPath -ScriptArguments @('-LogUploadStage', 'Prepare') -RuntimeReady:$RuntimeReady -LogPrefix 'init-upload' -Work {
        Write-Host $Build
        Write-Host '[START] Prepare Tailscale and HTTPS log upload to the DS218'
        if (-not (Get-JindaUploadCredential)) {
            throw "No DS218 upload credential is available for $env:COMPUTERNAME. An administrator can provision this device with Set-JindaMachineUploadCredential."
        }
        if (Test-JindaLogEndpoint) {
            Write-Host 'The DS218 is reachable over HTTPS.'
            return 0
        }
        Initialize-JindaUploadTailscale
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
        $timer = [Diagnostics.Stopwatch]::StartNew()
        Write-JindaProgress 'Check for Windows updates' $timer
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
            Write-JindaProgress 'Check for Windows updates' $timer 100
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

function Install-JindaRemoteComputerId {
    $folder = Join-Path $env:LOCALAPPDATA 'Programs\RemoteComputerID'
    $binary = Join-Path $folder 'RemoteComputerID.exe'
    $sha256 = 'A4FD897833492389BB505D1E317212DF1900247ABD4AC4C95084EE18C95D31CF'
    if (-not (Test-Path -LiteralPath $binary -PathType Leaf) -or
        (Get-FileHash -LiteralPath $binary -Algorithm SHA256 -ErrorAction Stop).Hash -ne $sha256) {
        New-Item -Path $folder -ItemType Directory -Force -ErrorAction Stop | Out-Null
        $download = Join-Path $folder ("RemoteComputerID-{0}.download" -f [guid]::NewGuid().ToString('N'))
        try {
            $uri = 'https://github.com/SimonHolden/remote-computer-id/releases/download/v1.1.6/RemoteComputerID.exe'
            Save-JindaDownloadWithProgress -Uri $uri -Path $download -Activity 'Download Remote Computer ID 1.1.6' `
                -RedirectHosts @('release-assets.githubusercontent.com', 'objects.githubusercontent.com')
            if ((Get-FileHash -LiteralPath $download -Algorithm SHA256 -ErrorAction Stop).Hash -ne $sha256) {
                throw 'Remote Computer ID does not match the SHA-256 published by GitHub.'
            }
            if (Test-Path -LiteralPath $binary -PathType Leaf) {
                [IO.File]::Replace($download, $binary, [NullString]::Value)
            } else {
                [IO.File]::Move($download, $binary)
            }
        } finally {
            if (Test-Path -LiteralPath $download -PathType Leaf) {
                Remove-Item -LiteralPath $download -ErrorAction SilentlyContinue
            }
        }
    }

    $settingsFolder = Join-Path $env:APPDATA 'RemoteComputerID'
    $settingsFile = Join-Path $settingsFolder 'settings.ini'
    New-Item -Path $settingsFolder -ItemType Directory -Force -ErrorAction Stop | Out-Null
    $settings = @()
    if (Test-Path -LiteralPath $settingsFile -PathType Leaf) {
        $settings = @(Get-Content -LiteralPath $settingsFile -ErrorAction Stop | Where-Object {
            $_ -notmatch '^\s*(Text|Position|OnlyInRemote|AllScreens|Visible|AutoUpdate)\s*='
        })
    }
    # A single screen prevents the app from adding a screen number to the computer name.
    $settings += @('Text={COMPUTERNAME}', 'Position=BottomRight', 'OnlyInRemote=False',
        'AllScreens=False', 'Visible=True', 'AutoUpdate=False')
    Set-Content -LiteralPath $settingsFile -Value $settings -Encoding UTF8 -ErrorAction Stop

    $runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
    if (-not (Test-Path -LiteralPath $runKey)) { New-Item -Path $runKey -Force -ErrorAction Stop | Out-Null }
    New-ItemProperty -LiteralPath $runKey -Name 'RemoteComputerID' -PropertyType String `
        -Value ('"{0}"' -f $binary) -Force -ErrorAction Stop | Out-Null
    Write-Host 'Remote Computer ID will show the computer name at the next sign-in for this Windows account.'
}

function Initialize-JindaSalonAutoLogonType {
    if ('JindaSalonAutoLogon' -as [type]) { return }
    Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;

public static class JindaSalonAutoLogon {
    [StructLayout(LayoutKind.Sequential)]
    private struct LsaString {
        public ushort Length, MaximumLength;
        public IntPtr Buffer;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct ObjectAttributes {
        public int Length;
        public IntPtr RootDirectory, ObjectName;
        public uint Attributes;
        public IntPtr SecurityDescriptor, SecurityQualityOfService;
    }

    [DllImport("advapi32.dll")]
    private static extern uint LsaOpenPolicy(IntPtr system, ref ObjectAttributes attributes,
        uint access, out IntPtr handle);
    [DllImport("advapi32.dll")]
    private static extern uint LsaStorePrivateData(IntPtr handle, ref LsaString name, IntPtr data);
    [DllImport("advapi32.dll")]
    private static extern uint LsaClose(IntPtr handle);
    [DllImport("advapi32.dll")]
    private static extern int LsaNtStatusToWinError(uint status);
    [DllImport("advapi32.dll")]
    private static extern uint LsaAddAccountRights(IntPtr handle, byte[] sid, LsaString[] rights, uint count);

    public static void RestrictToConsole(byte[] sid) {
        const uint createAccountAndLookupNames = 0x810;
        var attributes = new ObjectAttributes { Length = Marshal.SizeOf(typeof(ObjectAttributes)) };
        IntPtr policy;
        uint status = LsaOpenPolicy(IntPtr.Zero, ref attributes, createAccountAndLookupNames, out policy);
        if (status != 0) throw new Win32Exception(LsaNtStatusToWinError(status));
        var names = new[] { "SeDenyNetworkLogonRight", "SeDenyRemoteInteractiveLogonRight" };
        var rights = new LsaString[names.Length];
        try {
            for (int i = 0; i < names.Length; i++) {
                rights[i].Buffer = Marshal.StringToHGlobalUni(names[i]);
                rights[i].Length = (ushort)(names[i].Length * 2);
                rights[i].MaximumLength = (ushort)((names[i].Length + 1) * 2);
            }
            status = LsaAddAccountRights(policy, sid, rights, (uint)rights.Length);
            if (status != 0) throw new Win32Exception(LsaNtStatusToWinError(status));
        } finally {
            foreach (var right in rights) if (right.Buffer != IntPtr.Zero) Marshal.FreeHGlobal(right.Buffer);
            LsaClose(policy);
        }
    }

    public static void ClearStoredPassword() {
        const uint createSecret = 0x20;
        const uint objectNameNotFound = 0xC0000034;
        const string key = "DefaultPassword";
        IntPtr name = IntPtr.Zero, policy = IntPtr.Zero;
        try {
            var attributes = new ObjectAttributes { Length = Marshal.SizeOf(typeof(ObjectAttributes)) };
            uint status = LsaOpenPolicy(IntPtr.Zero, ref attributes, createSecret, out policy);
            if (status != 0) throw new Win32Exception(LsaNtStatusToWinError(status));
            name = Marshal.StringToHGlobalUni(key);
            var secretName = new LsaString {
                Buffer = name, Length = (ushort)(key.Length * 2), MaximumLength = (ushort)((key.Length + 1) * 2)
            };
            status = LsaStorePrivateData(policy, ref secretName, IntPtr.Zero);
            if (status != 0 && status != objectNameNotFound) throw new Win32Exception(LsaNtStatusToWinError(status));
        } finally {
            if (policy != IntPtr.Zero) LsaClose(policy);
            if (name != IntPtr.Zero) Marshal.FreeHGlobal(name);
        }
    }
}
'@ -ErrorAction Stop
}

function Get-JindaSalonCalendarLaunch {
    param([string]$ProfilePath)

    $chrome = foreach ($root in @($env:ProgramW6432, $env:ProgramFiles, ${env:ProgramFiles(x86)}) | Select-Object -Unique) {
        if (-not $root) { continue }
        $candidate = Join-Path $root 'Google\Chrome\Application\chrome.exe'
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { $candidate; break }
    }
    if (-not $chrome) { throw 'Install Google Chrome for all users before setting up the salon calendar or touch plan PC.' }

    $calendar = 'https://jinda-massage.nl/wp-admin/admin.php?page=wpamelia-calendar#/calendar'
    $appId = 'dmmcdghkhinfplpdeefocimdncmeldgc'
    $arguments = "--start-maximized --no-first-run --no-default-browser-check --app=`"$calendar`""
    if ($ProfilePath) {
        $profile = Join-Path $ProfilePath 'AppData\Local\Google\Chrome\User Data\Default\Web Applications'
        $app = Join-Path $profile "_crx_$appId"
        if (Test-Path -LiteralPath $app -PathType Container) {
            $arguments = "--start-maximized --profile-directory=Default --app-id=$appId"
            $proxy = Join-Path (Split-Path -Parent $chrome) 'chrome_proxy.exe'
            if (Test-Path -LiteralPath $proxy -PathType Leaf) { $chrome = $proxy }
        }
    }
    [pscustomobject]@{ Executable = $chrome; Arguments = $arguments; CalendarUrl = $calendar }
}

function Set-JindaSalonCalendarTask {
    param($Launch, [string]$Sid)

    $name = 'Jinda Salon Calendar'
    $path = '\'
    $user = "$env:COMPUTERNAME\salon"
    $action = New-ScheduledTaskAction -Execute $Launch.Executable -Argument $Launch.Arguments
    $existing = Get-ScheduledTask -TaskName $name -TaskPath $path -ErrorAction SilentlyContinue
    if ($existing) {
        if ($existing.Principal.UserId -notin @('salon', $user, $Sid)) {
            throw 'The existing Jinda Salon Calendar task belongs to another account.'
        }
        Set-ScheduledTask -TaskName $name -TaskPath $path -Action $action | Out-Null
        return
    }

    $trigger = New-ScheduledTaskTrigger -AtLogOn -User $user
    $principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Limited
    $settings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([timespan]::Zero) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
    Register-ScheduledTask -TaskName $name -TaskPath $path -Action $action -Trigger $trigger -Principal $principal -Settings $settings | Out-Null
}

function Set-JindaSalonCalendar {
    $ErrorActionPreference = 'Stop'
    if (-not (Test-JindaAdministrator)) { throw 'Salon calendar setup requires administrator privileges.' }
    $launch = Get-JindaSalonCalendarLaunch

    $winlogon = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
    $current = Get-ItemProperty -LiteralPath $winlogon
    if ($current.AutoAdminLogon -eq '1' -and
        ($current.DefaultUserName -ne 'salon' -or $current.DefaultDomainName -notin @('.', $env:COMPUTERNAME))) {
        throw 'Automatic sign-in is already configured for another account on this PC.'
    }

    $account = Get-LocalUser -Name salon -ErrorAction SilentlyContinue
    $newAccount = -not $account
    if ($account) {
        if (-not $account.Enabled) { throw 'The existing local salon account is disabled.' }
        $administratorGroup = [Security.Principal.SecurityIdentifier]::new('S-1-5-32-544')
        if ($account.SID -in (Get-LocalGroupMember -SID $administratorGroup).SID) {
            throw 'The existing salon account is an administrator. Automatic sign-in requires a standard account.'
        }
    } else {
        $account = New-LocalUser -Name salon -NoPassword -Disabled -Description 'Jinda calendar desktop account'
        $users = [Security.Principal.SecurityIdentifier]::new('S-1-5-32-545')
        if ($account.SID -notin (Get-LocalGroupMember -SID $users).SID) {
            Add-LocalGroupMember -SID $users -Member $account
        }
    }
    Initialize-JindaSalonAutoLogonType
    $sidBytes = [byte[]]::new($account.SID.BinaryLength)
    $account.SID.GetBinaryForm($sidBytes, 0)
    [JindaSalonAutoLogon]::RestrictToConsole($sidBytes)

    Set-JindaSalonCalendarTask -Launch $launch -Sid $account.SID.Value

    # Explicitly set the empty password so Winlogon does not require a change at first sign-in.
    $accountEntry = [ADSI]"WinNT://$env:COMPUTERNAME/salon,user"
    try { $accountEntry.Invoke('SetPassword', @('')) | Out-Null }
    finally { $accountEntry.Dispose() }
    [JindaSalonAutoLogon]::ClearStoredPassword()
    Set-ItemProperty -LiteralPath $winlogon -Name DefaultUserName -Value 'salon' -Type String
    Set-ItemProperty -LiteralPath $winlogon -Name DefaultDomainName -Value $env:COMPUTERNAME -Type String
    Remove-ItemProperty -LiteralPath $winlogon -Name AutoLogonCount -ErrorAction SilentlyContinue
    # Winlogon requires a DefaultPassword entry for AutoAdminLogon, even for an empty password.
    Set-ItemProperty -LiteralPath $winlogon -Name DefaultPassword -Value '' -Type String
    if ($newAccount) { Enable-LocalUser -SID $account.SID }
    Set-ItemProperty -LiteralPath $winlogon -Name AutoAdminLogon -Value '1' -Type String
    Write-Host 'At the next Windows startup, salon signs in and opens the Jinda calendar in Chrome. Sign in to Jinda in Chrome once.'
}

function Set-JindaSalonTaskbar {
    param([string]$ProfilePath, [string]$Sid, $Launch)

    $hive = "Registry::HKEY_USERS\$Sid"
    $settingsDir = Join-Path $ProfilePath 'AppData\Local\JindaOperations'
    $programs = Join-Path $ProfilePath 'AppData\Roaming\Microsoft\Windows\Start Menu\Programs'
    $shortcutPath = Join-Path $programs 'Jinda Calendar.lnk'
    $layoutPath = Join-Path $settingsDir 'SalonTaskbar.xml'
    $policy = "$hive\Software\Policies\Microsoft\Windows\Explorer"
    $oldLayout = Get-ItemPropertyValue -LiteralPath $policy -Name StartLayoutFile -ErrorAction SilentlyContinue
    if ($oldLayout -and $oldLayout -ne $layoutPath) {
        throw 'A different Start layout policy already manages the salon account.'
    }

    $null = New-Item -ItemType Directory -Path $settingsDir, $programs -Force
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = $Launch.Executable
    $shortcut.Arguments = $Launch.Arguments
    $shortcut.WorkingDirectory = Split-Path -Parent $Launch.Executable
    $shortcut.Save()

    $link = [Security.SecurityElement]::Escape($shortcutPath)
    $layout = @"
<?xml version="1.0" encoding="utf-8"?>
<LayoutModificationTemplate xmlns="http://schemas.microsoft.com/Start/2014/LayoutModification"
    xmlns:defaultlayout="http://schemas.microsoft.com/Start/2014/FullDefaultLayout"
    xmlns:taskbar="http://schemas.microsoft.com/Start/2014/TaskbarLayout" Version="1">
    <CustomTaskbarLayoutCollection PinListPlacement="Replace">
        <defaultlayout:TaskbarLayout>
            <taskbar:TaskbarPinList>
                <taskbar:DesktopApp DesktopApplicationLinkPath="$link" />
            </taskbar:TaskbarPinList>
        </defaultlayout:TaskbarLayout>
    </CustomTaskbarLayoutCollection>
</LayoutModificationTemplate>
"@
    [IO.File]::WriteAllText($layoutPath, $layout, [Text.UTF8Encoding]::new($false))

    # Replace removes provisioned pins. Archive the user's saved pins before resetting them.
    $explorer = "$hive\Software\Microsoft\Windows\CurrentVersion\Explorer"
    $taskband = Get-Item -LiteralPath "$explorer\Taskband" -ErrorAction SilentlyContinue
    $pinnedDir = Join-Path $ProfilePath 'AppData\Roaming\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar'
    $pins = @(Get-ChildItem -LiteralPath $pinnedDir -File -Filter '*.lnk' -Force -ErrorAction SilentlyContinue)
    $savedValues = @($taskband.Property | Where-Object { $_ -like 'Favorites*' })
    if ($savedValues.Count -or $pins.Count) {
        $backup = Join-Path $settingsDir ('TaskbarBackup-' + (Get-Date -Format 'yyyyMMdd-HHmmssfff'))
        $null = New-Item -ItemType Directory -Path $backup
        if ($savedValues.Count) {
            $reg = Join-Path $env:SystemRoot 'System32\reg.exe'
            & $reg export "HKU\$Sid\Software\Microsoft\Windows\CurrentVersion\Explorer\Taskband" (Join-Path $backup 'Taskband.reg') | Out-Null
            if ($LASTEXITCODE -ne 0) { throw 'The existing salon taskbar pins could not be backed up.' }
        }
        foreach ($pin in $pins) { Move-Item -LiteralPath $pin.FullName -Destination $backup }
        foreach ($value in $savedValues) { Remove-ItemProperty -LiteralPath $taskband.PSPath -Name $value }
        Write-Host "Previous salon taskbar pins backed up at $backup."
    }

    if (-not (Test-Path -LiteralPath $policy)) { $null = New-Item -Path $policy -Force }
    New-ItemProperty -LiteralPath $policy -Name StartLayoutFile -PropertyType ExpandString -Value $layoutPath -Force | Out-Null
    New-ItemProperty -LiteralPath $policy -Name LockedStartLayout -PropertyType DWord -Value 1 -Force | Out-Null
    New-ItemProperty -LiteralPath $policy -Name HideRecommendedSection -PropertyType DWord -Value 1 -Force | Out-Null
    $search = "$hive\Software\Microsoft\Windows\CurrentVersion\Search"
    if (-not (Test-Path -LiteralPath $search)) { $null = New-Item -Path $search -Force }
    New-ItemProperty -LiteralPath $search -Name SearchboxTaskbarMode -PropertyType DWord -Value 0 -Force | Out-Null
    Write-Host 'The salon taskbar has one Jinda Calendar pin and no search box. The Recommended section in Start is hidden. Windows applies the layout at sign-in.'
}

function Set-JindaTouchPlanPc {
    $ErrorActionPreference = 'Stop'
    $salon = Get-LocalUser -Name salon
    $profile = Get-CimInstance -ClassName Win32_UserProfile -Filter "SID='$($salon.SID.Value)'"
    if (-not $profile -or -not $profile.Loaded -or -not $profile.LocalPath) {
        throw 'Sign in as salon before configuring its touch keyboard and desktop.'
    }

    $userHive = "Registry::HKEY_USERS\$($salon.SID.Value)"
    $shellFolders = Get-Item -LiteralPath "$userHive\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders"
    try {
        $desktopPath = $shellFolders.GetValue('Desktop', '%USERPROFILE%\Desktop', 'DoNotExpandEnvironmentNames')
    } finally { $shellFolders.Dispose() }
    $desktopPath = $desktopPath.Replace('%USERPROFILE%', $profile.LocalPath)
    if ($desktopPath -notmatch '^[a-zA-Z]:\\' -or $desktopPath.Contains('%')) {
        throw 'The salon desktop path could not be resolved locally.'
    }
    $desktop = Get-Item -LiteralPath $desktopPath -Force
    $profileRoot = [IO.Path]::GetFullPath($profile.LocalPath).TrimEnd('\') + '\'
    if (-not $desktop.PSIsContainer -or -not $desktop.FullName.StartsWith($profileRoot, [StringComparison]::OrdinalIgnoreCase) -or
        ($desktop.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw 'The salon desktop is outside its local profile or is redirected through a link.'
    }
    $publicDesktopPath = [Environment]::GetFolderPath([Environment+SpecialFolder]::CommonDesktopDirectory)
    if (-not $publicDesktopPath) {
        throw 'The public desktop path could not be resolved locally.'
    }
    $publicDesktop = Get-Item -LiteralPath $publicDesktopPath -Force
    if (-not $publicDesktop.PSIsContainer -or ($publicDesktop.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw 'The public desktop is not a regular folder.'
    }

    $desktops = @($desktop.FullName, $publicDesktop.FullName) | Select-Object -Unique
    foreach ($path in $desktops) {
        $shortcutsDir = Join-Path $path 'shortcuts'
        $existingFolder = Get-Item -LiteralPath $shortcutsDir -Force -ErrorAction SilentlyContinue
        if ($existingFolder -and (-not $existingFolder.PSIsContainer -or ($existingFolder.Attributes -band [IO.FileAttributes]::ReparsePoint))) {
            throw "The shortcuts destination is not a regular folder: $shortcutsDir"
        }
    }

    $launch = Get-JindaSalonCalendarLaunch -ProfilePath $profile.LocalPath
    Set-JindaSalonCalendarTask -Launch $launch -Sid $salon.SID.Value
    Set-JindaSalonTaskbar -ProfilePath $profile.LocalPath -Sid $salon.SID.Value -Launch $launch

    $chromePolicy = "$userHive\Software\Policies\Google\Chrome"
    $languages = "$chromePolicy\ForcedLanguages"
    if (-not (Test-Path -LiteralPath $languages)) { $null = New-Item -Path $languages -Force }
    New-ItemProperty -LiteralPath $chromePolicy -Name TranslateEnabled -PropertyType DWord -Value 0 -Force | Out-Null
    New-ItemProperty -LiteralPath $chromePolicy -Name ApplicationLocaleValue -PropertyType String -Value 'en-US' -Force | Out-Null
    New-ItemProperty -LiteralPath $languages -Name '1' -PropertyType String -Value 'en-US' -Force | Out-Null
    $webApps = @()
    $chromePolicyKey = Get-Item -LiteralPath $chromePolicy
    try { $configuredApps = $chromePolicyKey.GetValue('WebAppInstallForceList') }
    finally { $chromePolicyKey.Dispose() }
    if ($configuredApps) { $webApps = @((ConvertFrom-Json -InputObject $configuredApps -ErrorAction Stop)) }
    $calendarUrl = [uri]$launch.CalendarUrl
    $installUrl = $calendarUrl.GetLeftPart([UriPartial]::Query)
    $calendarApp = $webApps | Where-Object { $_.url -in @($launch.CalendarUrl, $installUrl) } | Select-Object -First 1
    if ($calendarApp) {
        $calendarApp | Add-Member -NotePropertyName default_launch_container -NotePropertyValue 'window' -Force
    } else {
        $webApps += [pscustomobject]@{ url = $launch.CalendarUrl; default_launch_container = 'window'; fallback_app_name = 'Jinda Calendar' }
    }
    $webAppPolicy = ConvertTo-Json -InputObject @($webApps) -Depth 10 -Compress
    New-ItemProperty -LiteralPath $chromePolicy -Name WebAppInstallForceList -PropertyType String -Value $webAppPolicy -Force | Out-Null
    Write-Host 'Chrome for salon: translation disabled, interface and first preferred website language set to English (US). Restart Chrome to apply the interface language.'

    $keyboard = "$userHive\Software\Microsoft\TabletTip\1.7"
    if (-not (Test-Path -LiteralPath $keyboard)) { $null = New-Item -Path $keyboard -Force }
    New-ItemProperty -LiteralPath $keyboard -Name TouchKeyboardTapInvoke -PropertyType DWord -Value 2 -Force | Out-Null
    New-ItemProperty -LiteralPath $keyboard -Name TipbandDesiredVisibility -PropertyType DWord -Value 1 -Force | Out-Null
    Write-Host 'Touch keyboard for salon: always open on touch and always show the taskbar icon.'

    $powercfg = Get-Command powercfg.exe -CommandType Application
    foreach ($setting in @('monitor-timeout-ac', 'monitor-timeout-dc', 'standby-timeout-ac', 'standby-timeout-dc',
        'hibernate-timeout-ac', 'hibernate-timeout-dc')) {
        & $powercfg.Source /change $setting 0 | Out-Host
        if ($LASTEXITCODE -ne 0) { throw "powercfg failed for $setting (exit code $LASTEXITCODE)." }
    }
    Write-Host 'Display, sleep and hibernation inactivity timeouts are disabled on the current power plan.'

    foreach ($path in $desktops) {
        $shortcutsDir = Join-Path $path 'shortcuts'
        $null = New-Item -ItemType Directory -Path $shortcutsDir -Force
        $shortcuts = @(Get-ChildItem -LiteralPath $path -File -Force |
            Where-Object Extension -in @('.lnk', '.url', '.website'))
        foreach ($shortcut in $shortcuts) {
            $destination = Join-Path $shortcutsDir $shortcut.Name
            $suffix = 2
            while (Test-Path -LiteralPath $destination) {
                $destination = Join-Path $shortcutsDir ('{0} ({1}){2}' -f $shortcut.BaseName, $suffix, $shortcut.Extension)
                $suffix++
            }
            Move-Item -LiteralPath $shortcut.FullName -Destination $destination
        }
        Write-Host "Moved $($shortcuts.Count) desktop shortcut(s) to $shortcutsDir."
    }
}

function Register-JindaTeamViewerUpdate {
    $source = Join-Path $PSScriptRoot 'Update-TeamViewer-simple.ps1'
    if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw 'The TeamViewer updater is missing from the setup package.' }

    $folder = Join-Path $env:ProgramFiles 'Jinda TeamViewer Update'
    $updater = Join-Path $folder 'Update-TeamViewer-simple.ps1'
    $teamViewer = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -eq 'TeamViewer' }
    if (-not $teamViewer) { throw 'Install the full TeamViewer client before scheduling its updates.' }
    $installerType = if ($teamViewer.WindowsInstaller -contains 1) { 'wix' } else { 'nullsoft' }

    New-Item -ItemType Directory -Path $folder -Force -ErrorAction Stop | Out-Null
    Copy-Item -LiteralPath $source -Destination $updater -Force -ErrorAction Stop
    Unblock-File -LiteralPath $updater -ErrorAction Stop
    $powershell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $arguments = '-NoLogo -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File "{0}" -InstallerType {1}' -f $updater, $installerType
    $action = New-ScheduledTaskAction -Execute $powershell -Argument $arguments -WorkingDirectory $folder
    $trigger = New-ScheduledTaskTrigger -Daily -At ([datetime]::Today.AddHours(10))
    $principal = New-ScheduledTaskPrincipal -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) -LogonType S4U -RunLevel Highest
    $settings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit (New-TimeSpan -Minutes 30) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
    Register-ScheduledTask -TaskName 'Jinda - Update TeamViewer' -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force -ErrorAction Stop | Out-Null
    Write-Host 'Jinda - Update TeamViewer is scheduled daily at 10:00 local time.'
}

function Get-JindaSetupOptions {
    param(
        [string]$InstallApps = 'Ask', [string]$RemoteDesktop = 'Ask',
        [string]$PowerShellRemoting = 'Ask', [string]$OpenSSH = 'Ask',
        [string]$LanIPAddress, [string]$RemoveBundledApps = 'Ask', [string]$RemoveDiscord = 'Ask',
        [string]$InstallEssentialApps = 'Ask', [string]$CloseVSCodeForUpdate = 'Ask', [string]$InstallOptionalApps = 'Ask',
        [string]$InstallPowerShell7 = 'Ask',
        [string]$InstallProjectionPlayers = 'Ask', [string]$InstallYodeck = 'Ask', [string]$InstallXibo = 'Ask',
        [string]$InstallClamAV = 'Ask', [string]$LockChromeDownloads = 'Ask', [string]$CheckWindowsUpdates = 'Ask',
        [switch]$IncludeStartup, [string]$DisableRecommendationsAndOffers = 'Ask',
        [string]$WindowsHelloPin = 'Ask', [string]$KeepPcOnline = 'Ask', [string]$RemoveStorePowerShell7 = 'Ask',
        [string]$InstallRemoteComputerId = 'Ask', [string]$ConfigureSalonCalendar = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No', 'Only')][string]$ConfigureTouchPlanPc = 'Ask',
    [ValidateSet('Ask', 'Yes', 'No', 'Only')][string]$ScheduleTeamViewerUpdate = 'Ask'
    )
    $options = [pscustomobject]@{
        OnlyStep = ''; DisableRecommendationsAndOffers = $false
        RemoveUserDiscord = $false; WindowsHelloPin = $false; InstallEssentialApps = $false
        CloseVSCodeForUpdate = $false; InstallOptionalApps = $false; InstallPowerShell7 = $false
        InstallProjectionPlayers = $false; InstallYodeck = $false; InstallXibo = $false; InstallClamAV = $false
        RemoteDesktop = $false; PowerShellRemoting = $false; OpenSSH = $false; RemoveBundledApps = $false
        RemoveDiscord = $false; LockChromeDownloads = $false; CheckWindowsUpdates = $false; KeepPcOnline = $false
        OpenWin11Debloat = $false; InstallWinRMPowerShell7 = $false
        InstallRemoteComputerId = $false
        RemoveStorePowerShell7 = $false; ConfigureSalonCalendar = $false; ConfigureTouchPlanPc = $false; ScheduleTeamViewerUpdate = $false
        RegisterWinGet = $false; LanIPAddress = ''; LanInterfaceAlias = ''; LanPrefixLength = $null
    }
    Write-Host 'Choose the setup options. Use O to run only the current step.'
    if ($ScheduleTeamViewerUpdate -eq 'Only') {
        Set-JindaOnlyStep -Options $options -Step ScheduleTeamViewerUpdate
        return $options
    }
    if ($ConfigureTouchPlanPc -eq 'Only') {
        Set-JindaOnlyStep -Options $options -Step ConfigureTouchPlanPc
        return $options
    }
    if ($IncludeStartup) {
        Read-JindaSetupChoice $options DisableRecommendationsAndOffers 'Turn off the six Windows Recommendations & offers settings for the current user?' -Choice $DisableRecommendationsAndOffers
        if (-not $options.OnlyStep -and $RemoveDiscord -ne 'No' -and (Test-JindaDiscordInstalled -Scope user)) {
            Read-JindaSetupChoice $options RemoveUserDiscord 'Uninstall Discord for the current Windows user?' -Choice $RemoveDiscord
            $RemoveDiscord = if ($options.RemoveUserDiscord) { 'Yes' } else { 'No' }
        }
        if (-not $options.OnlyStep -and $WindowsHelloPin -ne 'No' -and (Test-JindaDesktopSession)) {
            try {
                if ((Get-JindaWindowsHelloAvailability) -eq 'NotConfiguredForUser') {
                    Read-JindaSetupChoice $options WindowsHelloPin 'Set up a Windows Hello PIN for this Windows account?' -Choice $WindowsHelloPin
                }
            }
            catch { Write-Warning "Could not check Windows Hello: $($_.Exception.Message)" }
        }
    }

    if ($InstallEssentialApps -eq 'Ask') { $InstallEssentialApps = $InstallApps }
    if ($InstallOptionalApps -eq 'Ask') { $InstallOptionalApps = $InstallApps }
    Read-JindaSetupChoice $options InstallEssentialApps 'Install essential apps (TeamViewer, VS Code, Everything, Notepad++, Chrome, LastPass and Git Bash)?' -Choice $InstallEssentialApps -Default $true
    if (-not $options.OnlyStep -and $options.InstallEssentialApps -and ($CloseVSCodeForUpdate -ne 'Ask' -or (Test-JindaDesktopSession))) {
        Read-JindaSetupChoice $options CloseVSCodeForUpdate 'Stop VS Code if needed for update?' -Choice $CloseVSCodeForUpdate -Default $true
    }
    Read-JindaSetupChoice $options InstallOptionalApps 'Install optional apps?' -Choice $InstallOptionalApps
    $powerShellPrompt = 'Install or update PowerShell 7?'
    if (-not $options.OnlyStep -and $InstallPowerShell7 -eq 'Ask') {
        $installed = Get-JindaPowerShellCandidates | Sort-Object Version -Descending | Select-Object -First 1
        $description = if ($installed) {
            Get-JindaPowerShellRuntimeDescription -Version $installed.Version -Path $installed.Path
        } else { 'PowerShell 7 not detected' }
        $powerShellPrompt += " [$description]"
    }
    Read-JindaSetupChoice $options InstallPowerShell7 $powerShellPrompt -Choice $InstallPowerShell7
    Read-JindaSetupChoice $options InstallProjectionPlayers 'Install projection players?' -Choice $InstallProjectionPlayers
    if ($options.InstallProjectionPlayers) {
        Read-JindaSetupChoice $options InstallYodeck 'Install Yodeck Player?' -Choice $InstallYodeck -WithinGroup InstallProjectionPlayers
        Read-JindaSetupChoice $options InstallXibo 'Install Xibo Player?' -Choice $InstallXibo -WithinGroup InstallProjectionPlayers
    }
    Read-JindaSetupChoice $options InstallClamAV 'Install ClamAV for on-demand scans?' -Choice $InstallClamAV
    Read-JindaSetupChoice $options RemoteDesktop 'Enable Remote Desktop (RDP) on the LAN?' -Choice $RemoteDesktop
    Read-JindaSetupChoice $options PowerShellRemoting 'Enable PowerShell remoting (WinRM) on the LAN?' -Choice $PowerShellRemoting
    Read-JindaSetupChoice $options OpenSSH 'Install OpenSSH for the selected LAN and authorize the salon SSH key for local users?' -Choice $OpenSSH
    Read-JindaSetupChoice $options RemoveBundledApps 'Uninstall unwanted apps?' -Choice $RemoveBundledApps
    if (-not $options.OnlyStep -and $RemoveDiscord -ne 'No' -and (Test-JindaDiscordInstalled)) {
        Read-JindaSetupChoice $options RemoveDiscord 'Uninstall Discord?' -Choice $RemoveDiscord
    }
    Read-JindaSetupChoice $options LockChromeDownloads 'Restrict Chrome downloads to the Downloads folder?' -Choice $LockChromeDownloads -Default $true
    Read-JindaSetupChoice $options ScheduleTeamViewerUpdate 'Schedule daily TeamViewer updates at 10:00?' -Choice $ScheduleTeamViewerUpdate
    Read-JindaSetupChoice $options CheckWindowsUpdates 'Check for Windows updates?' -Choice $CheckWindowsUpdates
    Read-JindaSetupChoice $options KeepPcOnline 'Keep the PC awake on AC power?' -Choice $KeepPcOnline
    Read-JindaSetupChoice $options RemoveStorePowerShell7 'Remove the PowerShell 7 Store app for all users after verifying the system-wide 7.6 LTS MSI?' -Choice $RemoveStorePowerShell7
    if ($IncludeStartup -and -not $options.OnlyStep) {
        Read-JindaSetupChoice $options ConfigureSalonCalendar 'Set up the local salon account without a password to sign in automatically and open the Jinda calendar in Chrome?' -Choice $ConfigureSalonCalendar
        Read-JindaSetupChoice $options ConfigureTouchPlanPc 'Configure as touch plan PC?' -Choice $ConfigureTouchPlanPc
        Read-JindaSetupChoice $options InstallRemoteComputerId 'Show the computer name at the bottom right and start Remote Computer ID at sign-in for this Windows account?' -Choice $InstallRemoteComputerId
        if (-not $options.OnlyStep -and (Test-JindaDesktopSession)) {
            Read-JindaSetupChoice $options OpenWin11Debloat 'Open the interactive Win11Debloat tool in a separate window?'
        }
    }
    if (-not $IncludeStartup) { Set-JindaSetupLan -Options $options -Address $LanIPAddress }
    return $options
}

function Set-JindaSetupLan {
    param($Options, [string]$Address)

    if ($Options.RemoteDesktop -or $Options.PowerShellRemoting -or $Options.OpenSSH) {
        $lan = Select-JindaLanAddress -Address $Address
        $Options.LanIPAddress = [string]$lan.IPAddress
        $Options.LanInterfaceAlias = $lan.InterfaceAlias
        $Options.LanPrefixLength = $lan.PrefixLength
    }
}

function Test-JindaSystemPowerShell7 {
    return [bool](Get-JindaWinRMPowerShellRuntime)
}

function Install-JindaWinRMPowerShell7 {
    if (Test-JindaSystemPowerShell7) { return 0 }

    $architecture = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
    $package = @{
        AMD64 = @{ Architecture = 'x64'; Sha256 = '630C66F5D33CC658B30A3D1DF597DA9A02324A8704F4A912D20A99A09AB9DB87' }
        ARM64 = @{ Architecture = 'arm64'; Sha256 = 'ACB5B9C62D4EE060A62421E6FB1E862707A34AE1E850F989691F0FC3477AA72B' }
    }[$architecture]
    if (-not $package) { throw "The WinRM PowerShell 7.6 LTS MSI is unavailable for Windows architecture $architecture." }

    $release = (Get-JindaWinRMPowerShellMinimumVersion).ToString()
    # Microsoft publishes these release hashes at https://github.com/PowerShell/PowerShell/releases/tag/v7.6.11.
    $uri = "https://github.com/PowerShell/PowerShell/releases/download/v$release/PowerShell-$release-win-$($package.Architecture).msi"
    $installer = Join-Path ([IO.Path]::GetTempPath()) ('Jinda-PowerShell-' + [guid]::NewGuid().ToString('N') + '.msi')
    try {
        Save-JindaDownloadWithProgress -Uri $uri -Path $installer -Activity "Download PowerShell $release LTS for WinRM" `
            -RedirectHosts @('release-assets.githubusercontent.com', 'objects.githubusercontent.com')
        if ((Get-FileHash -LiteralPath $installer -Algorithm SHA256 -ErrorAction Stop).Hash -ne $package.Sha256) {
            throw 'The PowerShell 7.6 LTS MSI does not match the SHA-256 published by Microsoft.'
        }
        $code = Invoke-JindaMsiWithProgress -Path $installer -Activity "Install system-wide PowerShell $release LTS for WinRM" `
            -Properties 'ALLUSERS=1 ENABLE_PSREMOTING=0'
        if ($code -notin @(0, 3010)) { throw "PowerShell 7.6 LTS MSI installation failed (exit code $code)." }
        if ($code -eq 0 -and -not (Test-JindaSystemPowerShell7)) {
            throw 'PowerShell 7.6 LTS was not detected as a system-wide MSI installation after setup.'
        }
        return $code
    } finally {
        if (Test-Path -LiteralPath $installer) { Remove-Item -LiteralPath $installer -ErrorAction SilentlyContinue }
    }
}

function Uninstall-JindaStorePowerShell7 {
    $runtime = Get-JindaWinRMPowerShellRuntime
    if (-not $runtime) { throw 'The system-wide PowerShell 7.6 LTS MSI is required before Store app removal.' }
    $PSNativeCommandUseErrorActionPreference = $false
    & $runtime.Path -NoLogo -NoProfile -NonInteractive -Command 'if ($PSVersionTable.PSVersion.Major -ne 7 -or $PSVersionTable.PSVersion.Minor -ne 6) { exit 1 }; $PSVersionTable.PSVersion.ToString()' | Out-Host
    if ($LASTEXITCODE -ne 0) { throw 'The system-wide PowerShell 7.6 LTS executable did not start successfully.' }

    $packages = @(Get-AppxPackage -AllUsers -Name 'Microsoft.PowerShell' -PackageTypeFilter Bundle,Main -ErrorAction Stop)
    foreach ($version in ($packages | Group-Object Version)) {
        $parents = @($version.Group | Where-Object IsBundle)
        if (-not $parents) { $parents = $version.Group }
        foreach ($package in $parents) {
            try { Remove-AppxPackage -AllUsers -Package $package.PackageFullName -ErrorAction Stop }
            catch { throw "Store PowerShell removal failed. Close any open Store PowerShell windows and retry from Windows PowerShell. $($_.Exception.Message)" }
        }
    }
    if (Get-AppxPackage -AllUsers -Name 'Microsoft.PowerShell' -ErrorAction Stop) {
        throw 'PowerShell 7 from the Store is still registered after removal.'
    }
    Write-Host 'The PowerShell 7 Store app is absent.'
}

function Resolve-JindaSetupDependencies {
    param($Options, [string]$RegisterWinGet = 'Ask', [switch]$AllowOnly)

    $Options | Add-Member -NotePropertyName InstallWinRMPowerShell7 -NotePropertyValue $false -Force
    $Options | Add-Member -NotePropertyName RegisterWinGet -NotePropertyValue $false -Force
    if ($Options.RemoveStorePowerShell7 -and $Options.InstallPowerShell7) {
        Write-Warning 'Skipping the Store PowerShell 7 installation because Store app removal was selected.'
        $Options.InstallPowerShell7 = $false
    }
    if (($Options.PowerShellRemoting -or $Options.RemoveStorePowerShell7) -and -not (Test-JindaSystemPowerShell7)) {
        $purpose = if ($Options.RemoveStorePowerShell7) { 'Store app removal' } else { 'WinRM' }
        if (Test-JindaInteractiveConsole) {
            $answer = Read-JindaYesNo -Prompt "Install the system-wide PowerShell 7.6 LTS MSI required for ${purpose}?" -AllowOnly:($AllowOnly -and -not $Options.OnlyStep)
            if ('Only' -eq $answer) { Set-JindaOnlyStep -Options $Options -Step InstallWinRMPowerShell7 }
            else { $Options.InstallWinRMPowerShell7 = [bool]$answer }
        }
        if (-not $Options.InstallWinRMPowerShell7) {
            Write-Warning "$purpose skipped because the system-wide PowerShell 7.6 LTS MSI installation was not selected."
            if ($Options.PowerShellRemoting) { $Options.PowerShellRemoting = $false }
            if ($Options.RemoveStorePowerShell7) { $Options.RemoveStorePowerShell7 = $false }
        }
    }

    $needsWinGet = $Options.InstallEssentialApps -or $Options.InstallOptionalApps -or
        $Options.InstallPowerShell7 -or $Options.InstallClamAV -or $Options.RemoveDiscord -or $Options.RemoveUserDiscord -or
        $Options.OnlyStep -eq 'CloseVSCodeForUpdate'
    if ($needsWinGet -and (Test-JindaWinGetRegistrationNeeded)) {
        if ($RegisterWinGet -ne 'Ask' -or (Test-JindaInteractiveConsole)) {
            $answer = Read-JindaYesNo -Prompt 'Register WinGet for this Windows account?' -Choice $RegisterWinGet -Default $true -AllowOnly:($AllowOnly -and -not $Options.OnlyStep)
            if ('Only' -eq $answer) { Set-JindaOnlyStep -Options $Options -Step RegisterWinGet }
            else { $Options.RegisterWinGet = [bool]$answer }
        }
        if (-not $Options.RegisterWinGet) {
            Write-Warning 'WinGet registration was not selected. Skipping the steps that need it.'
            foreach ($step in @('InstallEssentialApps', 'InstallOptionalApps', 'InstallPowerShell7', 'InstallClamAV',
                'CloseVSCodeForUpdate', 'RemoveDiscord', 'RemoveUserDiscord')) {
                if ($Options.PSObject.Properties[$step]) { $Options.$step = $false }
            }
        }
    }
}

function Write-JindaListenEndpoints {
    param([string]$Protocol, [object[]]$Endpoints)

    foreach ($endpoint in ($Endpoints | Sort-Object LocalPort, LocalAddress -Unique)) {
        $address = [string]$endpoint.LocalAddress
        if ($address.Contains(':')) { $address = "[$address]" }
        Write-Host ('  {0} {1}:{2}' -f $Protocol, $address, $endpoint.LocalPort)
    }
}

function Write-JindaRemoteAccessSummary {
    Write-Host ''
    Write-Host "Remote access status on $env:COMPUTERNAME"
    $services = $null
    try {
        $services = @(Get-CimInstance -ClassName Win32_Service -Filter "Name='TermService' OR Name='sshd' OR Name='WinRM'" -ErrorAction Stop)
    } catch { Write-Warning "Could not read service status: $($_.Exception.Message)" }
    $tcpListeners = $null
    try { $tcpListeners = @(Get-NetTCPConnection -State Listen -ErrorAction Stop) }
    catch { Write-Warning "Could not read TCP listeners: $($_.Exception.Message)" }

    $serviceNames = [ordered]@{ TermService = 'RDP'; sshd = 'OpenSSH'; WinRM = 'WinRM' }
    foreach ($name in $serviceNames.Keys) {
        $label = "$($serviceNames[$name]) ($name)"
        if ($null -eq $services) {
            Write-Host "$label - status unavailable"
            continue
        }
        $service = $services | Where-Object Name -eq $name | Select-Object -First 1
        if (-not $service) {
            Write-Host "$label - not installed"
            continue
        }
        Write-Host "$label - $($service.State) (startup $($service.StartMode))"
        if ($service.State -ne 'Running') { continue }

        switch ($name) {
            'TermService' {
                try {
                    $rdpPort = Get-ItemPropertyValue -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name PortNumber -ErrorAction Stop
                    $rdpTcp = @($tcpListeners | Where-Object { $_.LocalPort -eq $rdpPort -and $_.OwningProcess -in @($service.ProcessId, 4) })
                    if ($rdpTcp.Count) { Write-JindaListenEndpoints -Protocol TCP -Endpoints $rdpTcp }
                    elseif ($null -ne $tcpListeners) { Write-Host "  No TCP listener found for RDP on port $rdpPort." }
                    $rdpUdp = @(Get-NetUDPEndpoint -ErrorAction Stop |
                        Where-Object { $_.LocalPort -eq $rdpPort -and $_.OwningProcess -in @($service.ProcessId, 4) })
                    Write-JindaListenEndpoints -Protocol UDP -Endpoints $rdpUdp
                } catch { Write-Warning "Could not read all RDP listener details: $($_.Exception.Message)" }
            }
            'sshd' {
                $sshTcp = @($tcpListeners | Where-Object OwningProcess -eq $service.ProcessId)
                if ($sshTcp.Count) { Write-JindaListenEndpoints -Protocol TCP -Endpoints $sshTcp }
                elseif ($null -ne $tcpListeners) { Write-Host '  No TCP listener found for sshd.' }
            }
            'WinRM' {
                try {
                    $sessionOption = New-WSManSessionOption -OperationTimeout 3000
                    $listeners = @(Get-WSManInstance -ResourceURI winrm/config/listener -Enumerate -SessionOption $sessionOption -ErrorAction Stop |
                        Where-Object { [string]$_.Enabled -eq 'true' })
                    if (-not $listeners.Count) { Write-Host '  No enabled WinRM listeners found.' }
                    foreach ($listener in $listeners) {
                        $protocol = "TCP/$($listener.Transport)"
                        $bound = @(foreach ($address in ([string[]]$listener.ListeningOn -split ',\s*')) {
                            if ($address) { [pscustomobject]@{ LocalAddress = [string]$address; LocalPort = $listener.Port } }
                        })
                        if ($bound.Count) { Write-JindaListenEndpoints -Protocol $protocol -Endpoints $bound }
                        else { Write-Host "  $protocol port $($listener.Port) - no listening addresses reported." }
                    }
                } catch {
                    Write-Warning "Could not read WinRM listener configuration: $($_.Exception.Message)"
                    $winrmTcp = @($tcpListeners | Where-Object { $_.LocalPort -in @(5985, 5986) -and $_.OwningProcess -in @($service.ProcessId, 4) })
                    if ($winrmTcp.Count) {
                        Write-Host '  Observed TCP sockets on the standard WinRM ports:'
                        Write-JindaListenEndpoints -Protocol TCP -Endpoints $winrmTcp
                    }
                }
            }
        }
    }

    Write-Host ''
    Write-Host "Windows Defender Firewall with Advanced Security on $env:COMPUTERNAME (ActiveStore)"
    try {
        $rules = @(Get-NetFirewallRule -PolicyStore ActiveStore -Direction Inbound -ErrorAction Stop |
            Where-Object { $_.Name -like 'RemoteDesktop*' -or $_.Name -like 'WINRM-*' -or
                $_.Name -in @('OpenSSH-Server-In-TCP', 'Jinda-LAN-WireGuard-ICMPv4-In', 'Jinda-Heesch-WiFi-SSH') } | Sort-Object Name)
        if (-not $rules.Count) { Write-Host '  No matching inbound rules found.' }
        foreach ($rule in $rules) {
            $enforcement = $rule.EnforcementStatus -join ', '
            if (-not $enforcement) { $enforcement = 'unavailable' }
            Write-Host ('  {0} | enabled {1} | {2} | profile {3} | enforcement {4}' -f
                $rule.Name, $rule.Enabled, $rule.Action, $rule.Profile, $enforcement)
            try {
                $address = Get-NetFirewallAddressFilter -AssociatedNetFirewallRule $rule -ErrorAction Stop
                $port = Get-NetFirewallPortFilter -AssociatedNetFirewallRule $rule -ErrorAction Stop
                $interface = Get-NetFirewallInterfaceFilter -AssociatedNetFirewallRule $rule -ErrorAction Stop
                Write-Host ('    {0} {1} | interface {2} | local {3} | remote {4}' -f
                    $port.Protocol, ($port.LocalPort -join ', '), ($interface.InterfaceAlias -join ', '),
                    ($address.LocalAddress -join ', '), ($address.RemoteAddress -join ', '))
            } catch { Write-Warning "Could not read filters for $($rule.Name): $($_.Exception.Message)" }
        }
    } catch { Write-Warning "Could not read the active inbound rules: $($_.Exception.Message)" }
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
        [string]$WindowsHelloStatus = 'Not checked',
        [ValidateSet('Ask', 'Yes', 'No')][string]$InstallProjectionPlayers = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$InstallYodeck = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$InstallXibo = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$InstallClamAV = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$LockChromeDownloads = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$CheckWindowsUpdates = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$KeepPcOnline = 'Ask',
        [ValidateSet('Ask', 'Yes', 'No')][string]$RemoveStorePowerShell7 = 'Ask',
        $SetupOptions
    )

    $ErrorActionPreference = 'Stop'
    if (-not $PSCmdlet.ShouldProcess('This PC', 'Install Jinda software and configure Windows')) { return 0 }

    Invoke-JindaStep 'Read the Windows version' { Write-JindaWindowsVersion }

    $options = $SetupOptions
    if (-not $options) {
        # A direct function caller may omit the already collected setup plan.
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
            KeepPcOnline = $KeepPcOnline
            RemoveStorePowerShell7 = $RemoveStorePowerShell7
            LanIPAddress = $LanIPAddress
        }
        $options = Get-JindaSetupOptions @choices
        $openWin11Debloat = -not $options.OnlyStep -and (Test-JindaDesktopSession) -and
            (Read-JindaYesNo -Prompt 'Open the interactive Win11Debloat tool in a separate window?')
        Resolve-JindaSetupDependencies -Options $options -RegisterWinGet $RegisterWinGet
    } else {
        $openWin11Debloat = $options.OpenWin11Debloat
    }
    $onlyStep = $options.OnlyStep
    $installWinRMPowerShell7 = $options.InstallWinRMPowerShell7
    $registerExistingWinGet = $options.RegisterWinGet
    $installAppsSelected = $options.InstallEssentialApps -or $options.InstallOptionalApps
    $closeVSCodeOnly = $onlyStep -eq 'CloseVSCodeForUpdate' -and $options.CloseVSCodeForUpdate
    $wingetAppsSelected = $installAppsSelected -or $options.InstallPowerShell7 -or $options.InstallClamAV
    $deferOpenSSH = $options.OpenSSH -and ($options.RemoteDesktop -or $options.PowerShellRemoting)
    $installSoftwareSelected = $wingetAppsSelected -or $options.InstallYodeck -or $options.InstallXibo -or
        ($options.OpenSSH -and -not $deferOpenSSH) -or $closeVSCodeOnly
    $configureWindows = -not $onlyStep -or $options.RemoteDesktop -or $options.PowerShellRemoting -or
        $options.RemoveBundledApps -or $options.LockChromeDownloads -or $options.KeepPcOnline
    if ($onlyStep -and -not ($installSoftwareSelected -or $configureWindows -or $installWinRMPowerShell7 -or
        $registerExistingWinGet -or $openWin11Debloat -or $options.RemoveDiscord -or $options.CheckWindowsUpdates -or
        $options.RemoveStorePowerShell7 -or $options.ConfigureSalonCalendar -or $options.ConfigureTouchPlanPc -or $options.ScheduleTeamViewerUpdate)) {
        Write-Host 'The selected step was skipped.'
        return 0
    }

    $selectedActions = [ordered]@{
        'Install essential apps' = $options.InstallEssentialApps
        'Stop VS Code if needed for update' = $options.CloseVSCodeForUpdate
        'Install optional apps' = $options.InstallOptionalApps
        'Install or update PowerShell 7' = $options.InstallPowerShell7
        'Remove the PowerShell 7 Store app for all users' = $options.RemoveStorePowerShell7
        'Install Yodeck Player' = $options.InstallYodeck
        'Install Xibo Player' = $options.InstallXibo
        'Install ClamAV for on-demand scans' = $options.InstallClamAV
        'Enable Remote Desktop (RDP)' = $options.RemoteDesktop
        'Install system-wide PowerShell 7.6 LTS' = $installWinRMPowerShell7
        'Enable PowerShell remoting (WinRM)' = $options.PowerShellRemoting
        'Install OpenSSH' = $options.OpenSSH
        'Uninstall unwanted apps' = $options.RemoveBundledApps
        'Uninstall Discord' = $options.RemoveDiscord
        'Open Win11Debloat' = $openWin11Debloat
        'Restrict Chrome downloads to the Downloads folder' = $options.LockChromeDownloads
        'Check for Windows updates' = $options.CheckWindowsUpdates
        'Keep the PC awake on AC power' = $options.KeepPcOnline
        'Configure the salon account and Chrome calendar at sign-in' = $options.ConfigureSalonCalendar
        'Schedule daily TeamViewer updates' = $options.ScheduleTeamViewerUpdate
        'Configure as touch plan PC' = $options.ConfigureTouchPlanPc
        'Register WinGet for this Windows account' = $registerExistingWinGet
        'Repair WinGet' = ($RepairWinGet -and $wingetAppsSelected -and -not $onlyStep)
    }
    Write-Host ''
    Write-Host 'Setup choices'
    foreach ($action in $selectedActions.GetEnumerator()) {
        if ($onlyStep -and -not $action.Value) { continue }
        $answer = if ($action.Value) { 'Yes' } else { 'No' }
        Write-Host "  $($action.Key): $answer"
    }
    if (-not $onlyStep) {
        Write-Host "  Keyboard: $Keyboard"
        Write-Host "  Windows Hello: $WindowsHelloStatus"
    }
    if ($options.LanIPAddress) {
        Write-Host ('  LAN for remote access: {0} - {1}/{2}' -f $options.LanInterfaceAlias, $options.LanIPAddress, $options.LanPrefixLength)
    }
    Write-Host ''

    if ($SshPublicKey -and -not $options.OpenSSH -and -not $onlyStep) {
        throw 'Select OpenSSH when providing -SshPublicKey.'
    }
    $sshArguments = @()
    if ($options.OpenSSH) {
        if (-not $SshPublicKey) {
            $SshPublicKey = 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIMeP3VEDigCWmNhjGp6BnNldtmax6GKg1Ge5xgJ5lGg salon-oss-admin'
        }
        $sshArguments = @('-EnableOpenSSH', '-LanIPAddress', $options.LanIPAddress, '-SshPublicKey', $SshPublicKey)
    }
    $folder = $PSScriptRoot
    $install = Join-Path $folder 'install-software.ps1'
    $config = Join-Path $folder 'set-windows-english.ps1'
    $requiredScripts = @()
    if ($installSoftwareSelected -or $deferOpenSSH) { $requiredScripts += $install }
    if ($configureWindows) { $requiredScripts += $config }
    if (($installSoftwareSelected -or $deferOpenSSH) -and -not $closeVSCodeOnly) { $requiredScripts += Join-Path $folder 'skip-apps.conf' }
    foreach ($path in $requiredScripts) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
            throw "Incomplete script package: $path is missing. Use the new startup command from the GitHub README."
        }
    }
    Write-Host "Using scripts from GitHub package: $folder"

    if ($registerExistingWinGet -and (-not $SetupOptions -or (Test-JindaWinGetRegistrationNeeded))) {
        Invoke-JindaStep 'Register WinGet for the current Windows account' { Register-JindaExistingWinGet }
    }
    if ($options.RemoveDiscord) { Invoke-JindaStep 'Uninstall Discord' { Uninstall-JindaDiscord } }
    if ($RepairWinGet -and $wingetAppsSelected -and -not $onlyStep) { Invoke-JindaStep 'Repair WinGet' { Repair-JindaWinGet } }

    $setupTimer = [Diagnostics.Stopwatch]::StartNew()
    $winrmPowerShellCode = 0
    if ($installWinRMPowerShell7) {
        Write-JindaProgress 'Jinda setup: prepare system-wide PowerShell 7.6 LTS' $setupTimer
        Write-Host '[START] Install system-wide PowerShell 7.6 LTS'
        try {
            $winrmPowerShellCode = Install-JindaWinRMPowerShell7
            if ($options.PowerShellRemoting -and ($winrmPowerShellCode -eq 3010 -or -not (Test-JindaSystemPowerShell7))) {
                Write-Warning 'WinRM skipped. Once the system-wide PowerShell 7.6 LTS MSI is ready, run setup again to enable WinRM.'
                $options.PowerShellRemoting = $false
            }
        }
        catch {
            if ($onlyStep -in @('InstallWinRMPowerShell7', 'RemoveStorePowerShell7')) { throw }
            Write-Warning "WinRM skipped because PowerShell 7.6 LTS installation failed: $($_.Exception.Message)"
            $options.PowerShellRemoting = $false
            if ($options.RemoveStorePowerShell7) {
                Write-Warning 'Store PowerShell removal skipped because the LTS MSI installation failed.'
                $options.RemoveStorePowerShell7 = $false
            }
        }
    }

    $installCode = 0
    if ($installSoftwareSelected) {
        Write-JindaProgress 'Jinda setup: software installation' $setupTimer
        $installArguments = @()
        if (-not $deferOpenSSH) { $installArguments += $sshArguments }
        if (-not $installAppsSelected) { $installArguments += '-SkipApps' }
        elseif (-not $options.InstallOptionalApps) { $installArguments += @('-AppGroup', 'Essential') }
        elseif (-not $options.InstallEssentialApps) { $installArguments += @('-AppGroup', 'Optional') }
        if ($options.InstallPowerShell7) { $installArguments += '-InstallPowerShell7' }
        if ($options.InstallYodeck) { $installArguments += '-InstallYodeck' }
        if ($options.InstallXibo) { $installArguments += '-InstallXibo' }
        if ($options.InstallClamAV) { $installArguments += '-InstallClamAV' }
        if ($options.CloseVSCodeForUpdate) { $installArguments += '-CloseVSCodeForUpdate' }
        if ($closeVSCodeOnly) { $installArguments += '-CloseVSCodeForUpdateOnly' }
        if ($onlyStep) { $installArguments += '-SelectedStepsOnly' }
        $installCode = Invoke-JindaStep 'Run software installation (install-software.ps1)' {
            $code = Invoke-JindaChildProcess -Executable (Get-JindaPowerShell) -ScriptPath $install -ScriptArguments $installArguments -NonInteractive
            if ($code -notin @(0, 3010)) { throw "Software installation failed (exit code $code). Configuration has not started." }
            $code
        }
    }
    elseif (-not $onlyStep -and -not $wingetAppsSelected) { Write-Host 'Software installation and any WinGet repair have been skipped as requested.' }
    if ($options.ConfigureSalonCalendar) {
        Invoke-JindaStep 'Configure the salon account and Chrome calendar at sign-in' { Set-JindaSalonCalendar }
    }
    if ($options.ScheduleTeamViewerUpdate) {
        Invoke-JindaStep 'Schedule daily TeamViewer updates' { Register-JindaTeamViewerUpdate }
    }
    if ($options.ConfigureTouchPlanPc) {
        Invoke-JindaStep 'Configure as touch plan PC' { Set-JindaTouchPlanPc }
    }

    # Let software installation and the optional bundled-app removal finish before Win11Debloat can modify apps.
    if ($openWin11Debloat -and -not $options.RemoveBundledApps) {
        Invoke-JindaStep 'Open Win11Debloat in a separate window' { Start-JindaWin11Debloat }
    }

    $configCode = 0
    if (-not $onlyStep -or $options.RemoteDesktop -or $options.PowerShellRemoting -or
        $options.RemoveBundledApps -or $options.LockChromeDownloads -or $options.KeepPcOnline) {
        Write-JindaProgress 'Jinda setup: Windows configuration' $setupTimer
        $configArguments = @('-Keyboard', $Keyboard)
        if ($onlyStep) { $configArguments += '-SelectedStepsOnly' }
        if ($options.RemoteDesktop) { $configArguments += '-EnableRemoteDesktop' }
        if ($options.PowerShellRemoting) { $configArguments += '-EnableWinRM' }
        if ($options.RemoveBundledApps) { $configArguments += '-RemoveBundledApps' }
        if ($options.LockChromeDownloads) { $configArguments += '-LockChromeDownloads' }
        if ($options.KeepPcOnline) { $configArguments += '-KeepPcOnline' }
        if ($options.RemoteDesktop -or $options.PowerShellRemoting) {
            $configArguments += @('-LanIPAddress', $options.LanIPAddress)
        }
        $configCode = Invoke-JindaStep 'Run Windows configuration (set-windows-english.ps1)' {
            # The configuration worker uses Windows PowerShell for Windows management cmdlets,
            # then calls the installed PowerShell 7.6 MSI for its WinRM endpoint.
            if ($options.PowerShellRemoting) {
                $runtime = Get-JindaWindowsPowerShell
                $arguments = $configArguments + '-WindowsLanguageWorker'
            } else {
                $runtime = Get-JindaPowerShell
                $arguments = $configArguments
            }
            $code = Invoke-JindaChildProcess -Executable $runtime -ScriptPath $config -ScriptArguments $arguments -NonInteractive
            if ($code -notin @(0, 3010)) { throw "Windows configuration failed (exit code $code)." }
            $code
        }
    }
    $sshCode = 0
    if ($deferOpenSSH) {
        Write-JindaProgress 'Jinda setup: OpenSSH after remote access configuration' $setupTimer
        $sshCode = Invoke-JindaStep 'Install OpenSSH after Windows configuration' {
            $arguments = $sshArguments + @('-SkipApps', '-SelectedStepsOnly')
            $code = Invoke-JindaChildProcess -Executable (Get-JindaPowerShell) -ScriptPath $install -ScriptArguments $arguments -NonInteractive
            if ($code -notin @(0, 3010)) { throw "OpenSSH installation failed (exit code $code) after Windows configuration." }
            $code
        }
    }
    if ($openWin11Debloat -and $options.RemoveBundledApps) {
        Invoke-JindaStep 'Open Win11Debloat in a separate window' { Start-JindaWin11Debloat }
    }

    if ($options.RemoveStorePowerShell7) {
        if ($winrmPowerShellCode -eq 3010) {
            Write-Warning 'Store PowerShell removal skipped. Restart Windows and repeat this step to verify the LTS MSI.'
        } else {
            Invoke-JindaStep 'Remove the PowerShell 7 Store app' { Uninstall-JindaStorePowerShell7 }
        }
    }

    Write-Host ''
    if (-not $onlyStep -or $options.CheckWindowsUpdates) {
        $updateStep = if ($options.CheckWindowsUpdates) { 'Check Windows Update' } else { 'Read Windows Update status' }
        Invoke-JindaStep $updateStep { Write-JindaWindowsUpdateStatus -CheckForUpdates:$options.CheckWindowsUpdates }
    }
    if (-not $onlyStep) {
        Write-Host ''
        Write-JindaWindowsVersion -IncludeSupport
    }

    Write-JindaProgress 'Jinda setup: selected steps processed' $setupTimer 100
    if ($winrmPowerShellCode -eq 3010 -or $installCode -eq 3010 -or $configCode -eq 3010 -or $sshCode -eq 3010) {
        Write-Host 'Jinda setup completed. Restart Windows to apply the changes.'
        return 3010
    }
    Write-Host 'Jinda setup completed.'
    return 0
}

# Dot-sourcing defines functions only, for tests.
if ($MyInvocation.InvocationName -ne '.') {
    $build = 'Jinda init 1.19.5 | Last modified: 2026-12-19 15:17:28 +01:00'
    $startupLog = $null
    $startupTranscript = $false
    $startupLogHandled = $false
    $logPreparationCode = $null
    $options = $null
    $exitCode = 1
    $userOnlySteps = @('DisableRecommendationsAndOffers', 'RemoveUserDiscord', 'WindowsHelloPin', 'InstallRemoteComputerId')
    try {
        if (-not $RuntimeReady -and -not $LogUploadStage) {
            Write-Host $build
            Write-Host "[START] init.ps1 | $(Get-JindaPowerShellRuntimeDescription) | setup entry"
        }
        if ($WhatIfPreference) {
            $exitCode = Invoke-JindaInitialization -WhatIf
        } elseif ($LogUploadStage -eq 'Prepare') {
            $exitCode = Invoke-JindaLogUploadPreparation -ScriptPath $PSCommandPath -Build $build -RuntimeReady:$RuntimeReady
        } elseif ($LogUploadStage -eq 'Publish') {
            if (-not (Test-JindaAdministrator)) { throw 'Administrator privileges are required for DS218 device credentials.' }
            Publish-JindaStartupLog -Path $StartupLogPath
            $exitCode = 0
        } elseif (-not $RuntimeReady) {
            $logPreparationProblem = $null
            try {
                $logPreparationCode = Invoke-JindaLogUploadPreparation -ScriptPath $PSCommandPath -Build $build
                if ($logPreparationCode -notin @(0, 3010)) {
                    $logPreparationProblem = "Preparation exited with code $logPreparationCode."
                }
            } catch {
                $logPreparationProblem = $_.Exception.Message
            }
            try {
                $startupFolder = Join-Path $env:LOCALAPPDATA 'JindaOperations\Logs'
                New-Item -ItemType Directory -Path $startupFolder -Force -ErrorAction Stop | Out-Null
                $startupLog = Join-Path $startupFolder ("init-startup-{0}-{1}.log" -f (Get-Date -Format 'yyyyMMdd-HHmmss'), $PID)
                Start-Transcript -LiteralPath $startupLog -ErrorAction Stop | Out-Null
                $startupTranscript = $true
                Write-Host $build
            } catch {
                $startupLog = $null
                Write-Warning "Could not start the pre-UAC log: $($_.Exception.Message)"
            }
            if ($logPreparationProblem) {
                Write-Warning "DS218 log upload preparation failed. Setup will continue and keep local logs. $logPreparationProblem"
            }
            $choiceArguments = @{}
            foreach ($name in (Get-Command Get-JindaSetupOptions).Parameters.Keys) {
                if ($PSBoundParameters.ContainsKey($name)) { $choiceArguments[$name] = $PSBoundParameters[$name] }
            }
            $options = Invoke-JindaStep 'Collect setup choices' { Get-JindaSetupOptions @choiceArguments -IncludeStartup }
            Invoke-JindaStep 'Check prerequisites for the selected steps' {
                Resolve-JindaSetupDependencies -Options $options -RegisterWinGet $RegisterWinGet -AllowOnly
            }
            Invoke-JindaStep 'Check LAN selection for remote access' { Set-JindaSetupLan -Options $options -Address $LanIPAddress }
            try {
                if ($options.DisableRecommendationsAndOffers) {
                    Invoke-JindaStep 'Turn off Windows recommendations and offers for the current user' { Disable-JindaRecommendationsAndOffers }
                }
                if ($options.RemoveUserDiscord) {
                    if ($options.RegisterWinGet -and (Test-JindaWinGetRegistrationNeeded)) {
                        Invoke-JindaStep 'Register WinGet for the current Windows account' { Register-JindaExistingWinGet }
                    }
                    Invoke-JindaStep 'Uninstall Discord for the current user' { Uninstall-JindaDiscord -Scope user }
                }
                if ($options.WindowsHelloPin) {
                    $WindowsHelloStatus = Invoke-JindaStep 'Open Windows Hello PIN setup' { Invoke-JindaWindowsHelloPinSetup -Choice Yes }
                }
                if ($options.InstallRemoteComputerId) {
                    Invoke-JindaStep 'Set up Remote Computer ID for the current Windows account' { Install-JindaRemoteComputerId }
                }
            } finally {
                if ($options.OnlyStep -in $userOnlySteps) { Write-JindaRemoteAccessSummary }
            }
        } else {
            if ($StartupLogPath) { Publish-JindaStartupLog -Path $StartupLogPath }
            if (-not $SetupPlan) { throw 'Relaunch setup from its normal start command to select the options first.' }
            $options = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($SetupPlan)) | ConvertFrom-Json -ErrorAction Stop
        }
        if ($startupTranscript) {
            Stop-Transcript | Out-Null
            $startupTranscript = $false
        }
        if ($options) {
            if ($startupLog -and (Test-JindaAdministrator)) {
                Publish-JindaStartupLog -Path $startupLog
                $startupLogHandled = $true
            }
            if ($options.OnlyStep -in $userOnlySteps) {
                $exitCode = 0
            } else {
                $planJson = $options | ConvertTo-Json -Compress
                $encodedPlan = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($planJson))
                $scriptArguments = @('-Keyboard', $Keyboard, '-SetupPlan', $encodedPlan, '-WindowsHelloStatus', $WindowsHelloStatus)
                $forwardStartupLog = $startupLog -and -not $startupLogHandled
                if ($forwardStartupLog) { $scriptArguments += @('-StartupLogPath', $startupLog) }
                if ($RepairWinGet -and -not $options.OnlyStep) { $scriptArguments += '-RepairWinGet' }
                if ($SshPublicKey -and (-not $options.OnlyStep -or $options.OpenSSH)) { $scriptArguments += @('-SshPublicKey', $SshPublicKey) }
                $exitCode = Invoke-JindaManagedScript -ScriptPath $PSCommandPath -ScriptArguments $scriptArguments -RuntimeReady:$RuntimeReady -WindowsPowerShell:([bool]$options.RemoveStorePowerShell7) -Work {
                    Write-Host $build
                    try {
                        Invoke-JindaInitialization -Keyboard $Keyboard -RepairWinGet:$RepairWinGet -SshPublicKey $SshPublicKey -WindowsHelloStatus $WindowsHelloStatus -SetupOptions $options
                    } finally { Write-JindaRemoteAccessSummary }
                }
                if ($forwardStartupLog) { $startupLogHandled = $true }
            }
        }
        if ($exitCode -eq 0 -and $logPreparationCode -eq 3010) { $exitCode = 3010 }
    }
    catch {
        Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
        if ($startupLog -and -not $startupTranscript) {
            Add-Content -LiteralPath $startupLog -Value "ERROR: $($_.Exception.Message)" -ErrorAction SilentlyContinue
        }
    }
    finally {
        if ($startupTranscript) { Stop-Transcript -ErrorAction SilentlyContinue | Out-Null }
        if ($startupLog -and -not $startupLogHandled) {
            try {
                if ($null -ne $logPreparationCode -and -not (Test-JindaAdministrator)) {
                    $arguments = @('-LogUploadStage', 'Publish', '-StartupLogPath', $startupLog, '-RuntimeReady')
                    $null = Invoke-JindaChildProcess -Executable (Get-JindaPowerShell) -ScriptPath $PSCommandPath -ScriptArguments $arguments -Elevate -NonInteractive
                } else {
                    Publish-JindaStartupLog -Path $startupLog
                }
            } catch { Write-Warning "Startup log kept locally at $startupLog. $($_.Exception.Message)" }
        }
    }
    exit $exitCode
}
