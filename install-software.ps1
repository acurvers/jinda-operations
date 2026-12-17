#Requires -Version 5.1
# Auteur oorspronkelijke versie: Onbekend
# Datum aanmaak: 2026-10-11
# Laatste wijziging: 2026-12-17
# Oorspronkelijke AI-chatnaam en chatlink: Onbekend
# Wijzigingshistorie:
# 2026-12-17 - Sta WireGuard-SSH toe op een tweede wifi-interface in Heesch - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Toon bij start de PowerShell-versie, het releasekanaal en het installatietype - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Toon live OpenSSH-servicingmeldingen en gebruik direct DISM vanuit Store-PowerShell - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Selecteer voor WinRM het geregistreerde MSI-pakket van PowerShell 7.6 LTS en deel de voortgangsweergave - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Toon live DISM-voortgang en verstreken tijd bij de installatie van OpenSSH - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Laat DISM.exe de OpenSSH-capabilities overnemen bij een PowerShell-registratiefout - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Benoem de scriptuitvoering en de actieve stap in console en log - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Beperk softwarewijzigingen tot de gekozen stap in init.ps1 - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-15 - Sta het WireGuard-subnet toe voor salon-SSH en maak PowerShell 7 optioneel - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-09 - Codex (AI): Installeer stabiele PowerShell via WinGet als MSIX - Controleer SSH- en WinRM-toegang - codex://threads/01a259e7-82e1-74e1-9e92-ee564da4390d
# 2026-11-26 - Codex (AI): PowerShell via OpenSSH - Onderzoek WiFi- en routerproblemen - codex://threads/01a1b634-cd12-7cb3-b767-b3fee1874916
# 2026-11-26 - Codex (AI): Startcontrole vanuit de volledige PowerShell-installatie - Onderzoek WiFi- en routerproblemen - codex://threads/01a1b634-cd12-7cb3-b767-b3fee1874916
# 2026-12-09 - Codex (AI): Sluit VS Code op verzoek voor een beschikbare update - Controleer SSH- en WinRM-toegang - codex://threads/01a259e7-82e1-74e1-9e92-ee564da4390d
# Doel: Installatie van geselecteerde Windows-software en OpenSSH.
<#
.SYNOPSIS
Install Jinda apps, Windows OpenSSH, selected projection players and on-demand ClamAV.
.DESCRIPTION
Refreshes the WinGet source and verifies its registered index before app installation.
Updates WinGet (Microsoft App Installer) before installing any selected WinGet apps.
Installs for all users where supported. Existing WinGet apps are updated when
a newer version is available from the selected source.
Requests administrator privileges and selects the latest installed stable PowerShell 7+.
Package and source agreements are accepted automatically.
A Chrome failure produces a warning and installation continues. A VS Code
update is deferred if the running editor cannot be closed normally.
Other installation failures stop installation.
.PARAMETER EnableOpenSSH
Opt in to installing OpenSSH client/server and enabling the SSH service and LAN firewall rule.
Without this switch, existing OpenSSH installation and settings are left unchanged.
.PARAMETER LanIPAddress
Select the active IPv4 address for the OpenSSH firewall rule. If omitted, exactly
one active IPv4 LAN address must be available.
.PARAMETER SshPublicKey
Optional Ed25519 public key for the enabled local Windows accounts when OpenSSH is selected.
.PARAMETER SkipApps
Skip the regular apps. Explicitly selected components are still installed.
.PARAMETER AppGroup
Select Essential, Optional or All (default) when running this script directly.
.PARAMETER CloseVSCodeForUpdate
Allow a normal close of VS Code in this desktop session when an update is available.
.PARAMETER InstallYodeck
Install Yodeck Player independently of the regular app group.
.PARAMETER InstallXibo
Install Xibo Player for manual launch independently of the regular app group.
.PARAMETER InstallPowerShell7
Installs or upgrades PowerShell 7 independently of the regular app groups.
.PARAMETER InstallClamAV
Install ClamAV for manual scans independently of the regular app group.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [switch]$EnableOpenSSH,
    [switch]$SkipApps,
    [string]$LanIPAddress,
    [string]$SshPublicKey,
    [ValidateSet('All', 'Essential', 'Optional')][string]$AppGroup = 'All',
    [switch]$CloseVSCodeForUpdate,
    [Parameter(DontShow = $true)][switch]$RuntimeReady,
    [switch]$InstallYodeck,
    [switch]$InstallXibo,
    [switch]$InstallClamAV,
    [switch]$InstallPowerShell7,
    [switch]$SelectedStepsOnly,
    [switch]$CloseVSCodeForUpdateOnly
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

function Get-JindaVSCodeCliPath {
    # A fresh machine installation may not yet be visible in this process's PATH.
    foreach ($root in (@($env:ProgramW6432, $env:ProgramFiles, ${env:ProgramFiles(x86)}) |
        Where-Object { $_ } | Select-Object -Unique)) {
        $candidate = Join-Path $root 'Microsoft VS Code\bin\code.cmd'
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
    }
    if ($env:LOCALAPPDATA) {
        $candidate = Join-Path $env:LOCALAPPDATA 'Programs\Microsoft VS Code\bin\code.cmd'
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
    }
    $command = Get-Command -Name 'code.cmd' -CommandType Application -ErrorAction SilentlyContinue
    if ($command) { return $command.Source }
    throw 'VS Code: code.cmd was not found after installation.'
}

function Install-JindaVSCodePowerShellExtension {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()

    $ErrorActionPreference = 'Stop'
    $PSNativeCommandUseErrorActionPreference = $false
    if (-not $PSCmdlet.ShouldProcess('VS Code: ms-vscode.PowerShell', 'Install or update the PowerShell extension')) { return }
    $cli = Get-JindaVSCodeCliPath
    $extensionId = 'ms-vscode.PowerShell'
    Write-Host 'Installing or updating the VS Code PowerShell extension for the current account...'
    & $cli --install-extension $extensionId --force | Out-Host
    $installExitCode = $LASTEXITCODE
    if ($installExitCode -ne 0) {
        Write-Warning "VS Code: the first PowerShell extension installation returned exit code $installExitCode. Retrying once with trace logging."
        Start-Sleep -Seconds 5
        & $cli --install-extension $extensionId --force --log trace | Out-Host
        $installExitCode = $LASTEXITCODE
        if ($installExitCode -ne 0) {
            throw "VS Code: PowerShell extension installation failed (exit code $installExitCode) after retry. See the VS Code trace output above."
        }
    }
    $installed = @(& $cli --list-extensions)
    $verifyExitCode = $LASTEXITCODE
    if ($verifyExitCode -ne 0) {
        throw "VS Code: extension verification failed (exit code $verifyExitCode)."
    }
    if (-not ($installed | Where-Object { ([string]$_).Trim() -ieq $extensionId })) {
        throw 'VS Code: the PowerShell extension was not found after installation.'
    }
    Write-Host 'The VS Code PowerShell extension is available.'
}

function Test-JindaYodeckInstalled {
    $uninstallPaths = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    foreach ($entry in (Get-ItemProperty -Path $uninstallPaths -ErrorAction SilentlyContinue)) {
        if ($entry.PSObject.Properties['DisplayName'] -and $entry.DisplayName -match '^Yodeck( Electron)? Player(?:\s|$)') {
            return $true
        }
    }
    return $false
}

function Install-JindaYodeck {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()

    $ErrorActionPreference = 'Stop'
    Write-Host ''
    if (-not $PSCmdlet.ShouldProcess('Yodeck Player', 'Download from Yodeck and install')) { return $false }
    if (Test-JindaYodeckInstalled) {
        Write-Host 'Yodeck Player is already installed; skipped.'
        return $false
    }
    $folder = Join-Path $env:TEMP ('jinda-yodeck-' + [guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $folder
    $installer = Join-Path $folder 'yodeck-player.exe'
    try {
        Write-Host 'Downloading Yodeck Player using the official Windows download...'
        # Published on https://www.yodeck.com/docs/user-manual/setting-up-the-windows-player-with-the-yodeck-software/
        Invoke-WebRequest -UseBasicParsing -Uri 'https://yodeck.link/windowsv2' -OutFile $installer -ErrorAction Stop
        $signature = Get-AuthenticodeSignature -FilePath $installer
        if ($signature.Status -ne 'Valid' -or -not $signature.SignerCertificate -or
            $signature.SignerCertificate.Subject -notmatch '(?:^|,\s*)CN=Flipnode LLC(?:,|$)') {
            throw 'Yodeck: the installer has no valid signature from Flipnode LLC; installation stopped.'
        }
        # The official Electron installer is NSIS; /allusers selects machine installation.
        $process = Start-Process -FilePath $installer -ArgumentList @('/S', '/allusers') -WindowStyle Hidden -Wait -PassThru -ErrorAction Stop
        if ($process.ExitCode -notin @(0, 3010)) {
            throw "Yodeck: installation failed (exit code $($process.ExitCode))."
        }
        if (-not (Test-JindaYodeckInstalled)) {
            throw 'Yodeck: the installer finished, but the installation was not found in Windows.'
        }
        Write-Host 'Yodeck Player is installed. Open the app and use its registration code to link it to your Yodeck account.'
        return ($process.ExitCode -eq 3010)
    }
    finally {
        # Remove only our downloaded executable; never recurse through a temp directory.
        if (Test-Path -LiteralPath $installer) { Remove-Item -LiteralPath $installer -Force -ErrorAction SilentlyContinue }
    }
}

function Test-JindaXiboInstalled {
    $uninstallPaths = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    foreach ($entry in (Get-ItemProperty -Path $uninstallPaths -ErrorAction SilentlyContinue)) {
        if ($entry.PSObject.Properties['DisplayName'] -and $entry.DisplayName -eq 'Xibo Player') {
            return $true
        }
    }
    return $false
}

function Remove-JindaXiboStartupShortcut {
    $startupFolders = @([Environment]::GetFolderPath('CommonStartup'), [Environment]::GetFolderPath('Startup'))
    foreach ($folder in ($startupFolders | Where-Object { $_ } | Select-Object -Unique)) {
        $shortcut = Join-Path $folder 'Xibo Player.lnk'
        if (Test-Path -LiteralPath $shortcut -PathType Leaf) {
            $shell = New-Object -ComObject WScript.Shell
            $target = $shell.CreateShortcut($shortcut).TargetPath
            if ([IO.Path]::GetFileName($target) -eq 'XiboClient.exe') {
                Remove-Item -LiteralPath $shortcut -ErrorAction Stop
            }
        }
    }
}

function Install-JindaXibo {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()

    $ErrorActionPreference = 'Stop'
    Write-Host ''
    if (-not $PSCmdlet.ShouldProcess('Xibo Player', 'Install for manual launch')) { return $false }
    if (Test-JindaXiboInstalled) {
        Remove-JindaXiboStartupShortcut
        Write-Host 'Xibo Player is already installed. Open Xibo Player Options from Start.'
        return $false
    }

    # This release's MSI includes a Startup shortcut. Review that behavior when updating the pin.
    $uri = 'https://github.com/xibosignage/xibo-dotnetclient/releases/download/4R407/xibo-client-v4-R407.2-win32-x86.msi'
    $hash = '7FC25C91572037E4AF51DDA8F0AD6D545CE2CB6CD38DF2923657FD8DD5DA7A9B'
    $installer = Join-Path $env:TEMP ('jinda-xibo-' + [guid]::NewGuid().ToString('N') + '.msi')
    $log = [IO.Path]::ChangeExtension($installer, '.log')
    try {
        Write-Host 'Downloading the official Xibo for Windows installer...'
        Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $installer -TimeoutSec 180 -ErrorAction Stop
        if ((Get-FileHash -LiteralPath $installer -Algorithm SHA256).Hash -ne $hash) {
            throw 'Xibo: installer SHA-256 does not match the selected release.'
        }
        $signature = Get-AuthenticodeSignature -FilePath $installer
        if ($signature.Status -ne 'Valid' -or -not $signature.SignerCertificate -or
            $signature.SignerCertificate.Subject -notmatch '(?:^|,\s*)CN=Xibo Signage Ltd(?:,|$)') {
            throw 'Xibo: the installer has no valid signature from Xibo Signage Ltd.'
        }
        $msiArguments = @('/i', ('"{0}"' -f $installer), '/qn', '/norestart', 'ALLUSERS=1', 'RUNAPPLICATION=0', '/L*v', ('"{0}"' -f $log))
        $process = Start-Process -FilePath (Join-Path $env:WINDIR 'System32\msiexec.exe') -ArgumentList $msiArguments -WindowStyle Hidden -Wait -PassThru
        if ($process.ExitCode -notin @(0, 3010)) {
            throw "Xibo: installation failed (exit code $($process.ExitCode)). MSI log: $log"
        }
        if (-not (Test-JindaXiboInstalled)) {
            throw "Xibo: Windows did not register the installation. MSI log: $log"
        }
        Remove-JindaXiboStartupShortcut
        Write-Host 'Xibo Player is installed. Open Xibo Player Options from Start to connect it to your CMS.'
        return ($process.ExitCode -eq 3010)
    }
    finally {
        if (Test-Path -LiteralPath $installer) { Remove-Item -LiteralPath $installer -Force -ErrorAction SilentlyContinue }
    }
}

function Get-JindaOpenSSHLan {
    param([string]$Address)

    $addresses = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction Stop | Where-Object {
        $_.AddressState -eq 'Preferred' -and $_.PrefixLength -ge 1 -and $_.PrefixLength -le 30 -and
        $_.IPAddress -notmatch '^(127\.|169\.254\.|0\.)' -and
        (-not $Address -or $_.IPAddress -eq $Address)
    })
    if ($addresses.Count -ne 1) {
        throw 'OpenSSH requires one active IPv4 LAN address. Select the LAN in init.ps1 or pass -LanIPAddress.'
    }
    $lan = $addresses[0]
    $network = ([Net.IPAddress]$lan.IPAddress).GetAddressBytes()
    $mask = New-Object byte[] 4
    for ($index = 0; $index -lt 4; $index++) {
        $bits = [Math]::Min(8, [Math]::Max(0, $lan.PrefixLength - 8 * $index))
        $mask[$index] = (255 -shl (8 - $bits)) -band 255
        $network[$index] = $network[$index] -band $mask[$index]
    }
    $networkAddress = $network -join '.'
    $subnet = "$networkAddress/$($lan.PrefixLength)"
    $remoteAddresses = @($subnet)
    if ($lan.IPAddress -like '192.168.52.*' -or $lan.IPAddress -like '192.168.50.*' -or
        $lan.IPAddress -eq '192.168.0.81') {
        $remoteAddresses += '10.6.0.0/24'
    }
    [pscustomobject]@{
        Address = $lan.IPAddress
        InterfaceAlias = $lan.InterfaceAlias
        InterfacePattern = [System.Management.Automation.WildcardPattern]::Escape($lan.InterfaceAlias)
        Subnet = $subnet
        SubnetWithMask = "$networkAddress/$($mask -join '.')"
        RemoteAddresses = $remoteAddresses
    }
}

function Set-JindaHeeschWifiOpenSSHRule {
    param([string]$PrimaryAddress)

    if ($PrimaryAddress -notlike '192.168.52.*') { return }
    $wifiIndexes = @(Get-NetAdapter -Physical -ErrorAction Stop | Where-Object {
        $_.Status -eq 'Up' -and $_.NdisPhysicalMedium -in @(1, 9)
    } | Select-Object -ExpandProperty ifIndex)
    if (-not $wifiIndexes.Count) { return }
    $wifi = @(Get-NetIPAddress -AddressFamily IPv4 -InterfaceIndex $wifiIndexes -ErrorAction SilentlyContinue | Where-Object {
        $_.IPAddress -like '192.168.52.*' -and $_.AddressState -eq 'Preferred' -and $_.IPAddress -ne $PrimaryAddress
    })
    if ($wifi.Count -ne 1) {
        if ($wifi.Count -gt 1) { Write-Warning 'Multiple Heesch Wi-Fi addresses found. The additional SSH rule was skipped.' }
        return
    }

    $name = 'Jinda-Heesch-WiFi-SSH'
    $scope = @{
        PolicyStore = 'PersistentStore'; Enabled = 'True'; Direction = 'Inbound'; Action = 'Allow'
        Protocol = 'TCP'; LocalPort = 22; Profile = 'Any'; EdgeTraversalPolicy = 'Block'
        LocalAddress = $wifi[0].IPAddress; RemoteAddress = @('192.168.52.40', '10.6.0.0/24')
        InterfaceAlias = [Management.Automation.WildcardPattern]::Escape($wifi[0].InterfaceAlias)
    }
    Invoke-JindaStep "OpenSSH: configure the $name rule in Windows Defender Firewall with Advanced Security on $env:COMPUTERNAME" {
        if (Get-NetFirewallRule -Name $name -PolicyStore PersistentStore -ErrorAction SilentlyContinue) {
            Set-NetFirewallRule -Name $name @scope -ErrorAction Stop | Out-Null
        } else {
            New-NetFirewallRule -Name $name -DisplayName 'Jinda Heesch Wi-Fi OpenSSH' @scope -ErrorAction Stop | Out-Null
        }
    }
}

function Test-JindaOpenSSHSetup {
    param([string]$RuleName, $Lan)

    $service = Get-CimInstance -ClassName Win32_Service -Filter "Name = 'sshd'" -ErrorAction Stop
    $sshListeners = @()
    for ($attempt = 1; $attempt -le 3; $attempt++) {
        try {
            $listeners = @(Get-NetTCPConnection -State Listen -LocalPort 22 -ErrorAction Stop)
        } catch {
            if ($_.CategoryInfo.Category -ne 'ObjectNotFound') { throw }
            $listeners = @()
        }
        $sshListeners = @($listeners | Where-Object {
            $service.ProcessId -gt 0 -and $_.OwningProcess -eq $service.ProcessId -and
            $_.LocalAddress -in @('0.0.0.0', $Lan.Address)
        })
        if ($sshListeners.Count -gt 0) { break }
        if ($attempt -lt 3) { Start-Sleep -Seconds 1 }
    }
    if ($listeners.Count -gt 0) {
        $listeners | Select-Object LocalAddress, LocalPort, State, OwningProcess | Format-Table -AutoSize | Out-Host
    }
    if ($sshListeners.Count -gt 0) {
        Write-Host "SUCCESS: sshd is listening on IPv4 TCP port 22 for $($Lan.Address)."
    } else {
        Write-Warning "sshd is running, but no IPv4 listener owned by sshd was found on TCP 22 for $($Lan.Address). Check Port and ListenAddress in sshd_config."
    }

    $rule = Get-NetFirewallRule -PolicyStore ActiveStore -Name $RuleName -ErrorAction Stop
    $rule | Select-Object Enabled, Profile, Direction, Action, EnforcementStatus | Format-Table -AutoSize | Out-Host
    $addressFilter = Get-NetFirewallAddressFilter -AssociatedNetFirewallRule $rule -ErrorAction Stop
    $portFilter = Get-NetFirewallPortFilter -AssociatedNetFirewallRule $rule -ErrorAction Stop
    $interfaceFilter = Get-NetFirewallInterfaceFilter -AssociatedNetFirewallRule $rule -ErrorAction Stop
    $remoteAddresses = @($addressFilter.RemoteAddress | ForEach-Object {
        if ($_ -eq $Lan.SubnetWithMask) { $Lan.Subnet }
        elseif ($_ -eq '10.6.0.0/255.255.255.0') { '10.6.0.0/24' }
        else { $_ }
    })
    if ([string]$rule.Enabled -ne 'True' -or [string]$rule.Profile -ne 'Any' -or
        $rule.Direction -ne 'Inbound' -or $rule.Action -ne 'Allow' -or $rule.EdgeTraversalPolicy -ne 'Block' -or
        [string]$portFilter.Protocol -notin @('TCP', '6') -or [string]$portFilter.LocalPort -ne '22' -or
        [string]$addressFilter.LocalAddress -notin @($Lan.Address, "$($Lan.Address)/32", "$($Lan.Address)/255.255.255.255") -or
        $remoteAddresses.Count -ne $Lan.RemoteAddresses.Count -or
        (Compare-Object -ReferenceObject $Lan.RemoteAddresses -DifferenceObject $remoteAddresses) -or
        [string]$interfaceFilter.InterfaceAlias -notin @($Lan.InterfaceAlias, $Lan.InterfacePattern)) {
        throw "Active OpenSSH firewall rule $RuleName does not match the selected LAN and TCP port 22."
    }
    if ($rule.PrimaryStatus -ne 'OK' -or @($rule.EnforcementStatus) -notcontains 'Enforced') {
        throw "OpenSSH firewall rule $RuleName is configured but not enforced: $($rule.EnforcementStatus -join ', ')."
    }
    Write-Host "SUCCESS: the SSH firewall rule is enforced on $($Lan.InterfaceAlias) for $($Lan.Address) from $($Lan.RemoteAddresses -join ', ')."
}

function ConvertTo-JindaEd25519PublicKey {
    param([string]$PublicKey)

    if ($PublicKey.Trim() -cnotmatch '\Assh-ed25519[ \t]+([A-Za-z0-9+/]{68})(?:[ \t]+[^\r\n]*)?\z') {
        throw 'Provide one OpenSSH Ed25519 public key, beginning with ssh-ed25519.'
    }
    $blob = $Matches[1]
    $bytes = [Convert]::FromBase64String($blob)
    # The wire format is the ssh-ed25519 algorithm name followed by a 32-byte key.
    if ([BitConverter]::ToString($bytes, 0, 19) -ne '00-00-00-0B-73-73-68-2D-65-64-32-35-35-31-39-00-00-00-20') {
        throw 'The supplied Ed25519 public key has an invalid OpenSSH key blob.'
    }
    return "ssh-ed25519 $blob"
}

function Get-JindaSshProfilePath {
    param($User)

    $sid = $User.SID.Value
    $filter = "SID = '$sid' AND Special = FALSE"
    $profile = Get-CimInstance -ClassName Win32_UserProfile -Filter $filter -ErrorAction Stop
    if ($profile) { return $profile.LocalPath }

    # Create a Windows profile so a local account can use its key on first sign-in.
    if (-not ('JindaOperations.UserProfiles' -as [type])) {
        Add-Type -Namespace JindaOperations -Name UserProfiles -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("userenv.dll", CharSet = System.Runtime.InteropServices.CharSet.Unicode, ExactSpelling = true)]
public static extern int CreateProfile(string sid, string name, System.Text.StringBuilder path, uint pathCapacity);
'@ -ErrorAction Stop
    }
    $path = [System.Text.StringBuilder]::new(32768)
    $result = [JindaOperations.UserProfiles]::CreateProfile($sid, $User.Name, $path, $path.Capacity)
    if ($result -eq 0) { return $path.ToString() }
    if ($result -eq -2147024713) {
        $profile = Get-CimInstance -ClassName Win32_UserProfile -Filter $filter -ErrorAction Stop
        if ($profile) { return $profile.LocalPath }
    }
    throw ('Could not initialize the Windows profile for {0} (HRESULT 0x{1:X8}).' -f $User.Name, $result)
}

function Set-JindaSshAuthorizedKey {
    param([string]$Path, [string]$PublicKey, [System.Security.Principal.SecurityIdentifier]$UserSid)

    $directory = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $directory -PathType Container)) {
        $null = New-Item -Path $directory -ItemType Directory -ErrorAction Stop
    }
    $folder = Get-Item -LiteralPath $directory -Force -ErrorAction Stop
    if ($folder.Attributes -band [IO.FileAttributes]::ReparsePoint) {
        throw "OpenSSH key directory must not be a link: $directory"
    }

    if (-not (Test-Path -LiteralPath $Path)) {
        $null = New-Item -Path $Path -ItemType File -ErrorAction Stop
    }
    $file = Get-Item -LiteralPath $Path -Force -ErrorAction Stop
    if ($file.PSIsContainer -or $file.LinkType -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "OpenSSH key file must be a regular file: $Path"
    }

    $adminSid = [System.Security.Principal.SecurityIdentifier]::new('S-1-5-32-544')
    $systemSid = [System.Security.Principal.SecurityIdentifier]::new('S-1-5-18')
    $security = [System.Security.AccessControl.FileSecurity]::new()
    $security.SetOwner($adminSid)
    $security.SetAccessRuleProtection($true, $false)
    foreach ($sid in @($adminSid, $systemSid, $UserSid) | Where-Object { $_ }) {
        $rule = [System.Security.AccessControl.FileSystemAccessRule]::new($sid, 'FullControl', 'Allow')
        $security.AddAccessRule($rule)
    }
    Set-Acl -LiteralPath $Path -AclObject $security -ErrorAction Stop

    # Keep existing lines and key options. Lock out concurrent writes during the read and append.
    $utf8 = [Text.UTF8Encoding]::new($false)
    $stream = [IO.File]::Open($Path, 'Open', 'ReadWrite', 'Read')
    try {
        $reader = [IO.StreamReader]::new($stream, $utf8, $true, 1024, $true)
        try {
            $existing = $reader.ReadToEnd()
            if ($reader.CurrentEncoding.CodePage -ne $utf8.CodePage) {
                throw "OpenSSH key file must be UTF-8 or ASCII: $Path"
            }
        } finally { $reader.Dispose() }
        $blob = [regex]::Escape($PublicKey.Split(' ')[1])
        $pattern = '^[ \t]*(?:(?:[^ \t"\\]|\\.|"(?:[^"\\]|\\.)*")+[ \t]+)?ssh-ed25519[ \t]+{0}(?:[ \t]|$)' -f $blob
        foreach ($line in $existing -split '\r?\n') {
            if ($line -notmatch '^\s*#' -and $line -cmatch $pattern) { return }
        }
        $separator = if ($existing -and -not $existing.EndsWith([string][char]10)) { [Environment]::NewLine } else { '' }
        $append = $utf8.GetBytes($separator + $PublicKey + [Environment]::NewLine)
        $null = $stream.Seek(0, 'End')
        $stream.Write($append, 0, $append.Length)
    } finally { $stream.Dispose() }
}

function Add-JindaOpenSSHManagementKey {
    param([string]$PublicKey)

    $users = @(Get-LocalUser -ErrorAction Stop | Where-Object Enabled)
    $adminSids = @(Get-LocalGroupMember -SID 'S-1-5-32-544' -ErrorAction Stop |
        ForEach-Object { $_.SID.Value })
    $adminUsers = @($users | Where-Object { $_.SID.Value -in $adminSids })
    if ($adminUsers.Count -gt 0) {
        $path = Join-Path $env:ProgramData 'ssh\administrators_authorized_keys'
        Set-JindaSshAuthorizedKey -Path $path -PublicKey $PublicKey
        Write-Host 'SSH public key configured for local administrators.'
    }
    foreach ($user in $users | Where-Object { $_.SID.Value -notin $adminSids }) {
        $profile = Get-JindaSshProfilePath -User $user
        $profileDirectory = Get-Item -LiteralPath $profile -Force -ErrorAction Stop
        if (-not $profileDirectory.PSIsContainer -or ($profileDirectory.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Expected a regular Windows profile directory for $($user.Name)."
        }
        $path = Join-Path $profile '.ssh\authorized_keys'
        Set-JindaSshAuthorizedKey -Path $path -PublicKey $PublicKey -UserSid $user.SID
        Write-Host "SSH public key configured for $($user.Name)."
    }
}

function Get-JindaSshSubsystemConfig {
    param([string]$Config, [string]$Executable)
    $newline = if ($Config.Contains("`r`n")) { "`r`n" } else { "`n" }
    $line = "Subsystem powershell $Executable -sshs"
    $other = [regex]::Replace($Config, '(?im)^[ \t]*Subsystem[ \t]+powershell(?:[ \t]+[^\r\n]*)?\r?(?:\n|$)', '')
    return $line + $newline + $other
}

function Enable-JindaSshPowerShell {
    $root = if ($env:ProgramW6432) { $env:ProgramW6432 } else { $env:ProgramFiles }
    $pwsh = Join-Path $root 'PowerShell\7\pwsh.exe'
    if (-not (Test-Path -LiteralPath $pwsh -PathType Leaf)) {
        Write-Warning 'The system-wide PowerShell 7 installation required for the SSH subsystem is missing. Install it and repeat OpenSSH setup for PowerShell remoting.'
        return
    }
    $dir = Join-Path $env:ProgramData 'ssh'
    $config = Join-Path $dir 'sshd_config'
    $sshd = Join-Path $env:WINDIR 'System32\OpenSSH\sshd.exe'
    $executable = (New-Object -ComObject Scripting.FileSystemObject).GetFile($pwsh).ShortPath
    if ($executable -match '\s') {
        $folder = Split-Path -Parent $pwsh
        $aliasPath = Join-Path $dir 'jinda-powershell7'
        if ($aliasPath -match '\s') { throw "OpenSSH subsystem path contains whitespace: $aliasPath" }
        $item = Get-Item -LiteralPath $aliasPath -Force -ErrorAction SilentlyContinue
        if (-not $item) {
            New-Item -ItemType Junction -Path $aliasPath -Target $folder -ErrorAction Stop | Out-Null
        } elseif ($item.LinkType -ne 'Junction' -or [string]$item.Target -ne $folder) {
            throw "Unexpected existing OpenSSH subsystem directory: $aliasPath"
        }
        $executable = Join-Path $aliasPath 'pwsh.exe'
    }
    & $executable -NoProfile -NonInteractive -Command 'exit 0'
    if ($LASTEXITCODE -ne 0) { throw 'The PowerShell SSH subsystem executable could not start.' }
    $original = [IO.File]::ReadAllText($config)
    $updated = Get-JindaSshSubsystemConfig -Config $original -Executable ($executable.Replace('\','/'))
    if ($original -ceq $updated) { return }
    $temporary = Join-Path $dir ([guid]::NewGuid().ToString() + '.tmp')
    $backup = "$temporary.bak"
    try {
        [IO.File]::WriteAllText($temporary, $updated, [Text.UTF8Encoding]::new($false))
        & $sshd -t -f $temporary
        if ($LASTEXITCODE -ne 0) { throw 'OpenSSH rejected the proposed subsystem configuration.' }
        [IO.File]::Replace($temporary, $config, $backup)
        try {
            Restart-Service sshd -ErrorAction Stop
            (Get-Service sshd).WaitForStatus('Running', [TimeSpan]::FromSeconds(15))
        } catch {
            [IO.File]::Replace($backup, $config, $temporary)
            Start-Service sshd -ErrorAction Stop
            throw
        }
        [IO.File]::Delete($backup)
        Write-Host 'PowerShell remoting over SSH is configured.'
    } finally {
        [IO.File]::Delete($temporary)
    }
}

function Write-JindaDismLogUpdates {
    param([string]$LogPath, [Collections.Generic.HashSet[string]]$Seen)

    if (-not $LogPath) { return }
    Get-Content -LiteralPath $LogPath -Tail 150 -ErrorAction SilentlyContinue |
        Where-Object { $_ -match '\b(error|warning|download\w*|Windows Update|WSUS|staging|staged|InstallCapability|ResolveSource)\b' -and $Seen.Add($_) } |
        Select-Object -Last 5 |
        ForEach-Object { Write-Host "[DISM log] $_" }
}

function Invoke-JindaDismInstallWithProgress {
    param([string]$Executable, [string[]]$Arguments, [string]$Activity, [string]$LogPath)

    $startInfo = [Diagnostics.ProcessStartInfo]::new()
    $startInfo.FileName = $Executable
    $startInfo.Arguments = ($Arguments | ForEach-Object { '"' + $_ + '"' }) -join ' '
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    $process = [Diagnostics.Process]::new()
    $process.StartInfo = $startInfo
    try {
        if (-not $process.Start()) { throw "Could not start $Executable." }
        $timer = [Diagnostics.Stopwatch]::StartNew()
        $output = [Collections.Generic.List[string]]::new()
        $seen = [Collections.Generic.HashSet[string]]::new()
        $readers = @($process.StandardOutput, $process.StandardError)
        $pending = @($readers[0].ReadLineAsync(), $readers[1].ReadLineAsync())
        $percent = $null
        $lastPercent = $null
        $lastReported = -5
        $nextLogRead = 0

        while ($pending[0] -or $pending[1] -or -not $process.HasExited) {
            if (-not ($pending[0] -or $pending[1])) {
                $null = $process.WaitForExit(250)
            }
            for ($stream = 0; $stream -lt $readers.Count; $stream++) {
                if (-not $pending[$stream] -or -not $pending[$stream].Wait(125)) { continue }
                $line = $pending[$stream].Result
                $pending[$stream] = $null
                if ($null -eq $line) { continue }

                if ($stream -eq 0 -and $line -match '\[[= \t]*(\d{1,3})(?:[.,]\d+)?%[= \t]*\]' -and [int]$Matches[1] -le 100) {
                    $percent = [int]$Matches[1]
                } elseif ($line.Trim()) {
                    $output.Add($line)
                    Write-Host "[DISM] $line"
                }
                $pending[$stream] = $readers[$stream].ReadLineAsync()
            }

            $seconds = [int][Math]::Floor($timer.Elapsed.TotalSeconds)
            if ($seconds -ge ($lastReported + 5) -or ($percent -ne $lastPercent -and $seconds -gt $lastReported)) {
                $currentPercent = if ($null -eq $percent) { -1 } else { $percent }
                Write-JindaProgress $Activity $timer $currentPercent
                $lastReported = $seconds
                $lastPercent = $percent
            }
            if ($seconds -ge $nextLogRead) {
                Write-JindaDismLogUpdates -LogPath $LogPath -Seen $seen
                $nextLogRead = $seconds + 5
            }
        }

        Write-JindaDismLogUpdates -LogPath $LogPath -Seen $seen
        return [pscustomobject]@{
            ExitCode = $process.ExitCode
            Output = $output.ToArray()
            Elapsed = $timer.Elapsed.ToString('hh\:mm\:ss')
        }
    } finally { $process.Dispose() }
}

function Invoke-JindaDismOpenSSHCapability {
    param([string]$Name, [switch]$Add)

    $systemDirectory = if ([Environment]::Is64BitProcess) { 'System32' } else { 'Sysnative' }
    $dism = Join-Path $env:WINDIR "$systemDirectory\dism.exe"
    if (-not (Test-Path -LiteralPath $dism -PathType Leaf)) { throw "Windows DISM executable is missing: $dism" }
    $operation = if ($Add) { '/Add-Capability' } else { '/Get-CapabilityInfo' }
    $component = if ($Name -like 'OpenSSH.Server*') { 'OpenSSH Server' } else { 'OpenSSH Client' }
    $activity = if ($Add) { "Install $component" } else { "Check $component capability" }
    $logFolder = Join-Path $env:LOCALAPPDATA 'JindaOperations\Logs'
    $logPath = Join-Path $logFolder "openssh-dism-$([guid]::NewGuid().ToString('N')).log"
    $arguments = @('/Online', '/English', '/NoRestart', $operation, "/CapabilityName:$Name", '/LogLevel:4', "/LogPath:$logPath")
    Write-Host "[START] OpenSSH: dism.exe $($arguments -join ' ')"

    $run = Invoke-JindaDismInstallWithProgress -Executable $dism -Arguments $arguments -Activity $activity -LogPath $logPath
    $code = $run.ExitCode
    if ($code -ne 0 -and -not ($Add -and $code -eq 3010)) {
        throw "OpenSSH: dism.exe $operation failed for $Name (exit code $code after $($run.Elapsed)). Log: $logPath"
    }
    if ($Add) {
        Write-Host "[DONE] DISM finished installing $component in $($run.Elapsed) (exit code $code)."
        return [pscustomobject]@{ RestartNeeded = $code -eq 3010 }
    }
    if (($run.Output -join "`n") -notmatch '(?im)^[ \t]*State[ \t]*:[ \t]*(\S[^\r\n]*)') {
        throw "OpenSSH: dism.exe did not report the state of $Name. Log: $logPath"
    }
    $state = $Matches[1] -replace '\s', ''
    Write-Host "[DONE] $activity finished in $($run.Elapsed) (state: $state)."
    return [pscustomobject]@{ State = $state }
}

function Invoke-JindaOpenSSHCapability {
    param([string]$Name, [ref]$UseDism, [switch]$Add)

    if (-not $UseDism.Value) {
        $command = if ($Add) { 'Add-WindowsCapability' } else { 'Get-WindowsCapability' }
        Write-Host "[START] OpenSSH: $command -Online -Name $Name"
        $timer = [Diagnostics.Stopwatch]::StartNew()
        try {
            $result = & $command -Online -Name $Name -Verbose -ErrorAction Stop
            $status = if ($Add) { "restart required: $($result.RestartNeeded)" } else { "state: $($result.State)" }
            Write-Host "[DONE] OpenSSH: $command for $Name ($status) in $($timer.Elapsed.ToString('hh\:mm\:ss'))."
            return $result
        }
        catch {
            $exception = $_.Exception
            while ($exception -and $exception.HResult -ne 0x80040154) { $exception = $exception.InnerException }
            if (-not $exception -and $_.Exception.Message -notmatch '80040154|REGDB_E_CLASSNOTREG|class not registered|klasse is niet geregistreerd') {
                Write-Host "[FAILED] OpenSSH: $command -Online -Name ${Name}: $($_.Exception.Message)" -ForegroundColor Red
                throw
            }
            Write-Warning "OpenSSH: $command failed for $Name ($($_.Exception.Message)). Retrying with Windows dism.exe."
            $UseDism.Value = $true
        }

        if ($Add) {
            # Check for a partial install before retrying a failed write.
            $state = (Invoke-JindaDismOpenSSHCapability -Name $Name).State
            if ($state -eq 'Installed') { return [pscustomobject]@{ RestartNeeded = $false } }
            if ($state -eq 'InstallPending') { return [pscustomobject]@{ RestartNeeded = $true } }
            if ($state -ne 'NotPresent') { throw "OpenSSH: $Name cannot be retried in state $state." }
        }
    }

    Invoke-JindaDismOpenSSHCapability -Name $Name -Add:$Add
}

function Install-JindaOpenSSH {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param([string]$LanIPAddress, [string]$SshPublicKey)

    # Use Microsoft's in-box features, serviced by Windows Update, not a preview MSI.
    # https://learn.microsoft.com/en-us/windows-server/administration/openssh/openssh_install_firstuse
    if (-not $PSCmdlet.ShouldProcess('Windows OpenSSH client and server', 'Install and enable SSH for the selected LAN and the salon WireGuard subnet (TCP 22)')) { return $false }
    $ErrorActionPreference = 'Stop'
    $lan = Invoke-JindaStep 'OpenSSH: resolve the LAN interface and allowed source addresses' {
        Get-JindaOpenSSHLan -Address $LanIPAddress
    }
    $restartNeeded = $false
    $useDism = (Get-JindaCurrentPowerShell) -match '[\\/]WindowsApps[\\/]'
    if ($useDism) {
        Write-Host '[INFO] OpenSSH: using Windows dism.exe directly from Store PowerShell to avoid capability cmdlet registration errors.'
    }
    foreach ($name in @('OpenSSH.Client~~~~0.0.1.0', 'OpenSSH.Server~~~~0.0.1.0')) {
        $capability = Invoke-JindaOpenSSHCapability -Name $name -UseDism ([ref]$useDism)
        if (-not $capability) { throw "Windows does not offer the required capability: $name" }
        if ($capability.State -eq 'Installed') {
            Write-Host "$name is already installed."
            continue
        }
        if ($capability.State -ne 'NotPresent') {
            throw "$name has state $($capability.State). Complete any pending Windows servicing or restart, then run setup again."
        }
        # Add-WindowsCapability reports RestartNeeded; it has no -NoRestart switch.
        $result = Invoke-JindaOpenSSHCapability -Name $name -UseDism ([ref]$useDism) -Add
        if ($result.RestartNeeded) { $restartNeeded = $true }
        $installed = Invoke-JindaOpenSSHCapability -Name $name -UseDism ([ref]$useDism)
        if (-not $result.RestartNeeded -and $installed.State -ne 'Installed') {
            throw "$name was not installed successfully (state: $($installed.State))."
        }
    }

    # The Windows feature normally creates a broad rule. Restrict that same rule
    # before starting sshd; do not create a second rule alongside an unrestricted one.
    $ruleName = 'OpenSSH-Server-In-TCP'
    $rule = Get-NetFirewallRule -PolicyStore PersistentStore -Name $ruleName -ErrorAction SilentlyContinue
    $ruleSettings = @{
        PolicyStore = 'PersistentStore'
        Enabled = 'True'; Direction = 'Inbound'; Action = 'Allow'
        Protocol = 'TCP'; LocalPort = 22
        Profile = 'Any'; EdgeTraversalPolicy = 'Block'
        LocalAddress = $lan.Address; RemoteAddress = $lan.RemoteAddresses
        InterfaceAlias = $lan.InterfacePattern
    }
    Invoke-JindaStep "OpenSSH: scope the $ruleName rule in Windows Defender Firewall with Advanced Security on $env:COMPUTERNAME" {
        if ($rule) {
            Set-NetFirewallRule -Name $ruleName @ruleSettings -ErrorAction Stop | Out-Null
        } else {
            New-NetFirewallRule -Name $ruleName -DisplayName 'OpenSSH Server (sshd)' @ruleSettings -ErrorAction Stop | Out-Null
        }
    }
    Set-JindaHeeschWifiOpenSSHRule -PrimaryAddress $lan.Address
    if ($restartNeeded) {
        Write-Warning 'OpenSSH requires a restart. Restart Windows and run setup again to finish enabling the SSH service.'
        return $true
    }
    Invoke-JindaStep 'OpenSSH: start and verify the sshd service' {
        $service = Get-Service -Name sshd -ErrorAction Stop
        Set-Service -Name sshd -StartupType Automatic -ErrorAction Stop
        if ($service.Status -ne 'Running') { Start-Service -Name sshd -ErrorAction Stop }
        if ((Get-Service -Name sshd -ErrorAction Stop).Status -ne 'Running') {
            throw 'OpenSSH is installed, but the sshd service is not running.'
        }
    }
    Invoke-JindaStep 'OpenSSH: configure the PowerShell SSH subsystem' { Enable-JindaSshPowerShell }
    Invoke-JindaStep 'OpenSSH: verify the TCP listener and its inbound rule' { Test-JindaOpenSSHSetup -RuleName $ruleName -Lan $lan }
    if ($SshPublicKey) {
        Invoke-JindaStep 'OpenSSH: authorize the management public key' { Add-JindaOpenSSHManagementKey -PublicKey $SshPublicKey }
    }
    Write-Host 'OpenSSH is installed and sshd is configured to start with Windows.'
    Write-Host 'Use an existing Windows account and its password or configured SSH key.'
    return $false
}

function Initialize-JindaClamAV {
    $directory = foreach ($programFiles in @($env:ProgramW6432, $env:ProgramFiles, ${env:ProgramFiles(x86)})) {
        if (-not $programFiles) { continue }
        $candidate = Join-Path $programFiles 'ClamAV'
        if ((Test-Path -LiteralPath (Join-Path $candidate 'clamscan.exe') -PathType Leaf) -and
            (Test-Path -LiteralPath (Join-Path $candidate 'freshclam.exe') -PathType Leaf)) {
            $candidate
            break
        }
    }
    if (-not $directory) { throw 'ClamAV: clamscan.exe and freshclam.exe were not found in Program Files.' }

    $config = Join-Path $directory 'freshclam.conf'
    if (-not (Test-Path -LiteralPath $config -PathType Leaf)) {
        $database = Join-Path $directory 'database'
        New-Item -ItemType Directory -Path $database -Force | Out-Null
        $lines = @(
            ('DatabaseDirectory "{0}"' -f $database)
            'DatabaseMirror database.clamav.net'
        )
        [IO.File]::WriteAllLines($config, $lines, [Text.UTF8Encoding]::new($false))
    }
    Write-Host 'ClamAV: downloading or checking virus signatures...'
    $freshclam = Join-Path $directory 'freshclam.exe'
    $PSNativeCommandUseErrorActionPreference = $false
    & $freshclam "--config-file=$config" --stdout | ForEach-Object {
        # FreshClam emits one carriage-return progress update per transfer callback on Windows.
        if ($_ -notmatch '^\s*Time:\s') { Write-Host $_ }
    }
    $updateExitCode = $LASTEXITCODE
    if ($updateExitCode -ne 0) {
        throw "ClamAV is installed, but FreshClam failed (exit code $updateExitCode). Run '$freshclam' as administrator to retry before scanning."
    }
    Write-Host "ClamAV signatures are up to date. Run clamscan.exe from $directory to scan on demand."
}

function Get-JindaSoftwarePackages {
    # Scope is only forced when the manifest supports it; empty means installer default.
    # Ordinary apps without the Essential flag belong to the optional group.
    return @(
        @{ Id = 'TeamViewer.TeamViewer'; Name = 'TeamViewer'; Source = 'winget'; Scope = 'machine'; Extra = @('--installer-type', 'nullsoft'); Essential = $true }
        @{ Id = 'Microsoft.PowerShell'; Name = 'PowerShell 7'; Source = 'winget'; Scope = 'user'; Extra = @('--installer-type', 'msix') }
        @{ Id = 'Google.Chrome'; Name = 'Google Chrome'; Source = 'winget'; Scope = 'machine'; Extra = @(); Essential = $true }
        @{ Id = 'Windows.OpenSSH'; Name = 'OpenSSH client and server'; Source = 'windows-capability' }
        @{ Id = 'Microsoft.VisualStudioCode'; Name = 'Visual Studio Code'; Source = 'winget'; Scope = 'machine'; Extra = @(); Essential = $true }
        # Current desktop OneNote, not the retired OneNote for Windows 10.
        @{ Id = 'XPFFZHVGQWWLHB'; Name = 'OneNote'; Source = 'msstore'; Scope = ''; Extra = @() }
        @{ Id = 'Notepad++.Notepad++'; Name = 'Notepad++'; Source = 'winget'; Scope = 'machine'; Extra = @(); Essential = $true }
        @{ Id = 'Reolink.Reolink'; Name = 'Reolink Client'; Source = 'winget'; Scope = ''; Extra = @() }
        @{ Id = 'dotPDN.PaintDotNet'; Name = 'Paint.NET'; Source = 'winget'; Scope = 'machine'; Extra = @() }
        @{ Id = 'LastPass.LastPass'; Name = 'LastPass'; Source = 'winget'; Scope = ''; Extra = @(); Essential = $true }
        @{ Id = 'Git.Git'; Name = 'Git (including Git Bash)'; Source = 'winget'; Scope = 'machine'; Extra = @(); Essential = $true }
        @{ Id = 'Zoom.Zoom'; Name = 'Zoom'; Source = 'winget'; Scope = 'machine'; Extra = @() }
        # Temporarily disabled: Microsoft Teams installation is not working reliably (user report).
        # @{ Id = 'Microsoft.Teams'; Name = 'Microsoft Teams'; Source = 'winget'; Scope = 'user'; Extra = @('--installer-type', 'msix') }
        @{ Id = 'VideoLAN.VLC'; Name = 'VLC'; Source = 'winget'; Scope = 'machine'; Extra = @() }
        @{ Id = 'voidtools.Everything'; Name = 'Everything'; Source = 'winget'; Scope = 'machine'; Extra = @(); Essential = $true }
        @{ Id = 'ScooterSoftware.BeyondCompare.5'; Name = 'Beyond Compare 5'; Source = 'winget'; Scope = 'machine'; Extra = @('--locale', 'en') }
        @{ Id = '9NT1R1C2HH7J'; Name = 'ChatGPT Classic'; Source = 'msstore'; Scope = ''; Extra = @() }
        # The Codex desktop app is now named ChatGPT; OpenAI.Codex is the separate CLI.
        @{ Id = 'OpenAI.ChatGPT'; Name = 'Codex desktop (ChatGPT)'; Source = 'winget'; Scope = ''; Extra = @('--installer-type', 'msix'); RequiresInteractiveSession = $true }
        @{ Id = 'OpenWhisperSystems.Signal'; Name = 'Signal'; Source = 'winget'; Scope = 'user'; Extra = @() }
        @{ Id = 'OBSProject.OBSStudio'; Name = 'OBS Studio'; Source = 'winget'; Scope = 'machine'; Extra = @('--installer-type', 'nullsoft') }
        @{ Id = 'Adobe.Acrobat.Reader.64-bit'; Name = 'Adobe Acrobat Reader'; Source = 'winget'; Scope = 'machine'; Extra = @() }
        @{ Id = 'Cisco.ClamAV'; Name = 'ClamAV'; Source = 'winget'; Scope = 'machine'; Extra = @('--installer-type', 'wix') }
        # Projection players are explicit opt-ins; WhatsApp must be the final app.
        @{ Id = 'Yodeck.Player'; Name = 'Yodeck Player'; Source = 'yodeck' }
        @{ Id = 'Xibo.Player'; Name = 'Xibo Player'; Source = 'xibo' }
        @{ Id = '9NKSQGP7F2NH'; Name = 'WhatsApp'; Source = 'msstore'; Scope = ''; Extra = @() }
    )
}

function Get-JindaSkippedApps {
    param(
        [string]$Path = (Join-Path $PSScriptRoot 'skip-apps.conf'),
        [string]$LocalPath = 'C:\Support\skip-apps.conf'
    )

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw "App skip configuration is missing: $Path. Download the complete Jinda package."
    }
    $configPaths = @($Path)
    if (Test-Path -LiteralPath $LocalPath -ErrorAction Stop) {
        $configPaths += $LocalPath
    }
    # Accept old local skip files that still list Discord.
    $knownIds = @(Get-JindaSoftwarePackages | ForEach-Object { $_.Id }) + @('Discord.Discord', 'Microsoft.Teams')
    $skipped = @()
    foreach ($configPath in $configPaths) {
        $lineNumber = 0
        foreach ($line in (Get-Content -LiteralPath $configPath -Encoding UTF8 -ErrorAction Stop)) {
            $lineNumber++
            $id = ($line -replace '#.*$', '').Trim()
            if (-not $id) { continue }
            if ($id -notin $knownIds) {
                throw "Unknown app ID '$id' in ${configPath} at line $lineNumber. Use an ID from the commented app list."
            }
            if ($id -notin $skipped) { $skipped += $id }
        }
    }
    return $skipped
}

function Get-JindaWinGetIndexVersion {
    Get-AppxPackage -Name 'Microsoft.Winget.Source' -ErrorAction Stop |
        Where-Object PackageFamilyName -eq 'Microsoft.Winget.Source_8wekyb3d8bbwe' |
        ForEach-Object { [version]$_.Version } |
        Sort-Object -Descending | Select-Object -First 1
}

function Update-JindaWinGetSource {
    param([string]$WingetPath)

    Write-Host ''
    Write-Host '[START] Refresh and verify the WinGet package index'
    try {
        # Capture the offered version before updating in case Microsoft publishes another index during the run.
        $sourceUri = 'https://cdn.winget.microsoft.com/cache/source2.msix'
        $response = Invoke-WebRequest -Uri $sourceUri -Method Head -UseBasicParsing -TimeoutSec 20 -ErrorAction Stop
        $versionHeader = $response.Headers['x-ms-meta-sourceversion'] | Select-Object -First 1
        $offeredVersion = $null
        if (-not [version]::TryParse($versionHeader, [ref]$offeredVersion) -or $offeredVersion.Revision -lt 0) {
            throw 'Microsoft did not return a valid WinGet index version.'
        }

        & $WingetPath source update --name winget --disable-interactivity | Out-Host
        $updateExitCode = $LASTEXITCODE
        if ($updateExitCode -ne 0) {
            $exitCodeHex = '{0:X8}' -f ($updateExitCode -band 0xFFFFFFFFL)
            throw "WinGet source update failed (exit code $updateExitCode / 0x$exitCodeHex)."
        }

        # WinGet can report success while the old package remains registered.
        $localVersion = Get-JindaWinGetIndexVersion
        if (-not $localVersion -or $localVersion -lt $offeredVersion) {
            Write-Host 'WinGet left the index out of date. Registering the Microsoft source package for this account...'
            $sourcePackage = Join-Path $env:TEMP ('jinda-winget-source-' + [guid]::NewGuid().ToString('N') + '.msix')
            try {
                Invoke-WebRequest -Uri $sourceUri -UseBasicParsing -OutFile $sourcePackage -TimeoutSec 60 -ErrorAction Stop
                Add-AppxPackage -Path $sourcePackage -ErrorAction Stop | Out-Null
            }
            finally {
                Remove-Item -LiteralPath $sourcePackage -Force -ErrorAction SilentlyContinue
            }
            $localVersion = Get-JindaWinGetIndexVersion
        }
        if (-not $localVersion) {
            throw 'The WinGet package index is not registered for this Windows account.'
        }
        if ($localVersion -lt $offeredVersion) {
            throw "The local WinGet index ($localVersion) is older than the version offered by Microsoft ($offeredVersion)."
        }
        Write-Host "WinGet package index verified (local $localVersion, offered $offeredVersion)."
    }
    catch {
        Write-Host ''
        throw "Setup stopped before app installation because the WinGet package index could not be refreshed or verified. $($_.Exception.Message)"
    }
}

function Get-JindaVSCodeInstallDecision {
    param([string]$WingetPath, [switch]$CloseVSCodeForUpdate)

    $codeProcesses = @(Get-Process -Name Code -ErrorAction SilentlyContinue)
    if ($codeProcesses.Count -eq 0) { return 'Install' }

    $updates = @(& $WingetPath list --id Microsoft.VisualStudioCode --exact --source winget --scope machine `
        --upgrade-available --accept-source-agreements --disable-interactivity)
    $exitCode = '{0:X8}' -f ($LASTEXITCODE -band 0xFFFFFFFFL)
    if ($exitCode -ne '00000000') {
        Write-Warning "VS Code is open and WinGet could not confirm an update (0x$exitCode). Skipping VS Code."
        return 'Skip'
    }
    if (-not ($updates -match '\sMicrosoft\.VisualStudioCode\s+\S+\s+\S+')) {
        return 'Current'
    }

    if (-not $CloseVSCodeForUpdate) {
        Write-Warning 'VS Code is open. Close permission was declined; skipping its update.'
        return 'Skip'
    }
    $sessionId = (Get-Process -Id $PID).SessionId
    if ($env:TERM_PROGRAM -eq 'vscode' -or $env:VSCODE_PID -or $sessionId -eq 0 -or
        @($codeProcesses | Where-Object { $_.SessionId -ne $sessionId }).Count) {
        Write-Warning 'Run setup from a separate PowerShell window on the same desktop as VS Code to close it for an update. Skipping VS Code.'
        return 'Skip'
    }

    $windows = @($codeProcesses | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero })
    if ($windows.Count) {
        Write-Host 'Closing VS Code for its update. Respond to any save prompt in VS Code.'
        foreach ($process in $windows) {
            try { $null = $process.CloseMainWindow() }
            catch { Write-Verbose $_.Exception.Message }
        }
        Wait-Process -Id $codeProcesses.Id -Timeout 20 -ErrorAction SilentlyContinue
    }
    if (Get-Process -Name Code -ErrorAction SilentlyContinue) {
        Write-Warning 'VS Code is still running. Skipping its update.'
        return 'Skip'
    }
    return 'Install'
}

function Install-JindaSoftware {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param(
        [switch]$EnableOpenSSH, [switch]$SkipApps, [string]$LanIPAddress, [string]$SshPublicKey,
        [ValidateSet('All', 'Essential', 'Optional')][string]$AppGroup = 'All',
        [switch]$CloseVSCodeForUpdate,
        [switch]$InstallYodeck, [switch]$InstallXibo, [switch]$InstallClamAV, [switch]$InstallPowerShell7,
        [switch]$SelectedStepsOnly, [switch]$CloseVSCodeForUpdateOnly
    )

    Set-StrictMode -Version Latest
    $ErrorActionPreference = 'Stop'
    $PSNativeCommandUseErrorActionPreference = $false
    if ($CloseVSCodeForUpdateOnly) {
        if ($PSCmdlet.ShouldProcess('VS Code', 'Close normally if WinGet confirms an available update')) {
            $winget = Get-Command -Name 'winget.exe' -CommandType Application -ErrorAction Stop
            $null = Get-JindaVSCodeInstallDecision -WingetPath $winget.Source -CloseVSCodeForUpdate
        }
        return $false
    }
    # Validate the package list and any machine-specific list before installing.
    $skippedApps = @(Invoke-JindaStep 'Read skip-apps.conf' { Get-JindaSkippedApps })
    if ($SshPublicKey -and -not $EnableOpenSSH) {
        throw 'The public key requires the OpenSSH installation option to be enabled.'
    }
    if ($SshPublicKey -and 'Windows.OpenSSH' -notin $skippedApps) {
        $SshPublicKey = ConvertTo-JindaEd25519PublicKey -PublicKey $SshPublicKey
    }
    $packages = @(foreach ($package in (Get-JindaSoftwarePackages)) {
        if ($package.Id -eq 'Windows.OpenSSH') {
            if (-not $EnableOpenSSH) {
                Write-Host 'OpenSSH was not selected; existing installation and settings are unchanged.'
                continue
            }
        } elseif ($package.Id -eq 'Microsoft.PowerShell') {
            if (-not $InstallPowerShell7) { continue }
        } elseif ($package.Id -eq 'Yodeck.Player') {
            if (-not $InstallYodeck) { continue }
        } elseif ($package.Id -eq 'Xibo.Player') {
            if (-not $InstallXibo) { continue }
        } elseif ($package.Id -eq 'Cisco.ClamAV') {
            if (-not $InstallClamAV) { continue }
        } elseif ($SkipApps -or ($AppGroup -eq 'Essential' -and -not $package['Essential']) -or
            ($AppGroup -eq 'Optional' -and $package['Essential'])) {
            continue
        }
        if ($package.Id -in $skippedApps) {
            Write-Host ''
            Write-Host "$($package.Name): skipped by skip-apps.conf; existing installation left unchanged."
        } else {
            $package
        }
    })
    if ($packages.Count -eq 0) {
        Write-Host 'No software components selected.'
        return $false
    }
    $needsWinGet = @($packages | Where-Object { $_.Source -in @('winget', 'msstore') }).Count -gt 0
    $winget = $null
    if ($needsWinGet) {
        $winget = Get-Command -Name 'winget.exe' -CommandType Application -ErrorAction SilentlyContinue
        if (-not $winget) {
            throw 'WinGet is missing. Install or update App Installer using the Microsoft Store, then reopen PowerShell.'
        }
        if ($PSCmdlet.ShouldProcess('WinGet package index', 'Refresh and verify the index')) {
            Update-JindaWinGetSource -WingetPath $winget.Source
        } elseif (-not $WhatIfPreference) {
            Write-Host ''
            throw 'Setup stopped before app installation because WinGet index verification was declined.'
        }
    }

    $restartNeeded = $false
    if ($needsWinGet -and -not $SelectedStepsOnly -and $PSCmdlet.ShouldProcess('WinGet (Microsoft.AppInstaller)', 'Upgrade if a newer version is available')) {
        Write-Host ''
        Write-Host '[START] Check for a WinGet update and install it if available'
        # Microsoft-supported self-update; no extra PowerShell module is required.
        # https://learn.microsoft.com/en-us/windows/msix/app-installer/install-update-app-installer
        & $winget.Source upgrade --id Microsoft.AppInstaller --exact --source winget --silent --accept-package-agreements --accept-source-agreements --disable-interactivity | Out-Host
        $wingetExitCode = $LASTEXITCODE
        $exitCodeHex = '{0:X8}' -f ($wingetExitCode -band 0xFFFFFFFFL)
        switch ($exitCodeHex) {
            '00000000' { Write-Host 'WinGet update completed.' }
            '8A15002B' { Write-Host 'WinGet: no newer version is available.' }
            '00000BC2' { $restartNeeded = $true }
            default { throw "WinGet self-update failed (exit code $wingetExitCode / 0x$exitCodeHex). App installation has not started." }
        }
        # Updating App Installer can replace the executable's versioned path.
        $winget = Get-Command -Name 'winget.exe' -CommandType Application -ErrorAction SilentlyContinue
        if (-not $winget) {
            throw 'WinGet was not found after its update. Reopen PowerShell and run setup again.'
        }
    }

    $appsSkippedForSignIn = @()
    $softwareTimer = [Diagnostics.Stopwatch]::StartNew()
    $packageIndex = 0
    foreach ($package in $packages) {
        $percent = [Math]::Floor(100.0 * $packageIndex / $packages.Count)
        $packageIndex++
        Write-JindaProgress "Software steps ($packageIndex/$($packages.Count)): $($package.Name)" $softwareTimer $percent
        if ($package.Source -eq 'windows-capability') {
            if (Invoke-JindaStep 'Install and configure Windows OpenSSH' {
                Install-JindaOpenSSH -LanIPAddress $LanIPAddress -SshPublicKey $SshPublicKey -WhatIf:$WhatIfPreference
            }) { $restartNeeded = $true }
            continue
        }
        if ($package.Source -eq 'yodeck') {
            if (Invoke-JindaStep 'Install Yodeck Player' { Install-JindaYodeck -WhatIf:$WhatIfPreference }) { $restartNeeded = $true }
            continue
        }
        if ($package.Source -eq 'xibo') {
            if (Invoke-JindaStep 'Install Xibo Player' { Install-JindaXibo -WhatIf:$WhatIfPreference }) { $restartNeeded = $true }
            continue
        }
        Write-Host ''
        if ($package['RequiresInteractiveSession'] -and (Get-Process -Id $PID).SessionId -eq 0) {
            $appsSkippedForSignIn += $package.Name
            Write-Warning "$($package.Name): installation requires an interactive Windows session. Skipping this app."
            continue
        }
        if (-not $PSCmdlet.ShouldProcess($package.Name, 'Install using WinGet')) {
            continue
        }
        if ($package.Id -eq 'Microsoft.VisualStudioCode') {
            $decision = Get-JindaVSCodeInstallDecision -WingetPath $winget.Source -CloseVSCodeForUpdate:$CloseVSCodeForUpdate
            if ($decision -eq 'Skip') { continue }
            if ($decision -eq 'Current') {
                Write-Host 'VS Code: WinGet reports no available update.'
                Install-JindaVSCodePowerShellExtension
                continue
            }
        }
        $wingetArguments = @(
            'install', '--id', $package.Id, '--exact', '--source', $package.Source,
            '--silent',
            '--accept-package-agreements', '--accept-source-agreements', '--disable-interactivity'
        ) + $package.Extra
        if ($package.Scope) { $wingetArguments += @('--scope', $package.Scope) }
        Write-Host "[START] Install or update $($package.Name) using WinGet ($($package.Id))"
        try {
            & $winget.Source @wingetArguments | Out-Host
            $wingetExitCode = $LASTEXITCODE
            $exitCodeHex = '{0:X8}' -f ($wingetExitCode -band 0xFFFFFFFFL)
            if ($package.Source -eq 'msstore' -and $exitCodeHex -in @('80070520', '8A150075', '8A150076', '8A150077')) {
                $appsSkippedForSignIn += $package.Name
                Write-Warning "$($package.Name): Microsoft Store sign-in is unavailable (0x$exitCodeHex). Skipping this app."
                continue
            }
            switch ($exitCodeHex) {
                '00000000' { Write-Host "$($package.Name) is available." }
                '8A15002B' { Write-Host "$($package.Name): no newer version is available from WinGet." }
                '8A150061' { Write-Host "$($package.Name) is already installed; skipped." }
                '00000BC2' { $restartNeeded = $true }
                default { throw "$($package.Name): WinGet failed (exit code $wingetExitCode / 0x$exitCodeHex)." }
            }
            if ($package.Id -eq 'Microsoft.VisualStudioCode') {
                Install-JindaVSCodePowerShellExtension
            }
            if ($package.Id -eq 'Cisco.ClamAV') {
                Initialize-JindaClamAV
            }
        }
        catch {
            if ($package.Id -ne 'Google.Chrome') {
                Write-Host "[FAILED] $($package.Name) ($($package.Id)): $($_.Exception.Message)" -ForegroundColor Red
                throw
            }
            Write-Warning "Google Chrome did not complete successfully: $($_.Exception.Message) Installation will continue with the remaining apps."
        }
    }
    if ($appsSkippedForSignIn.Count) {
        Write-Host ''
        Write-Warning "Apps skipped because a sign-in session was unavailable: $($appsSkippedForSignIn -join ', ')."
    }
    if ($restartNeeded) {
        Write-Warning 'Software is installed. Restart Windows to complete the installation.'
    }
    Write-JindaProgress "Software steps processed ($($packages.Count)/$($packages.Count))" $softwareTimer 100
    return $restartNeeded
}



if ($MyInvocation.InvocationName -ne '.') {
    try {
        $scriptArguments = @()
        if ($EnableOpenSSH) { $scriptArguments += '-EnableOpenSSH' }
        if ($SkipApps) { $scriptArguments += '-SkipApps' }
        if ($AppGroup -ne 'All') { $scriptArguments += @('-AppGroup', $AppGroup) }
        if ($CloseVSCodeForUpdate) { $scriptArguments += '-CloseVSCodeForUpdate' }
        if ($InstallYodeck) { $scriptArguments += '-InstallYodeck' }
        if ($InstallXibo) { $scriptArguments += '-InstallXibo' }
        if ($InstallClamAV) { $scriptArguments += '-InstallClamAV' }
        if ($InstallPowerShell7) { $scriptArguments += '-InstallPowerShell7' }
        if ($SelectedStepsOnly) { $scriptArguments += '-SelectedStepsOnly' }
        if ($CloseVSCodeForUpdateOnly) { $scriptArguments += '-CloseVSCodeForUpdateOnly' }
        if ($LanIPAddress) { $scriptArguments += @('-LanIPAddress', $LanIPAddress) }
        if ($SshPublicKey) { $scriptArguments += @('-SshPublicKey', $SshPublicKey) }
        $exitCode = Invoke-JindaManagedScript -ScriptPath $PSCommandPath -ScriptArguments $scriptArguments -RuntimeReady:$RuntimeReady -WhatIf:$WhatIfPreference -Work {
            if (Install-JindaSoftware -EnableOpenSSH:$EnableOpenSSH -SkipApps:$SkipApps -AppGroup $AppGroup -CloseVSCodeForUpdate:$CloseVSCodeForUpdate -LanIPAddress $LanIPAddress -SshPublicKey $SshPublicKey -InstallYodeck:$InstallYodeck -InstallXibo:$InstallXibo -InstallClamAV:$InstallClamAV -InstallPowerShell7:$InstallPowerShell7 -SelectedStepsOnly:$SelectedStepsOnly -CloseVSCodeForUpdateOnly:$CloseVSCodeForUpdateOnly) { return 3010 }
            return 0
        }
        exit $exitCode
    }
    catch {
        Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}
