#Requires -Version 5.1
# Auteur: Alexander (eerste Git-commit), Codex (AI) (deze wijziging)
# Datum aanmaak: 2026-10-11
# Laatste wijziging: 2026-12-17
# Doel: Dedicated Windows-pc configureren, inclusief de omvang van de gebeurtenislogboeken.
# AI-chatnaam: Onbekend
# AI-chatlink: Onbekend
# Wijzigingshistorie:
# 2026-12-17 - Toon bij start de PowerShell-versie, het releasekanaal en het installatietype - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Pas de timers voor slaapstand en sluimerstand op netstroom aan met powercfg - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Selecteer voor WinRM het geregistreerde MSI-pakket van PowerShell 7.6 LTS en deel de voortgangsweergave - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Benoem de scriptuitvoering en de actieve stap in console en log - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Sla de algemene Windows-configuratie over als init.ps1 alleen een gekozen stap uitvoert - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-09 - Codex (AI): Kies een systeeminstallatie van PowerShell voor WinRM - Controleer SSH- en WinRM-toegang - codex://threads/01a259e7-82e1-74e1-9e92-ee564da4390d
# 2026-11-26 - Loggrootten voor dedicated pc's - Onderzoek PRD1-storingen - codex://threads/01a212db-2b23-7b41-af70-10f760bca0ee
# 2026-12-09 - WinRM vanaf Nagios op de Oss Reolink-pc - Controleer SSH- en WinRM-toegang - codex://threads/01a259e7-82e1-74e1-9e92-ee564da4390d
# 2026-12-09 - Breid WinRM vanaf Nagios uit naar de dedicated pc's in Oss - Controleer SSH- en WinRM-toegang - codex://threads/01a259e7-82e1-74e1-9e92-ee564da4390d
# 2026-12-09 - Sta de Heesch Nagios-peer toe voor WinRM op dedicated pc's - Controleer SSH- en WinRM-toegang - codex://threads/01a259e7-82e1-74e1-9e92-ee564da4390d
<#
.SYNOPSIS
Configure Windows 11: English (US), a US keyboard and optional remote access.
.DESCRIPTION
Installs the en-US display language pack when needed and configures the system,
sign-in screen, system accounts, new users and the current user.
Requests administrator privileges and selects the latest installed stable PowerShell 7+.
Windows configuration runs internally in Windows PowerShell 5.1. Restart afterwards.
RDP and WinRM are enabled only when their individual switches are specified.
Selected remote access and IPv4 ping allow the LAN and a WireGuard management address.
WinRM setup also allows the site-specific Nagios source, 10.6.0.4 in Oss
and 10.6.0.3 in Heesch.
These address restrictions are retained when the script is run again.
Adds Jinda Operations as a managed bookmark in Chrome and Edge for all Windows users.
Personal bookmarks are unchanged; Edge excludes profiles signed in with a personal Microsoft account.
Disables age-based password expiration for existing and future local Windows accounts.
Enables automatic Microsoft Store updates and requests a background scan.
.PARAMETER Keyboard
US (default) or USInternational. Regional date and number formats are preserved.
.PARAMETER EnableRemoteDesktop
Enables RDP with NLA. Without this switch, RDP settings are unchanged.
.PARAMETER EnableWinRM
Enables Windows PowerShell and the latest installed stable PowerShell 7 remoting.
Connect with -ConfigurationName PowerShell.7. Without this switch, WinRM settings are unchanged.
.PARAMETER LanIPAddress
Active IPv4 address on this PC; required when a remote access option is selected.
.PARAMETER RemoveBundledApps
Uninstall the LinkedIn and Microsoft Solitaire Collection Appx packages for all users and remove provisioning for new profiles.
.PARAMETER LockChromeDownloads
Require Chrome downloads to use the Downloads folder in each Windows user profile.
.PARAMETER KeepPcOnline
Prevent idle sleep on AC power, including after an unattended wake, and set the fixed AC hibernation timeout to zero.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [ValidateSet('US', 'USInternational')]
    [string]$Keyboard = 'US',
    [switch]$EnableRemoteDesktop,
    [switch]$EnableWinRM,
    [string]$LanIPAddress,
    [switch]$RemoveBundledApps,
    [Parameter(DontShow = $true)][switch]$RuntimeReady,
    [Parameter(DontShow = $true)][switch]$WindowsLanguageWorker,
    [switch]$LockChromeDownloads,
    [switch]$KeepPcOnline,
    [switch]$SelectedStepsOnly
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
    & $Executable @arguments | Out-Host
    return $LASTEXITCODE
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
        if ($transcriptStarted) { $null = Stop-Transcript -ErrorAction SilentlyContinue }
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

# BEGIN LAN remote access adapted from strato-kor-ansible/tools/windows-lan-remote-access/Enable-LanRemoteAccess.ps1.
function Get-LanIPv4Subnet {
    param(
        [Parameter(Mandatory)][System.Net.IPAddress]$Address,
        [Parameter(Mandatory)][ValidateRange(1, 30)][int]$PrefixLength
    )
    if ($Address.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork) {
        throw 'This script supports IPv4 LANs only.'
    }
    $bytes = $Address.GetAddressBytes()
    for ($index = 0; $index -lt 4; $index++) {
        $bits = [Math]::Min(8, [Math]::Max(0, $PrefixLength - ($index * 8)))
        $mask = if ($bits -eq 0) { 0 } else { (255 -shl (8 - $bits)) -band 255 }
        $bytes[$index] = $bytes[$index] -band $mask
    }
    return (($bytes -join '.') + '/' + $PrefixLength)
}

function Assert-LanRemoteAccessAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Open Windows PowerShell as administrator and run the script again.'
    }
}

function Get-JindaPowerShell7RemotingRuntime {
    $runtime = Get-JindaWinRMPowerShellRuntime
    if (-not $runtime) {
        throw 'WinRM requires the system-wide PowerShell 7.6 LTS MSI. Run init.ps1 to prepare it and enable WinRM.'
    }
    return $runtime
}

function Enable-JindaPowerShell7Endpoint {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()
    $ErrorActionPreference = 'Stop'
    if (-not $PSCmdlet.ShouldProcess('PowerShell.7', 'Enable remoting with this PowerShell installation')) { return }
    if ($PSVersionTable.PSEdition -ne 'Core' -or $PSVersionTable.PSVersion.Major -ne 7 -or $PSVersionTable.PSVersion.Minor -ne 6 -or
        $PSVersionTable.PSVersion.ToString() -match '-') {
        throw 'The WinRM endpoint worker must run in stable PowerShell 7.6 LTS.'
    }
    Enable-PSRemoting -SkipNetworkProfileCheck -Force -Confirm:$false -ErrorAction Stop
    $endpoint = Get-PSSessionConfiguration -Name 'PowerShell.7' -ErrorAction Stop
    $versionedName = 'PowerShell.' + $PSVersionTable.PSVersion.ToString()
    $expectedPlugin = (Get-WSManInstance -ResourceURI 'winrm/config/plugin' -SelectorSet @{ Name = $versionedName } -ErrorAction Stop).Filename
    $plugin = (Get-WSManInstance -ResourceURI 'winrm/config/plugin' -SelectorSet @{ Name = 'PowerShell.7' } -ErrorAction Stop).Filename
    if (-not $expectedPlugin) { throw 'The version-specific PowerShell 7 WinRM plugin was not found.' }
    # Enable-PSRemoting keeps existing endpoints. Refresh an older major-name
    # endpoint from this runtime while retaining its access-control descriptor.
    # PSVersion metadata omits the patch number, so compare versioned plugin paths.
    if ($plugin -ine $expectedPlugin) {
        $parameters = @{ Name = 'PowerShell.7'; Force = $true; Confirm = $false; ErrorAction = 'Stop' }
        if (-not $endpoint.SecurityDescriptorSddl) { throw 'Cannot preserve the existing PowerShell.7 endpoint permissions.' }
        $parameters.SecurityDescriptorSddl = $endpoint.SecurityDescriptorSddl
        Register-PSSessionConfiguration @parameters | Out-Null
        $endpoint = Get-PSSessionConfiguration -Name 'PowerShell.7' -ErrorAction Stop
        $plugin = (Get-WSManInstance -ResourceURI 'winrm/config/plugin' -SelectorSet @{ Name = 'PowerShell.7' } -ErrorAction Stop).Filename
    }
    $endpointVersion = [version]$endpoint.PSVersion
    if ($plugin -ine $expectedPlugin -or $endpointVersion.Major -ne 7 -or
        $endpointVersion.Minor -ne $PSVersionTable.PSVersion.Minor -or
        [string]$endpoint.Enabled -ne 'True') {
        throw 'PowerShell.7 endpoint verification failed: it must be enabled and use the selected PowerShell version.'
    }
    Write-Host "WinRM endpoint PowerShell.7 is enabled for PowerShell $($PSVersionTable.PSVersion)."
}

function Invoke-JindaPowerShell7Remoting {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param([Parameter(Mandatory)][string]$Executable)
    $ErrorActionPreference = 'Stop'
    $PSNativeCommandUseErrorActionPreference = $false
    if (-not $PSCmdlet.ShouldProcess($Executable, 'Configure the PowerShell.7 WinRM endpoint')) { return }
    # Run the function in the native runtime, never through the 5.1 compatibility layer.
    $command = '$ErrorActionPreference = ''Stop''; try { & {' +
        ${function:Enable-JindaPowerShell7Endpoint}.ToString() +
        '}; exit 0 } catch { [Console]::Error.WriteLine($_.Exception.Message); exit 1 }'
    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($command))
    & $Executable -NoProfile -NonInteractive -ExecutionPolicy Bypass -OutputFormat Text -EncodedCommand $encoded | Out-Host
    if ($LASTEXITCODE -ne 0) {
        throw "PowerShell 7 WinRM configuration failed (exit code $LASTEXITCODE)."
    }
}

function Get-LanRemoteAccessPlan {
    param(
        [Parameter(Mandatory)][System.Net.IPAddress]$Address,
        [switch]$EnableRemoteDesktop,
        [switch]$EnableWinRM,
        [switch]$SkipPing
    )

    if (-not $EnableRemoteDesktop -and -not $EnableWinRM) { throw 'Select at least one remote access option.' }

    if ($PSVersionTable.PSEdition -ne 'Desktop') {
        throw 'Use Windows PowerShell 5.1 (powershell.exe), not PowerShell 7 (pwsh.exe).'
    }
    $powerShell7 = $null
    if ($EnableWinRM) { $powerShell7 = Get-JindaPowerShell7RemotingRuntime }
    $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
    $edition = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction Stop
    if ($os.ProductType -ne 1 -or [int]$os.BuildNumber -lt 22000 -or
        $edition.EditionID -notmatch '^(Professional|Enterprise|Education|IoTEnterprise)') {
        throw 'This script requires Windows 11 Pro/Enterprise/Education with RDP host support.'
    }

    $addresses = @(Get-NetIPAddress -AddressFamily IPv4 -IPAddress $Address.IPAddressToString -ErrorAction SilentlyContinue |
        Where-Object { $_.AddressState -eq 'Preferred' })
    if ($addresses.Count -ne 1) {
        throw "Target address $Address must match exactly one active interface on this PC. Nothing will be changed."
    }
    $lan = $addresses[0]
    $subnet = Get-LanIPv4Subnet -Address $Address -PrefixLength $lan.PrefixLength
    $profiles = @(Get-NetConnectionProfile -InterfaceIndex $lan.InterfaceIndex -ErrorAction Stop)
    if ($profiles.Count -ne 1) { throw 'Cannot identify a unique network profile for the LAN interface.' }
    $category = [string]$profiles[0].NetworkCategory
    $firewallProfileName = if ($category -eq 'DomainAuthenticated') { 'Domain' } else { $category }
    $firewallProfile = Get-NetFirewallProfile -PolicyStore ActiveStore -Name $firewallProfileName -ErrorAction Stop
    if ([string]$firewallProfile.Enabled -ne 'True') {
        throw "Windows Firewall is disabled for $firewallProfileName. LAN access restrictions cannot be applied."
    }
    if ([string]$firewallProfile.AllowLocalFirewallRules -eq 'False') {
        throw 'Policy does not allow local firewall rules. Update the central policy; this script will not override it.'
    }

    $port = $null
    if ($EnableRemoteDesktop) {
        $policy = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services' -ErrorAction SilentlyContinue
        if ($null -ne $policy -and $policy.PSObject.Properties['fDenyTSConnections'] -and $policy.fDenyTSConnections -eq 1) {
            throw 'RDP is blocked by policy. Nothing will be changed.'
        }
        $rdp = Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -ErrorAction Stop
        $port = [int]$rdp.PortNumber
        if ($port -lt 1 -or $port -gt 65535 -or $port -eq 5985) { throw 'The existing RDP port is invalid or conflicts with WinRM.' }
    }

    # Internal rule names are independent of the Windows display language.
    $ruleNames = @()
    if ($EnableWinRM) { $ruleNames += 'WINRM-*' }
    if ($EnableRemoteDesktop) { $ruleNames += 'RemoteDesktop*' }
    $rules = @(Get-NetFirewallRule -PolicyStore PersistentStore -Name $ruleNames -ErrorAction SilentlyContinue |
        Where-Object { $_.Direction -eq 'Inbound' })
    if ($EnableRemoteDesktop) {
        foreach ($required in @('RemoteDesktop-UserMode-In-TCP', 'RemoteDesktop-UserMode-In-UDP')) {
            if ($required -notin $rules.Name) { throw "A required Windows default rule is missing: $required. Nothing will be changed." }
        }
    }
    if ($EnableWinRM -and @($rules | Where-Object { $_.Name -like 'WINRM-HTTP-In-TCP*' }).Count -eq 0) {
        throw 'Windows default rules for WinRM are missing. Nothing will be changed.'
    }
    $managed = @(Get-NetFirewallRule -PolicyStore ActiveStore -Name $rules.Name -ErrorAction Stop)
    $pingRuleName = 'Jinda-LAN-WireGuard-ICMPv4-In'
    if (-not $SkipPing) {
        $managed += @(Get-NetFirewallRule -PolicyStore ActiveStore -Name $pingRuleName -ErrorAction SilentlyContinue)
    }
    if (@($managed | Where-Object { $_.PolicyStoreSourceType -eq 'GroupPolicy' }).Count) {
        throw 'One of the required firewall rules is centrally managed. Nothing will be changed.'
    }

    $managementAddress = Get-JindaWireGuardManagementAddress -LanAddress $Address.IPAddressToString
    if (-not $managementAddress) { $managementAddress = '10.6.0.3' }
    $remoteAddresses = @($subnet, $managementAddress)
    $winrmRemoteAddresses = $remoteAddresses
    # The Oss reception PC is on the upstream Zyxel LAN.
    if ($EnableWinRM -and ($Address.IPAddressToString -like '192.168.50.*' -or
        $Address.IPAddressToString -eq '192.168.0.81')) {
        $winrmRemoteAddresses += '10.6.0.4'
    }
    elseif ($EnableWinRM -and $Address.IPAddressToString -like '192.168.52.*') {
        $winrmRemoteAddresses += '10.6.0.3'
    }
    [pscustomobject]@{
        Computer = $env:COMPUTERNAME
        Address = $Address.IPAddressToString
        InterfaceAlias = [string]$lan.InterfaceAlias
        Subnet = $subnet
        RemoteAddresses = $remoteAddresses
        WinRMRemoteAddresses = $winrmRemoteAddresses
        PingRemoteAddresses = @($subnet, '10.6.0.3')
        PingRuleName = $pingRuleName
        SkipPing = [bool]$SkipPing
        NetworkProfile = $category
        WinRMPort = 5985
        RDPPort = $port
        EnableRemoteDesktop = [bool]$EnableRemoteDesktop
        EnableWinRM = [bool]$EnableWinRM
        PowerShell7 = $powerShell7
        RuleNames = $ruleNames
        Rules = $rules
    }
}

function Set-LanRemoteAccessRuleScope {
    param([Parameter(Mandatory)]$Plan)
    $interfacePattern = [System.Management.Automation.WildcardPattern]::Escape($Plan.InterfaceAlias)
    foreach ($rule in $Plan.Rules) {
        # Preserve enabled/disabled state here. Only the three required rule types
        # are enabled below; compatibility, HTTPS and shadowing rules stay as found.
        $remoteAddresses = $Plan.RemoteAddresses
        if ($rule.Name -like 'WINRM-HTTP-In-TCP*') {
            $remoteAddresses = $Plan.WinRMRemoteAddresses
        }
        Set-NetFirewallRule -PolicyStore PersistentStore -Name $rule.Name -Profile Any `
            -LocalAddress $Plan.Address -RemoteAddress $remoteAddresses `
            -InterfaceAlias $interfacePattern -EdgeTraversalPolicy Block -ErrorAction Stop
    }
}

function Set-LanRemoteAccessPingRule {
    param([Parameter(Mandatory)]$Plan)
    $parameters = @{
        PolicyStore = 'PersistentStore'
        Enabled = 'True'
        Direction = 'Inbound'
        Action = 'Allow'
        Profile = 'Any'
        Protocol = 'ICMPv4'
        IcmpType = '8'
        LocalAddress = $Plan.Address
        RemoteAddress = $Plan.PingRemoteAddresses
        InterfaceAlias = [System.Management.Automation.WildcardPattern]::Escape($Plan.InterfaceAlias)
        EdgeTraversalPolicy = 'Block'
        ErrorAction = 'Stop'
    }
    if (Get-NetFirewallRule -PolicyStore PersistentStore -Name $Plan.PingRuleName -ErrorAction SilentlyContinue) {
        Set-NetFirewallRule -Name $Plan.PingRuleName @parameters
    }
    else {
        New-NetFirewallRule -Name $Plan.PingRuleName -DisplayName 'Jinda - IPv4 ping from LAN and WireGuard' @parameters | Out-Null
    }
}

function Invoke-LanRemoteAccessSetup {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param([Parameter(Mandatory)]$Plan)
    $ErrorActionPreference = 'Stop'
    $action = if ($Plan.SkipPing) { 'Enable selected remote access for the configured source addresses' }
        else { 'Enable selected remote access and IPv4 ping for the configured source addresses' }
    if (-not $PSCmdlet.ShouldProcess($Plan.Address, $action)) { return }
    Assert-LanRemoteAccessAdministrator
    # Scope the rules before enabling, and again afterwards because Microsoft's
    # remoting setup may update standard firewall rules itself.
    Invoke-JindaStep "Scope remote access rules in Windows Defender Firewall with Advanced Security on $env:COMPUTERNAME" {
        Set-LanRemoteAccessRuleScope -Plan $Plan
    }
    if ($Plan.EnableWinRM) {
        try {
            Invoke-JindaStep 'WinRM: enable Windows PowerShell remoting' {
                Enable-PSRemoting -SkipNetworkProfileCheck -Force -Confirm:$false -ErrorAction Stop
            }
            Invoke-JindaStep "WinRM: configure the PowerShell $($Plan.PowerShell7.Version) endpoint" {
                Invoke-JindaPowerShell7Remoting -Executable $Plan.PowerShell7.Path
            }
        }
        finally {
            # Include any extra standard rule created by Microsoft's setup.
            $Plan.Rules = @(Get-NetFirewallRule -PolicyStore PersistentStore -Name $Plan.RuleNames -ErrorAction Stop |
                Where-Object { $_.Direction -eq 'Inbound' })
            Set-LanRemoteAccessRuleScope -Plan $Plan
        }
        foreach ($rule in $Plan.Rules | Where-Object { $_.Name -like 'WINRM-HTTP-In-TCP*' }) {
            Set-NetFirewallRule -PolicyStore PersistentStore -Name $rule.Name -Enabled True `
                -Protocol TCP -LocalPort $Plan.WinRMPort -ErrorAction Stop
        }
        # Keep Windows authentication and encrypted WinRM messages, including over HTTP.
        # Even a redundant WSMan write can fail on a Public network after successful
        # remoting setup. Read both settings first and only correct known deviations.
        $serviceSettings = Get-WSManInstance -ResourceURI 'winrm/config/service' -ErrorAction Stop
        $authSettings = Get-WSManInstance -ResourceURI 'winrm/config/service/auth' -ErrorAction Stop
        if ([string]$serviceSettings.AllowUnencrypted -notin @('true', 'false') -or
            [string]$authSettings.Basic -notin @('true', 'false')) {
            throw 'WinRM security settings could not be determined. No security settings have been written.'
        }
        if ([string]$serviceSettings.AllowUnencrypted -ine 'false') {
            Write-Host 'Disabling unencrypted WinRM messages (AllowUnencrypted was enabled).'
            Set-WSManInstance -ResourceURI 'winrm/config/service' `
                -ValueSet @{ AllowUnencrypted = 'false' } -ErrorAction Stop | Out-Null
            $serviceSettings = Get-WSManInstance -ResourceURI 'winrm/config/service' -ErrorAction Stop
        }
        if ([string]$authSettings.Basic -ine 'false') {
            Write-Host 'Disabling WinRM Basic authentication (Basic was enabled).'
            Set-WSManInstance -ResourceURI 'winrm/config/service/auth' `
                -ValueSet @{ Basic = 'false' } -ErrorAction Stop | Out-Null
            $authSettings = Get-WSManInstance -ResourceURI 'winrm/config/service/auth' -ErrorAction Stop
        }
        if ([string]$serviceSettings.AllowUnencrypted -ine 'false' -or [string]$authSettings.Basic -ine 'false') {
            throw 'WinRM security verification failed: AllowUnencrypted and Basic must both be disabled.'
        }
        Write-Host 'WinRM security verified: AllowUnencrypted=False; Basic=False. Settings already correct were left unchanged.'
        Test-WSMan -ComputerName localhost -ErrorAction Stop | Out-Null
    }
    # Enable the scoped RDP rules before touching the listener. Do not restart
    # TermService: an existing RDP session should not be forcibly disconnected.
    if ($Plan.EnableRemoteDesktop) {
        Invoke-JindaStep "RDP: enable Remote Desktop and start TermService on port $($Plan.RDPPort)" {
            Set-NetFirewallRule -PolicyStore PersistentStore -Name 'RemoteDesktop-UserMode-In-TCP' `
                -Enabled True -Protocol TCP -LocalPort $Plan.RDPPort -ErrorAction Stop
            Set-NetFirewallRule -PolicyStore PersistentStore -Name 'RemoteDesktop-UserMode-In-UDP' `
                -Enabled True -Protocol UDP -LocalPort $Plan.RDPPort -ErrorAction Stop
            Set-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server' `
                -Name fDenyTSConnections -Value 0 -ErrorAction Stop
            Set-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' `
                -Name UserAuthentication -Value 1 -ErrorAction Stop
            Set-Service -Name TermService -StartupType Automatic -ErrorAction Stop
            Start-Service -Name TermService -ErrorAction Stop
        }
    }

    if (-not $Plan.SkipPing) { Set-LanRemoteAccessPingRule -Plan $Plan }

    $services = @()
    $ports = @()
    if ($Plan.EnableWinRM) { $services += 'WinRM'; $ports += $Plan.WinRMPort }
    if ($Plan.EnableRemoteDesktop) { $services += 'TermService'; $ports += $Plan.RDPPort }
    Get-Service -Name $services -ErrorAction Stop | Select-Object Name, Status, StartType
    Get-NetTCPConnection -State Listen -ErrorAction Stop |
        Where-Object { $_.LocalPort -in $ports } |
        Select-Object LocalAddress, LocalPort, State
    Write-Host 'Settings applied. Test connectivity and sign-in from the other PC.'
    if ($Plan.EnableRemoteDesktop) {
        Write-Host ("Allowed source addresses for RDP: {0}." -f ($Plan.RemoteAddresses -join ', '))
    }
    if ($Plan.EnableWinRM) {
        Write-Host ("Allowed source addresses for WinRM: {0}." -f ($Plan.WinRMRemoteAddresses -join ', '))
    }
    if (-not $Plan.SkipPing) { Write-Host ("Allowed source addresses for IPv4 ping: {0}." -f ($Plan.PingRemoteAddresses -join ', ')) }
    Write-Host 'This script does not configure WinRM client authentication (such as TrustedHosts/HTTPS).'
    if ($Plan.EnableWinRM) {
        Write-Host "For PowerShell 7, connect with: Enter-PSSession -ComputerName $($Plan.Address) -ConfigurationName PowerShell.7 -Authentication Negotiate -Credential (Get-Credential)"
        Write-Host 'Without -ConfigurationName PowerShell.7, the client still selects Windows PowerShell 5.1.'
    }
}
# END LAN remote access.

function Test-JindaEnglishLanguagePack {
    param([string]$Language = 'en-US')

    # Deze cmdlet geeft een List terug als een enkel pipeline-object.
    $packages = Get-InstalledLanguage -Language $Language -ErrorAction Stop
    foreach ($package in $packages) {
        if ($package.LanguageId -eq $Language -and [string]$package.LanguagePacks -match 'LpCab|LXP') {
            return $true
        }
    }
    return $false
}

function Install-JindaEnglishLanguagePack {
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $activity = 'Download and install the en-US display language pack'
    Write-JindaProgress $activity $timer
    # CopyToSettings would also change regional formats.
    $job = Install-Language -Language 'en-US' -ExcludeFeatures -AsJob -ErrorAction Stop
    $finished = $false
    try {
        while (-not (Wait-Job -Job $job -Timeout 5 -ErrorAction Stop)) { Write-JindaProgress $activity $timer }
        $finished = $true
        $null = Receive-Job -Job $job -ErrorAction Stop
        if ($job.State -ne 'Completed') { throw "Windows language installation ended in state $($job.State)." }
        Write-JindaProgress $activity $timer 100
    }
    finally { if ($finished) { Remove-Job -Job $job -ErrorAction SilentlyContinue } }
}

function Set-JindaWindowsEnglish {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param(
        [ValidateSet('US', 'USInternational')]
        [string]$Keyboard = 'US'
    )

    Set-StrictMode -Version Latest
    $ErrorActionPreference = 'Stop'

    if ($PSVersionTable.PSEdition -ne 'Desktop' -or -not [Environment]::Is64BitProcess) {
        throw 'The internal language configuration requires 64-bit Windows PowerShell 5.1.'
    }

    $windows = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    if ($windows.InstallationType -ne 'Client' -or [int]$windows.CurrentBuildNumber -lt 22000) {
        throw 'This script requires Windows 11.'
    }
    if ($windows.EditionID -match 'SingleLanguage|CountrySpecific') {
        throw 'This Windows edition does not support changing the display language. Use an edition such as Windows 11 Pro.'
    }

    Import-Module International -ErrorAction Stop
    Import-Module LanguagePackManagement -ErrorAction Stop
    $requiredCommands = @(
        'Get-InstalledLanguage', 'Install-Language', 'Set-SystemPreferredUILanguage',
        'Get-SystemPreferredUILanguage', 'New-WinUserLanguageList', 'Get-WinUserLanguageList',
        'Set-WinUserLanguageList', 'Set-WinUILanguageOverride', 'Set-WinSystemLocale',
        'Set-WinDefaultInputMethodOverride', 'Set-WinCultureFromLanguageListOptOut',
        'Copy-UserInternationalSettingsToSystem'
    )
    foreach ($command in $requiredCommands) {
        $null = Get-Command -Name $command -ErrorAction Stop
    }

    $inputTip = if ($Keyboard -eq 'USInternational') { '0409:00020409' } else { '0409:00000409' }
    Write-Host "Windows display language: en-US; keyboard: $Keyboard ($inputTip)."
    Write-Host "Preserving regional date and number formats: $((Get-Culture).Name)."
    Write-Host 'Scope: system default, sign-in screen, system accounts, new users and the current account.'
    Write-Host 'Other existing users keep their personal language settings.'

    # Alle instellingen en downloads staan achter deze ene WhatIf-controle.
    if (-not $PSCmdlet.ShouldProcess('Windows 11', 'Set English (US) and the selected keyboard as defaults')) {
        return
    }
    if (-not (Test-JindaAdministrator)) {
        throw 'Open Windows PowerShell using Run as administrator and start the script again.'
    }
    if ([Security.Principal.WindowsIdentity]::GetCurrent().IsSystem) {
        throw 'Run this script from a signed-in user account with administrator privileges, not as SYSTEM.'
    }

    if (-not (Test-JindaEnglishLanguagePack)) {
        Write-Host 'Downloading and installing the en-US display language pack. This may take several minutes...'
        # Geen CopyToSettings: dat zou ook de regionale notatie veranderen.
        Install-JindaEnglishLanguagePack
        if (-not (Test-JindaEnglishLanguagePack)) {
            throw 'The en-US display language pack is not available yet. Restart Windows and run the script again.'
        }
    } else {
        Write-Host 'The en-US display language pack is already installed. Skipping the download.'
    }

    $languageList = New-WinUserLanguageList -Language 'en-US'
    $languageList[0].InputMethodTips.Clear()
    $languageList[0].InputMethodTips.Add($inputTip)
    # Engels wordt de eerste voorkeur; overige talen blijven beschikbaar.
    foreach ($existingLanguage in (Get-WinUserLanguageList)) {
        if ($existingLanguage.LanguageTag -eq 'en-US') { continue }
        if ($existingLanguage.LanguageTag -eq 'en-GB' -and -not (Test-JindaEnglishLanguagePack -Language 'en-GB')) {
            Write-Host 'Skipping the en-GB language preference because en-US is available and en-GB has no installed display language pack.'
            continue
        }
        $languageList.Add($existingLanguage)
    }

    # Voorkom dat de Engelse UI ook datum- en getalnotatie omzet naar Amerikaans.
    Write-Host 'Setting the Windows language and keyboard, then copying settings to system accounts and new users...'
    Set-WinCultureFromLanguageListOptOut -OptOut $true
    Set-SystemPreferredUILanguage -Language 'en-US'
    Set-WinSystemLocale -SystemLocale 'en-US'
    Set-WinUserLanguageList -LanguageList $languageList -Force
    Set-WinUILanguageOverride -Language 'en-US'
    Set-WinDefaultInputMethodOverride -InputTip $inputTip
    Copy-UserInternationalSettingsToSystem -WelcomeScreen $true -NewUser $true

    if ([string](Get-SystemPreferredUILanguage) -ne 'en-US') {
        throw 'The system language preference is not en-US after configuration. Check whether organization policy blocks the setting.'
    }
    Write-Host 'English (US) is set as the system default. Restart Windows to apply all changes.'
    Write-Host 'Country/region and time zone are unchanged. New accounts inherit the region of the current account.'
    Write-Host 'For other existing accounts, set the personal display language separately if needed.'
}



# BEGIN managed browser bookmarks.
function Assert-JindaBookmarkNodes {
    param([AllowEmptyCollection()][object[]]$Nodes, [int]$Depth = 0)
    if ($Depth -gt 40) { throw 'The existing bookmark policy is too deeply nested; it has not been changed.' }
    foreach ($node in $Nodes) {
        if ($null -eq $node -or $node -isnot [pscustomobject]) { throw 'The existing bookmark policy contains an invalid entry.' }
        $properties = $node.PSObject.Properties
        if ($properties['toplevel_name']) {
            if ($Depth -ne 0 -or $node.toplevel_name -isnot [string] -or @($properties).Count -ne 1) {
                throw 'The existing bookmark policy has an invalid top-level folder name.'
            }
            continue
        }
        if (-not $properties['name'] -or $node.name -isnot [string]) { throw 'The existing bookmark policy contains an entry without a name.' }
        if ($properties['children']) {
            if ($properties['url'] -or $node.children -isnot [array]) { throw 'The existing bookmark policy contains an invalid folder.' }
            Assert-JindaBookmarkNodes -Nodes $node.children -Depth ($Depth + 1)
        }
        elseif (-not $properties['url'] -or $node.url -isnot [string]) { throw 'The existing bookmark policy contains an entry without a URL.' }
    }
}

function Test-JindaBookmarkUrl {
    param([AllowEmptyCollection()][object[]]$Nodes)
    foreach ($node in $Nodes) {
        if ($node.PSObject.Properties['url'] -and $node.url.TrimEnd('/') -ceq 'https://acurvers.github.io/jinda-operations') { return $true }
        if ($node.PSObject.Properties['children'] -and (Test-JindaBookmarkUrl -Nodes $node.children)) { return $true }
    }
    return $false
}

function Add-JindaManagedBookmarkJson {
    param([AllowNull()][AllowEmptyString()][string]$Json)
    $entries = @()
    if (-not [string]::IsNullOrWhiteSpace($Json)) {
        if (-not $Json.TrimStart().StartsWith('[')) { throw 'The existing bookmark policy must be a JSON array; it has not been changed.' }
        # Windows PowerShell 5.1 emits the parsed array as one pipeline object.
        try { $parsed = ConvertFrom-Json -InputObject $Json -ErrorAction Stop }
        catch { throw "The existing bookmark policy is invalid JSON; it has not been changed. $($_.Exception.Message)" }
        $entries = @($parsed)
        Assert-JindaBookmarkNodes -Nodes $entries
        if (@($entries | Where-Object { $_.PSObject.Properties['toplevel_name'] }).Count -gt 1) {
            throw 'The existing bookmark policy has multiple top-level folder names; it has not been changed.'
        }
        # Preserve an existing link, including its name/location and original JSON.
        if (Test-JindaBookmarkUrl -Nodes $entries) { return $Json }
    }
    $bookmark = [pscustomobject]@{ name = 'Jinda Operations'; url = 'https://acurvers.github.io/jinda-operations/' }
    $topNames = @($entries | Where-Object { $_.PSObject.Properties['toplevel_name'] })
    if ($entries.Count -eq 0) {
        $entries = @([pscustomobject]@{ toplevel_name = 'Jinda' }, $bookmark)
    }
    elseif ($topNames.Count -eq 1 -and $topNames[0].toplevel_name -eq 'Jinda') {
        $entries += $bookmark
    }
    else {
        # Keep an existing managed folder name and put Jinda inside that folder.
        $folders = @($entries | Where-Object { $_.PSObject.Properties['children'] -and $_.name -eq 'Jinda' })
        if ($folders.Count -gt 0) { $folders[0].children = @($folders[0].children) + @($bookmark) }
        else { $entries += [pscustomobject]@{ name = 'Jinda'; children = @($bookmark) } }
    }
    return ConvertTo-Json -InputObject $entries -Depth 100 -Compress
}

function Get-JindaBookmarkPolicyJson {
    param([string]$Path, [string]$Name)
    if (-not (Test-Path -LiteralPath $Path -ErrorAction Stop)) { return $null }
    if (Test-Path -LiteralPath (Join-Path $Path $Name) -ErrorAction Stop) {
        throw "The existing $Name policy uses registry subkeys. Merge it in its management tool; this script will not replace it."
    }
    $key = Get-ItemProperty -LiteralPath $Path -ErrorAction Stop
    $property = $key.PSObject.Properties[$Name]
    if ($null -eq $property) { return $null }
    if ($property.Value -isnot [string]) { throw "The existing $Name policy is not a JSON string; it has not been changed." }
    return $property.Value
}

function Set-JindaBrowserBookmarks {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()
    if (-not $PSCmdlet.ShouldProcess('Chrome and Edge on this PC', 'Add the managed Jinda Operations bookmark for all Windows users')) { return }
    if (-not (Test-JindaAdministrator) -or -not [Environment]::Is64BitProcess) {
        throw 'Managed browser bookmarks require a 64-bit administrator PowerShell process.'
    }
    $policies = @(
        [pscustomobject]@{ Browser = 'Chrome'; Path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'; Name = 'ManagedBookmarks' },
        [pscustomobject]@{ Browser = 'Edge'; Path = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'; Name = 'ManagedFavorites' }
    )
    # Validate both existing policies before writing either one. Never reset a
    # malformed policy or touch profile Bookmarks files, user data or other policies.
    $plans = foreach ($policy in $policies) {
        $original = Get-JindaBookmarkPolicyJson -Path $policy.Path -Name $policy.Name
        [pscustomobject]@{ Policy = $policy; Original = $original; Json = (Add-JindaManagedBookmarkJson -Json $original) }
    }
    foreach ($plan in $plans) {
        $policy = $plan.Policy
        if ($plan.Json -ceq $plan.Original) {
            Write-Host "$($policy.Browser): the Jinda Operations bookmark is already configured."
            continue
        }
        $current = Get-JindaBookmarkPolicyJson -Path $policy.Path -Name $policy.Name
        if ($current -cne $plan.Original) { throw "$($policy.Browser): bookmark policy changed during setup. Run again to merge the current value." }
        if (-not (Test-Path -LiteralPath $policy.Path -ErrorAction Stop)) {
            $null = New-Item -Path $policy.Path -Force -ErrorAction Stop
        }
        $null = New-ItemProperty -LiteralPath $policy.Path -Name $policy.Name -PropertyType String -Value $plan.Json -Force -ErrorAction Stop
        if ((Get-JindaBookmarkPolicyJson -Path $policy.Path -Name $policy.Name) -cne $plan.Json) {
            throw "$($policy.Browser): could not verify the saved bookmark policy."
        }
        Write-Host "$($policy.Browser): the managed Jinda Operations bookmark policy is configured."
    }
    Write-Host 'Browsers apply the bookmark on policy refresh or next start; existing windows remain open.'
    Write-Host 'Edge does not apply this policy to profiles signed in with a personal Microsoft account.'
}
# END managed browser bookmarks.

function Set-JindaChromeDownloadDirectory {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()

    if (-not $PSCmdlet.ShouldProcess('Chrome on this PC', 'Require the Downloads folder for downloads')) { return }
    if (-not (Test-JindaAdministrator) -or -not [Environment]::Is64BitProcess) {
        throw 'The Chrome download policy requires a 64-bit administrator PowerShell process.'
    }
    $path = 'HKLM:\SOFTWARE\Policies\Google\Chrome'
    $directory = '${profile}\Downloads'
    if (-not (Test-Path -LiteralPath $path -ErrorAction Stop)) {
        $null = New-Item -Path $path -Force -ErrorAction Stop
    }
    $null = New-ItemProperty -LiteralPath $path -Name DownloadDirectory -PropertyType String -Value $directory -Force -ErrorAction Stop
    if ((Get-ItemProperty -LiteralPath $path -Name DownloadDirectory -ErrorAction Stop).DownloadDirectory -cne $directory) {
        throw 'Chrome: could not verify the saved DownloadDirectory policy.'
    }
    Write-Host 'Chrome: downloads are restricted to the Downloads folder for each Windows user. Check chrome://policy after reloading policies.'
}

function Set-JindaEventLogSizes {
    [CmdletBinding(SupportsShouldProcess)]
    param()

    $limits = [ordered]@{
        'Microsoft-Windows-TerminalServices-LocalSessionManager/Operational' = 116MB
        'Microsoft-Windows-TerminalServices-RemoteConnectionManager/Operational' = 116MB
        # At about 5 MiB/day this leaves headroom above the six-month target.
        'Security' = 1280MB
    }
    foreach ($name in $limits.Keys) {
        $target = $limits[$name]
        $current = (Get-WinEvent -ListLog $name -ErrorAction Stop).MaximumSizeInBytes
        if ($current -eq $target -or ($name -eq 'Security' -and $current -gt $target)) { continue }
        if ($PSCmdlet.ShouldProcess($name, "Set maximum event log size to $target bytes")) {
            & wevtutil.exe sl $name "/ms:$target"
            if ($LASTEXITCODE -ne 0) { throw "wevtutil failed for $name (exit $LASTEXITCODE)." }
            if ((Get-WinEvent -ListLog $name -ErrorAction Stop).MaximumSizeInBytes -ne $target) {
                throw "Event log size verification failed for $name."
            }
        }
    }
}

function Set-JindaLocalPasswordAgePolicy {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()

    if (-not $PSCmdlet.ShouldProcess('Local Windows account policy', 'Set maximum password age to unlimited')) { return }
    if (-not (Test-JindaAdministrator)) { throw 'Local password policy setup requires administrator privileges.' }
    $ErrorActionPreference = 'Stop'
    $PSNativeCommandUseErrorActionPreference = $false
    $net = Get-Command -Name 'net.exe' -CommandType Application -ErrorAction Stop
    # Change only maximum password age, for this PC (no /DOMAIN). This also
    # covers future local accounts without a recurring task or per-user flags.
    # https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/net-commands-on-operating-systems
    & $net.Source accounts /maxpwage:unlimited | Out-Host
    $policyExitCode = $LASTEXITCODE
    if ($policyExitCode -ne 0) { throw "Could not disable local password expiration (net.exe exit code $policyExitCode)." }
    Write-Host 'Local Windows passwords no longer expire because of their age.'
    Write-Host 'Current local account policy (centrally managed policies can override local settings):'
    & $net.Source accounts | Out-Host
    $queryExitCode = $LASTEXITCODE
    if ($queryExitCode -ne 0) { throw "Password policy was applied, but displaying the current policy failed (net.exe exit code $queryExitCode)." }
}

function Set-JindaBlankPasswordPolicy {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()

    if (-not $PSCmdlet.ShouldProcess('Local Windows account policy', 'Allow remote sign-in for local accounts with blank passwords')) { return }
    if (-not (Test-JindaAdministrator)) { throw 'Local password policy setup requires administrator privileges.' }
    $path = 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa'
    $null = New-ItemProperty -LiteralPath $path -Name LimitBlankPasswordUse -PropertyType DWord -Value 0 -Force -ErrorAction Stop
    if ((Get-ItemProperty -LiteralPath $path -Name LimitBlankPasswordUse -ErrorAction Stop).LimitBlankPasswordUse -ne 0) {
        throw 'Could not verify the local blank-password policy.'
    }
    Write-Host 'Windows allows remote sign-in for local accounts with blank passwords, subject to service-specific access rules.'
}

function Set-JindaStoreUpdates {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()

    if (-not $PSCmdlet.ShouldProcess('Microsoft Store on this PC', 'Enable automatic app updates and request a background scan')) { return }
    if (-not (Test-JindaAdministrator) -or -not [Environment]::Is64BitProcess) {
        throw 'Microsoft Store update policy requires a 64-bit administrator PowerShell process.'
    }

    # The Store policy uses 4 to allow automatic downloads and installation.
    # https://learn.microsoft.com/windows/msix/group-policy-msix
    $policyPath = 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore'
    if (-not (Test-Path -LiteralPath $policyPath)) {
        $null = New-Item -Path $policyPath -ErrorAction Stop
    }
    $null = New-ItemProperty -LiteralPath $policyPath -Name AutoDownload -PropertyType DWord -Value 4 -Force -ErrorAction Stop
    if ((Get-ItemProperty -LiteralPath $policyPath -Name AutoDownload -ErrorAction Stop).AutoDownload -ne 4) {
        throw 'Could not verify the automatic Microsoft Store update policy.'
    }
    Write-Host 'Microsoft Store automatic app updates are enabled for this PC.'

    try {
        # Windows runs this built-in InstallService task as SYSTEM in the background.
        Start-ScheduledTask -TaskPath '\Microsoft\Windows\InstallService\' -TaskName 'ScanForUpdates' -ErrorAction Stop
        Write-Host 'Microsoft Store background update scan requested.'
    }
    catch {
        Write-Warning "Could not start the Microsoft Store background update scan: $($_.Exception.Message)"
    }
}

function Uninstall-JindaBundledApps {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()

    if (-not $PSCmdlet.ShouldProcess('LinkedIn and Microsoft Solitaire Collection', 'Uninstall Appx packages for all users and remove provisioning')) { return $false }
    if (-not (Test-JindaAdministrator)) { throw 'Windows app removal requires administrator privileges.' }

    $identities = @('7EE7776C.LinkedInforWindows', 'Microsoft.MicrosoftSolitaireCollection')
    $restartNeeded = $false
    $provisioned = Get-AppxProvisionedPackage -Online -ErrorAction Stop |
        Where-Object { $_.DisplayName -in $identities }
    foreach ($package in $provisioned) {
        $result = Remove-AppxProvisionedPackage -Online -PackageName $package.PackageName -ErrorAction Stop
        $restartNeeded = $restartNeeded -or $result.RestartNeeded
        Write-Host "Removed provisioning for $($package.DisplayName)."
    }

    $packages = @(Get-AppxPackage -AllUsers -PackageTypeFilter Bundle,Main -ErrorAction Stop |
        Where-Object { $_.Name -in $identities })
    $bundles = @($packages | Where-Object IsBundle)
    $installed = @($packages | Where-Object { $_.PackageUserInformation.InstallState -contains 'Installed' })
    $parents = foreach ($package in $installed) {
        $bundle = $bundles | Where-Object { $_.Name -eq $package.Name -and $_.Version -eq $package.Version } | Select-Object -First 1
        if ($bundle) { $bundle } else { $package }
    }
    foreach ($package in $parents | Sort-Object PackageFullName -Unique) {
        Remove-AppxPackage -AllUsers -Package $package.PackageFullName -ErrorAction Stop | Out-Null
        Write-Host "Uninstalled $($package.Name) for all users."
    }
    if (-not $provisioned -and -not $installed) {
        Write-Host 'LinkedIn and Microsoft Solitaire Collection are already absent.'
    }
    return [bool]$restartNeeded
}

function Set-JindaKeepPcOnline {
    $powercfg = Get-Command powercfg.exe -CommandType Application -ErrorAction Stop
    $PSNativeCommandUseErrorActionPreference = $false

    foreach ($setting in @('STANDBYIDLE', 'UNATTENDSLEEP', 'HIBERNATEIDLE')) {
        Write-Host "[START] powercfg: Set AC power timeout $setting to 0"
        & $powercfg.Source /setacvalueindex SCHEME_CURRENT SUB_SLEEP $setting 0 | Out-Host
        if ($LASTEXITCODE -ne 0) { throw "powercfg failed for AC power setting $setting (exit code $LASTEXITCODE)." }
    }

    & $powercfg.Source /setactive SCHEME_CURRENT | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "powercfg could not apply the current power plan (exit code $LASTEXITCODE)." }
    Write-Host 'Idle sleep is disabled on AC power in the active power plan, including after Wake-on-LAN.'
}

function Invoke-JindaConfiguration {
    param(
        [string]$ScriptPath, [string]$Keyboard,
        [switch]$EnableRemoteDesktop, [switch]$EnableWinRM, [string]$LanIPAddress,
        [switch]$RemoveBundledApps, [switch]$LockChromeDownloads, [switch]$KeepPcOnline, [switch]$SelectedStepsOnly
    )
    if ($PSVersionTable.PSEdition -ne 'Desktop') {
        # Keep live WinUserLanguage objects in one native Windows PowerShell process.
        # This worker inherits administrator rights and is part of this same file.
        Write-Host 'Running Windows configuration in Windows PowerShell 5.1 (compatibility).'
        $workerArguments = @('-Keyboard', $Keyboard, '-WindowsLanguageWorker', '-RuntimeReady')
        if ($EnableRemoteDesktop) { $workerArguments += '-EnableRemoteDesktop' }
        if ($EnableWinRM) { $workerArguments += '-EnableWinRM' }
        if ($RemoveBundledApps) { $workerArguments += '-RemoveBundledApps' }
        if ($LockChromeDownloads) { $workerArguments += '-LockChromeDownloads' }
        if ($KeepPcOnline) { $workerArguments += '-KeepPcOnline' }
        if ($SelectedStepsOnly) { $workerArguments += '-SelectedStepsOnly' }
        if ($LanIPAddress) { $workerArguments += @('-LanIPAddress', $LanIPAddress) }
        return Invoke-JindaChildProcess -Executable (Get-JindaWindowsPowerShell) -ScriptPath $ScriptPath -ScriptArguments $workerArguments -NonInteractive
    }
    $remotePlan = $null
    if ($EnableRemoteDesktop -or $EnableWinRM) {
        if (-not $LanIPAddress) { throw 'LanIPAddress is required for remote access. Start with init.ps1 to select the LAN.' }
        $remotePlan = Invoke-JindaStep 'Prepare the selected RDP and WinRM configuration' {
            Get-LanRemoteAccessPlan -Address $LanIPAddress -EnableRemoteDesktop:$EnableRemoteDesktop -EnableWinRM:$EnableWinRM -SkipPing:$SelectedStepsOnly
        }
    }
    $steps = [ordered]@{}
    if (-not $SelectedStepsOnly) {
        $steps['Set the Windows display language and keyboard layout'] = { Set-JindaWindowsEnglish -Keyboard $Keyboard }
        $steps['Set the local password expiration policy'] = { Set-JindaLocalPasswordAgePolicy }
        $steps['Set Windows event log sizes'] = { Set-JindaEventLogSizes }
        $steps['Set the local blank-password policy'] = { Set-JindaBlankPasswordPolicy }
        $steps['Configure browser bookmarks'] = { Set-JindaBrowserBookmarks }
    }
    if ($LockChromeDownloads) { $steps['Restrict Chrome downloads to the Downloads folder'] = { Set-JindaChromeDownloadDirectory } }
    if ($KeepPcOnline) { $steps['Keep the PC awake on AC power'] = { Set-JindaKeepPcOnline } }
    if ($remotePlan) {
        $steps['Apply the selected LAN remote access configuration'] = {
            $remotePlan | Select-Object Address, RemoteAddresses, WinRMRemoteAddresses, PingRemoteAddresses, InterfaceAlias, EnableRemoteDesktop, EnableWinRM | Format-List | Out-Host
            Invoke-LanRemoteAccessSetup -Plan $remotePlan | Out-Host
        }
    }
    $removeAppsStep = 'Uninstall selected bundled Windows apps'
    if ($RemoveBundledApps) { $steps[$removeAppsStep] = { Uninstall-JindaBundledApps } }
    if (-not $SelectedStepsOnly) { $steps['Configure Microsoft Store updates'] = { Set-JindaStoreUpdates } }

    $restartNeeded = $false
    $configurationTimer = [Diagnostics.Stopwatch]::StartNew()
    $stepIndex = 0
    foreach ($step in $steps.GetEnumerator()) {
        $percent = [Math]::Floor(100.0 * $stepIndex / $steps.Count)
        $stepIndex++
        Write-JindaProgress "Windows configuration ($stepIndex/$($steps.Count)): $($step.Key)" $configurationTimer $percent
        if ($step.Key -eq $removeAppsStep) {
            $restartNeeded = Invoke-JindaStep $step.Key $step.Value
        } else {
            Invoke-JindaStep $step.Key $step.Value
        }
    }
    if ($steps.Count) { Write-JindaProgress 'Windows configuration steps processed' $configurationTimer 100 }
    if ($restartNeeded) { return 3010 }
    return 0
}

# Dot-sourcing defines functions only, for tests.
if ($MyInvocation.InvocationName -ne '.') {
    try {
        $forwardArguments = @('-Keyboard', $Keyboard)
        if ($WindowsLanguageWorker) { $forwardArguments += '-WindowsLanguageWorker' }
        if ($EnableRemoteDesktop) { $forwardArguments += '-EnableRemoteDesktop' }
        if ($EnableWinRM) { $forwardArguments += '-EnableWinRM' }
        if ($RemoveBundledApps) { $forwardArguments += '-RemoveBundledApps' }
        if ($LockChromeDownloads) { $forwardArguments += '-LockChromeDownloads' }
        if ($KeepPcOnline) { $forwardArguments += '-KeepPcOnline' }
        if ($SelectedStepsOnly) { $forwardArguments += '-SelectedStepsOnly' }
        if ($LanIPAddress) { $forwardArguments += @('-LanIPAddress', $LanIPAddress) }
        $exitCode = Invoke-JindaManagedScript -ScriptPath $PSCommandPath -ScriptArguments $forwardArguments -RuntimeReady:$RuntimeReady -WindowsPowerShell:$WindowsLanguageWorker -WhatIf:$WhatIfPreference -Work {
            Invoke-JindaConfiguration -ScriptPath $PSCommandPath -Keyboard $Keyboard -EnableRemoteDesktop:$EnableRemoteDesktop -EnableWinRM:$EnableWinRM -LanIPAddress $LanIPAddress -RemoveBundledApps:$RemoveBundledApps -LockChromeDownloads:$LockChromeDownloads -KeepPcOnline:$KeepPcOnline -SelectedStepsOnly:$SelectedStepsOnly
        }
        exit $exitCode
    }
    catch {
        Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}
