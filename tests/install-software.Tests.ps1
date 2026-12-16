# Auteur: Alexander (eerste Git-commit), Codex (AI) (deze wijziging)
# Datum aanmaak: 2026-10-11
# Laatste wijziging: 2026-12-16
# Doel: De software-installatie en de WinGet-aanroepen offline testen.
# AI-chatnaam: Onbekend
# AI-chatlink: Onbekend
# Wijzigingshistorie:
# 2026-12-16 - Test de beperkte installatie en alleen VS Code afsluiten - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-15 - Test de afzonderlijke PowerShell 7-installatie en MSIX-selectie - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-09 - Test de PowerShell MSIX-installatie voor het uitvoerende account - Controleer SSH- en WinRM-toegang - codex://threads/01a259e7-82e1-74e1-9e92-ee564da4390d
# 2026-12-09 - Test het sluiten en overslaan van VS Code bij een update - Controleer SSH- en WinRM-toegang - codex://threads/01a259e7-82e1-74e1-9e92-ee564da4390d
. (Join-Path (Split-Path -Parent $PSScriptRoot) 'install-software.ps1')

function Invoke-JindaFakeWinget {
    $script:wingetSequence.Add($args[0])
    if ($args[0] -eq 'source') {
        $script:wingetSourceCalls.Add(@($args))
        $global:LASTEXITCODE = $script:wingetSourceExitCode
        Write-Output 'Simulated WinGet source update output'
        return
    }
    if ($args[0] -eq 'upgrade') {
        $script:wingetUpgradeCalls.Add(@($args))
        $global:LASTEXITCODE = $script:wingetUpgradeExitCode
        Write-Output 'Simulated WinGet self-update output'
        return
    }
    if ($args[0] -eq 'list') {
        $global:LASTEXITCODE = $script:vsCodeListExitCode
        if ($script:vsCodeUpdateAvailable) { Write-Output 'Visual Studio Code   Microsoft.VisualStudioCode   1.148.0   1.149.0' }
        return
    }
    $script:wingetCalls.Add(@($args))
    $script:appOrder.Add($args[2])
    if ($script:throwChrome -and $args -contains 'Google.Chrome') { throw 'Simulated Chrome process error' }
    $global:LASTEXITCODE = $script:wingetExitCodes[$script:wingetCalls.Count - 1]
    Write-Output 'Simulated WinGet output'
}

function Invoke-JindaUpdatedFakeWinget {
    $script:updatedWingetUsed = $true
    Invoke-JindaFakeWinget @args
}

Describe 'ClamAV signature update during setup' {
    BeforeEach {
        $script:originalProgramW6432 = $env:ProgramW6432
        $env:ProgramW6432 = $TestDrive
        $script:clamAVPath = Join-Path $TestDrive 'ClamAV'
        New-Item -Path $script:clamAVPath -ItemType Directory -Force | Out-Null
        New-Item -Path (Join-Path $script:clamAVPath 'clamscan.exe') -ItemType File -Force | Out-Null
        $script:freshclamStub = Join-Path $script:clamAVPath 'freshclam.cmd'
        @'
@echo off
echo Arguments: %*
echo Time:   0.0s
echo Time:   2.6s, ETA:   0.0s [========================^>] 84.95MiB/84.95MiB
echo Database test passed.
echo WARNING: Example FreshClam warning.
if exist "%~dp0fail-update" (
    echo ERROR: Example FreshClam error.
    exit /b 52
)
exit /b 0
'@ | Set-Content -LiteralPath $script:freshclamStub -Encoding Ascii
        Mock Join-Path { $script:freshclamStub } -ParameterFilter {
            $Path -eq $script:clamAVPath -and $ChildPath -eq 'freshclam.exe'
        }
        Mock Write-Host {}
    }

    AfterEach { $env:ProgramW6432 = $script:originalProgramW6432 }

    It 'runs FreshClam once and shows results and warnings without transfer progress rows' {
        Initialize-JindaClamAV
        $config = Join-Path $script:clamAVPath 'freshclam.conf'
        @(Get-Content -LiteralPath $config) -contains 'DatabaseMirror database.clamav.net' | Should Be $true
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter {
            $Object -like 'Arguments:*--config-file=*freshclam.conf* --stdout'
        }
        Assert-MockCalled Write-Host -Times 0 -Exactly -Scope It -ParameterFilter { $Object -like 'Time:*' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'Database test passed.' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'WARNING: Example FreshClam warning.' }
    }

    It 'preserves a custom configuration and reports a failing signature update' {
        $config = Join-Path $script:clamAVPath 'freshclam.conf'
        Set-Content -LiteralPath $config -Value 'PrivateMirror https://mirror.example.test'
        New-Item -Path (Join-Path $script:clamAVPath 'fail-update') -ItemType File -Force | Out-Null
        { Initialize-JindaClamAV } | Should Throw 'FreshClam failed (exit code 52)'
        Get-Content -LiteralPath $config | Should Be 'PrivateMirror https://mirror.example.test'
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'ERROR: Example FreshClam error.' }
    }
}

Describe 'All requested Jinda applications' {
    BeforeEach {
        $script:wingetCalls = New-Object 'System.Collections.Generic.List[object]'
        $script:wingetSourceCalls = New-Object 'System.Collections.Generic.List[object]'
        $script:wingetUpgradeCalls = New-Object 'System.Collections.Generic.List[object]'
        $script:wingetSequence = New-Object 'System.Collections.Generic.List[string]'
        $script:appOrder = New-Object 'System.Collections.Generic.List[string]'
        $script:wingetUpgradeExitCode = 0
        $script:wingetSourceExitCode = 0
        $script:localIndexVersion = '2026.1111.1420.27'
        $script:windowsSessionId = 1
        $script:wingetExitCodes = @(0) * 20
        $script:throwChrome = $false
        $script:vsCodeListExitCode = 0
        $script:vsCodeUpdateAvailable = $false
        Mock Get-Process {} -ParameterFilter { $Name -contains 'Code' }
        Mock Get-JindaSkippedApps { @() }
        Mock Install-JindaYodeck { $script:appOrder.Add('Yodeck'); $false }
        Mock Install-JindaXibo { $script:appOrder.Add('Xibo'); $false }
        Mock Initialize-JindaClamAV {}
        Mock Install-JindaOpenSSH { $false }
        Mock Install-JindaVSCodePowerShellExtension {}
        Mock Get-Command { [pscustomobject]@{ Source = 'Invoke-JindaFakeWinget' } } -ParameterFilter { $Name -eq 'winget.exe' }
        Mock Get-Process { [pscustomobject]@{ SessionId = $script:windowsSessionId } } -ParameterFilter { $Id -contains $PID }
        Mock Invoke-WebRequest { throw 'Unexpected web request' }
        Mock Invoke-WebRequest { [pscustomobject]@{ Headers = @{ 'x-ms-meta-sourceversion' = @('2026.1111.1420.27') } } } -ParameterFilter {
            $Uri -eq 'https://cdn.winget.microsoft.com/cache/source2.msix' -and $Method -eq 'Head'
        }
        Mock Get-AppxPackage {
            [pscustomobject]@{ PackageFamilyName = 'Microsoft.Winget.Source_8wekyb3d8bbwe'; Version = [version]$script:localIndexVersion }
        } -ParameterFilter { $Name -eq 'Microsoft.Winget.Source' }
        Mock Add-AppxPackage { throw 'Unexpected AppX registration' }
        Mock Remove-Item {} -ParameterFilter { $LiteralPath -like '*jinda-winget-source-*.msix' }
    }

    It 'does not close the editor if no VS Code update is available' {
        Mock Get-Process { [pscustomobject]@{ Id = 12345 } } -ParameterFilter { $Name -contains 'Code' }
        Install-JindaSoftware -CloseVSCodeForUpdate | Should Be $false
        $script:appOrder -contains 'Microsoft.VisualStudioCode' | Should Be $false
        Assert-MockCalled Install-JindaVSCodePowerShellExtension -Times 1 -Exactly -Scope It
    }

    It 'skips a VS Code update when close permission is declined and continues with later apps' {
        $script:vsCodeUpdateAvailable = $true
        Mock Get-Process { [pscustomobject]@{ Id = 12345 } } -ParameterFilter { $Name -contains 'Code' }
        Install-JindaSoftware | Should Be $false
        $script:appOrder -contains 'Microsoft.VisualStudioCode' | Should Be $false
        $script:appOrder -contains 'Notepad++.Notepad++' | Should Be $true
    }

    It 'requests a normal close and updates VS Code once it exits' {
        $script:vsCodeUpdateAvailable = $true
        $script:codeProcess = [pscustomobject]@{ Id = 12345; SessionId = 1; MainWindowHandle = [IntPtr]1; CloseRequested = $false }
        $script:codeProcess | Add-Member ScriptMethod CloseMainWindow { $this.CloseRequested = $true; return $true }
        Mock Get-Process {
            if (-not $script:codeProcess.CloseRequested) { $script:codeProcess }
        } -ParameterFilter { $Name -contains 'Code' }
        Mock Wait-Process {}
        Install-JindaSoftware -CloseVSCodeForUpdate | Should Be $false
        $script:codeProcess.CloseRequested | Should Be $true
        $script:appOrder -contains 'Microsoft.VisualStudioCode' | Should Be $true
    }

    It 'skips a VS Code update when the normal close does not finish' {
        $script:vsCodeUpdateAvailable = $true
        $script:codeProcess = [pscustomobject]@{ Id = 12345; SessionId = 1; MainWindowHandle = [IntPtr]1 }
        $script:codeProcess | Add-Member ScriptMethod CloseMainWindow { return $false }
        Mock Get-Process { $script:codeProcess } -ParameterFilter { $Name -contains 'Code' }
        Mock Wait-Process {}
        Install-JindaSoftware -CloseVSCodeForUpdate | Should Be $false
        $script:appOrder -contains 'Microsoft.VisualStudioCode' | Should Be $false
        $script:appOrder -contains 'Notepad++.Notepad++' | Should Be $true
    }

    It 'leaves VS Code open when it hosts the setup terminal' {
        $script:vsCodeUpdateAvailable = $true
        $script:codeProcess = [pscustomobject]@{ Id = 12345; SessionId = 1; MainWindowHandle = [IntPtr]1; CloseRequested = $false }
        $script:codeProcess | Add-Member ScriptMethod CloseMainWindow { $this.CloseRequested = $true; return $true }
        Mock Get-Process { $script:codeProcess } -ParameterFilter { $Name -contains 'Code' }
        Mock Wait-Process {}
        $originalTerminal = $env:TERM_PROGRAM
        try {
            $env:TERM_PROGRAM = 'vscode'
            Install-JindaSoftware -CloseVSCodeForUpdate | Should Be $false
        }
        finally {
            $env:TERM_PROGRAM = $originalTerminal
        }
        $script:codeProcess.CloseRequested | Should Be $false
        $script:appOrder -contains 'Microsoft.VisualStudioCode' | Should Be $false
    }

    It 'installs and configures ClamAV independently of the regular app groups' {
        Install-JindaSoftware -SkipApps -InstallClamAV | Should Be $false
        $script:wingetCalls.Count | Should Be 1
        ($script:wingetCalls[0] -join ' ') | Should Match '^install --id Cisco.ClamAV --exact --source winget .*--installer-type wix --scope machine$'
        Assert-MockCalled Initialize-JindaClamAV -Times 1 -Exactly -Scope It
    }

    It 'checks the WinGet source without upgrading WinGet when only ClamAV was selected' {
        Install-JindaSoftware -SkipApps -InstallClamAV -SelectedStepsOnly | Should Be $false
        $script:wingetSourceCalls.Count | Should Be 1
        $script:wingetUpgradeCalls.Count | Should Be 0
        $script:wingetCalls.Count | Should Be 1
        ($script:wingetCalls[0] -join ' ') | Should Match '^install --id Cisco.ClamAV '
    }

    It 'only checks and closes VS Code when the close step was selected on its own' {
        Mock Get-JindaVSCodeInstallDecision { 'Install' }
        Install-JindaSoftware -CloseVSCodeForUpdateOnly -SelectedStepsOnly | Should Be $false
        Assert-MockCalled Get-JindaVSCodeInstallDecision -Times 1 -Exactly -Scope It -ParameterFilter { $CloseVSCodeForUpdate }
        $script:wingetCalls.Count | Should Be 0
        $script:wingetSourceCalls.Count | Should Be 0
        $script:wingetUpgradeCalls.Count | Should Be 0
    }

    It 'refreshes the source, accepts an already-current index and upgrades WinGet before the apps' {
        Install-JindaSoftware -InstallPowerShell7 | Should Be $false
        $script:wingetSequence[0] | Should Be 'source'
        $script:wingetSequence[1] | Should Be 'upgrade'
        $script:wingetSequence[2] | Should Be 'install'
        $script:wingetSourceCalls.Count | Should Be 1
        ($script:wingetSourceCalls[0] -join ' ') | Should Be 'source update --name winget --disable-interactivity'
        $script:wingetUpgradeCalls.Count | Should Be 1
        $call = $script:wingetUpgradeCalls[0]
        $call[[array]::IndexOf($call, '--id') + 1] | Should Be 'Microsoft.AppInstaller'
        $call[[array]::IndexOf($call, '--source') + 1] | Should Be 'winget'
        foreach ($flag in @('--exact', '--silent', '--accept-package-agreements', '--accept-source-agreements', '--disable-interactivity')) {
            ($call -contains $flag) | Should Be $true
        }
        foreach ($flag in @('--all', '--force', '--allow-reboot', '--include-unknown')) {
            ($call -contains $flag) | Should Be $false
        }
        $script:wingetCalls.Count | Should Be 20
        Assert-MockCalled Initialize-JindaClamAV -Times 0 -Exactly -Scope It
        Assert-MockCalled Add-AppxPackage -Times 0 -Exactly -Scope It
    }

    It 'reads the registered version after updating and accepts an index ahead of the original CDN response' {
        $script:indexReadAfterUpdate = $false
        Mock Get-AppxPackage {
            $script:indexReadAfterUpdate = $script:wingetSequence[-1] -eq 'source'
            [pscustomobject]@{ PackageFamilyName = 'Microsoft.Winget.Source_8wekyb3d8bbwe'; Version = [version]'2026.1111.1532.1' }
        } -ParameterFilter { $Name -eq 'Microsoft.Winget.Source' }
        Install-JindaSoftware -InstallPowerShell7 | Should Be $false
        $script:indexReadAfterUpdate | Should Be $true
        $script:wingetCalls.Count | Should Be 20
    }

    It 'aborts with a blank line before the error when the source update returns a failure' {
        $script:wingetSourceExitCode = -1978335217
        $script:sourceMessages = New-Object 'System.Collections.Generic.List[string]'
        Mock Write-Host { $script:sourceMessages.Add([string]$Object) }
        { Install-JindaSoftware } | Should Throw 'WinGet source update failed (exit code -1978335217 / 0x8A15000F)'
        $script:sourceMessages[-1] | Should Be ''
        $script:wingetUpgradeCalls.Count | Should Be 0
        $script:wingetCalls.Count | Should Be 0
        Assert-MockCalled Add-AppxPackage -Times 0 -Exactly -Scope It
    }

    It 'repairs an outdated source from the interactive desktop before upgrading WinGet or installing apps' {
        $script:localIndexVersion = '2026.1108.1134.26'
        Mock Invoke-WebRequest {} -ParameterFilter {
            $Uri -eq 'https://cdn.winget.microsoft.com/cache/source2.msix' -and $OutFile -like '*jinda-winget-source-*.msix'
        }
        Mock Add-AppxPackage {
            $script:wingetSequence.Add('register source')
            $script:localIndexVersion = '2026.1111.1420.27'
        }
        Install-JindaSoftware -InstallPowerShell7 | Should Be $false
        ($script:wingetSequence[0..3] -join ',') | Should Be 'source,register source,upgrade,install'
        Assert-MockCalled Get-AppxPackage -Times 2 -Exactly -Scope It -ParameterFilter { $Name -eq 'Microsoft.Winget.Source' }
        Assert-MockCalled Remove-Item -Times 1 -Exactly -Scope It -ParameterFilter { $LiteralPath -like '*jinda-winget-source-*.msix' }
        $script:wingetCalls.Count | Should Be 20
    }

    It 'registers the official source in a service session and verifies it before installing apps' {
        $script:windowsSessionId = 0
        $script:localIndexVersion = '2026.1108.1134.26'
        Mock Invoke-WebRequest {} -ParameterFilter {
            $Uri -eq 'https://cdn.winget.microsoft.com/cache/source2.msix' -and $OutFile -like '*jinda-winget-source-*.msix'
        }
        Mock Add-AppxPackage { $script:localIndexVersion = '2026.1111.1420.27' }
        Install-JindaSoftware -InstallPowerShell7 | Should Be $false
        Assert-MockCalled Add-AppxPackage -Times 1 -Exactly -Scope It -ParameterFilter { $Path -like '*jinda-winget-source-*.msix' }
        Assert-MockCalled Get-AppxPackage -Times 2 -Exactly -Scope It -ParameterFilter { $Name -eq 'Microsoft.Winget.Source' }
        Assert-MockCalled Remove-Item -Times 1 -Exactly -Scope It -ParameterFilter { $LiteralPath -like '*jinda-winget-source-*.msix' }
        $script:wingetCalls.Count | Should Be 19
    }

    It 'stops and removes the temporary package when source registration fails' {
        $script:localIndexVersion = '2026.1108.1134.26'
        Mock Invoke-WebRequest {} -ParameterFilter { $OutFile -like '*jinda-winget-source-*.msix' }
        Mock Add-AppxPackage { throw 'Simulated AppX error' }
        { Install-JindaSoftware } | Should Throw 'Simulated AppX error'
        Assert-MockCalled Remove-Item -Times 1 -Exactly -Scope It -ParameterFilter { $LiteralPath -like '*jinda-winget-source-*.msix' }
        $script:wingetUpgradeCalls.Count | Should Be 0
        $script:wingetCalls.Count | Should Be 0
    }

    It 'stops before any installation if the registered index is still old after repair' {
        $script:localIndexVersion = '2026.1108.1134.26'
        Mock Invoke-WebRequest {} -ParameterFilter { $OutFile -like '*jinda-winget-source-*.msix' }
        Mock Add-AppxPackage {}
        { Install-JindaSoftware -EnableOpenSSH } | Should Throw 'The local WinGet index (2026.1108.1134.26) is older than the version offered by Microsoft (2026.1111.1420.27)'
        Assert-MockCalled Add-AppxPackage -Times 1 -Exactly -Scope It
        Assert-MockCalled Get-AppxPackage -Times 2 -Exactly -Scope It -ParameterFilter { $Name -eq 'Microsoft.Winget.Source' }
        Assert-MockCalled Install-JindaOpenSSH -Times 0 -Exactly -Scope It
        Assert-MockCalled Install-JindaYodeck -Times 0 -Exactly -Scope It
        $script:wingetUpgradeCalls.Count | Should Be 0
        $script:wingetCalls.Count | Should Be 0
    }

    It 'aborts when the offered index version cannot be obtained' {
        Mock Invoke-WebRequest { throw 'Simulated CDN timeout' } -ParameterFilter { $Method -eq 'Head' }
        { Install-JindaSoftware } | Should Throw 'Simulated CDN timeout'
        $script:wingetSequence.Count | Should Be 0
    }

    It 'aborts when Microsoft responds without a valid source version' {
        Mock Invoke-WebRequest { [pscustomobject]@{ Headers = @{} } } -ParameterFilter { $Method -eq 'Head' }
        { Install-JindaSoftware } | Should Throw 'Microsoft did not return a valid WinGet index version'
        $script:wingetSequence.Count | Should Be 0
    }

    It 'aborts when the WinGet index is still unregistered after repair' {
        Mock Get-AppxPackage {} -ParameterFilter { $Name -eq 'Microsoft.Winget.Source' }
        Mock Invoke-WebRequest {} -ParameterFilter { $OutFile -like '*jinda-winget-source-*.msix' }
        Mock Add-AppxPackage {}
        { Install-JindaSoftware } | Should Throw 'The WinGet package index is not registered'
        Assert-MockCalled Add-AppxPackage -Times 1 -Exactly -Scope It
        $script:wingetUpgradeCalls.Count | Should Be 0
        $script:wingetCalls.Count | Should Be 0
    }

    It 'continues when WinGet itself has no newer version' {
        $script:wingetUpgradeExitCode = -1978335189
        Install-JindaSoftware -InstallPowerShell7 | Should Be $false
        $script:wingetCalls.Count | Should Be 20
    }

    It 'stops before all apps when the WinGet self-update fails' {
        $script:wingetUpgradeExitCode = -1978335217
        { Install-JindaSoftware } | Should Throw 'WinGet self-update failed'
        $script:wingetCalls.Count | Should Be 0
        Assert-MockCalled Install-JindaYodeck -Times 0 -Exactly -Scope It
        Assert-MockCalled Install-JindaVSCodePowerShellExtension -Times 0 -Exactly -Scope It
    }

    It 'preserves a WinGet update restart requirement while installing the apps' {
        $script:wingetUpgradeExitCode = 3010
        Install-JindaSoftware -InstallPowerShell7 | Should Be $true
        $script:wingetCalls.Count | Should Be 20
    }

    It 'uses the newly resolved WinGet executable for the apps after updating' {
        $script:wingetResolutions = 0
        $script:updatedWingetUsed = $false
        Mock Get-Command {
            $script:wingetResolutions++
            $path = if ($script:wingetResolutions -eq 1) { 'Invoke-JindaFakeWinget' } else { 'Invoke-JindaUpdatedFakeWinget' }
            [pscustomobject]@{ Source = $path }
        } -ParameterFilter { $Name -eq 'winget.exe' }
        Install-JindaSoftware -InstallPowerShell7 | Should Be $false
        $script:updatedWingetUsed | Should Be $true
        $script:wingetResolutions | Should Be 2
        $script:wingetCalls.Count | Should Be 20
    }

    It 'stops if WinGet disappears after updating instead of using the old executable' {
        $script:wingetResolutions = 0
        Mock Get-Command {
            $script:wingetResolutions++
            if ($script:wingetResolutions -eq 1) { [pscustomobject]@{ Source = 'Invoke-JindaFakeWinget' } }
        } -ParameterFilter { $Name -eq 'winget.exe' }
        { Install-JindaSoftware } | Should Throw 'WinGet was not found after its update'
        $script:wingetCalls.Count | Should Be 0
    }

    It 'installs TeamViewer first, then stable PowerShell MSIX for the current account, and allows app upgrades' {
        $result = Install-JindaSoftware -InstallPowerShell7
        $result | Should Be $false
        $script:wingetCalls.Count | Should Be 20
        ($script:wingetCalls[0] -contains 'TeamViewer.TeamViewer') | Should Be $true
        ($script:wingetCalls[0] -contains 'nullsoft') | Should Be $true
        ($script:wingetCalls[1] -contains 'Microsoft.PowerShell') | Should Be $true
        ($script:wingetCalls[1] -contains 'Microsoft.PowerShell.Preview') | Should Be $false
        ($script:wingetCalls[1] -contains '--version') | Should Be $false
        ($script:wingetCalls[1] -join ' ') | Should Match '--installer-type msix --scope user$'
        ($script:wingetCalls[2] -contains 'Google.Chrome') | Should Be $true
        foreach ($call in $script:wingetCalls) {
            ($call -contains '--silent') | Should Be $true
            ($call -contains '--no-upgrade') | Should Be $false
        }
    }

    It 'accepts already-installed and no-update-needed exit codes' {
        $script:wingetExitCodes = @(-1978335189, -1978335135, -1978335189) + (@(0) * 17)
        (Install-JindaSoftware -InstallPowerShell7) | Should Be $false
        $script:wingetCalls.Count | Should Be 20
    }

    It 'installs the extension immediately after an already-current VS Code' {
        $script:wingetExitCodes[3] = -1978335189
        Mock Install-JindaVSCodePowerShellExtension {
            $script:extensionInstallPosition = $script:wingetCalls.Count
        }
        Install-JindaSoftware -InstallPowerShell7 | Should Be $false
        $script:extensionInstallPosition | Should Be 4
        Assert-MockCalled Install-JindaVSCodePowerShellExtension -Times 1 -Exactly -Scope It
        $script:wingetCalls.Count | Should Be 20
    }

    It 'stops the run if the PowerShell extension fails' {
        Mock Install-JindaVSCodePowerShellExtension { throw 'VS Code: PowerShell extension installation failed' }
        { Install-JindaSoftware -InstallPowerShell7 } | Should Throw 'PowerShell extension installation failed'
        $script:wingetCalls.Count | Should Be 4
        Assert-MockCalled Install-JindaYodeck -Times 0 -Exactly -Scope It
    }





    It 'continues installing the remaining packages when the first requests a reboot' {
        $script:wingetExitCodes = @(3010) + (@(0) * 19)
        (Install-JindaSoftware -InstallPowerShell7) | Should Be $true
        $script:wingetCalls.Count | Should Be 20
    }

    It 'warns about the reported Chrome source error and still attempts every remaining app' {
        $script:wingetExitCodes[2] = -1978335217
        $warnings = @()
        Install-JindaSoftware -InstallPowerShell7 -InstallYodeck -WarningVariable warnings | Should Be $false
        $script:wingetCalls.Count | Should Be 20
        ($script:wingetCalls[2] -contains 'Google.Chrome') | Should Be $true
        ($warnings -join ' ') | Should Match 'Google Chrome.*0x8A15000F.*continue'
        Assert-MockCalled Install-JindaYodeck -Times 1 -Exactly -Scope It
    }

    It 'also continues after a Chrome process exception' {
        $script:throwChrome = $true
        Install-JindaSoftware -InstallPowerShell7 -InstallYodeck | Should Be $false
        $script:wingetCalls.Count | Should Be 20
        Assert-MockCalled Install-JindaYodeck -Times 1 -Exactly -Scope It
    }

    It 'stops on the same source error in VS Code after allowing the Chrome error' {
        $script:wingetExitCodes[2] = -1978335217
        $script:wingetExitCodes[3] = -1978335217
        { Install-JindaSoftware -InstallPowerShell7 } | Should Throw 'Visual Studio Code: WinGet failed'
        $script:wingetCalls.Count | Should Be 4
        Assert-MockCalled Install-JindaYodeck -Times 0 -Exactly -Scope It
    }

    It 'still stops immediately for a failure in each earlier non-Chrome WinGet app' {
        foreach ($failedIndex in (@(0, 1) + (3..18))) {
            $script:wingetCalls = New-Object 'System.Collections.Generic.List[object]'
            $script:wingetExitCodes = @(0) * 20
            $script:wingetExitCodes[$failedIndex] = 1
            { Install-JindaSoftware -InstallPowerShell7 } | Should Throw 'WinGet failed'
            $script:wingetCalls.Count | Should Be ($failedIndex + 1)
        }
        Assert-MockCalled Install-JindaYodeck -Times 0 -Exactly -Scope It
    }

    It 'preserves a later restart requirement after the Chrome error' {
        $script:wingetExitCodes[2] = 1
        $script:wingetExitCodes[3] = 3010
        Install-JindaSoftware -InstallPowerShell7 | Should Be $true
        $script:wingetCalls.Count | Should Be 20
    }

    It 'reports a PowerShell installation failure before attempting Chrome' {
        $script:wingetExitCodes[1] = 1
        { Install-JindaSoftware -InstallPowerShell7 } | Should Throw 'PowerShell 7: WinGet failed'
        $script:wingetCalls.Count | Should Be 2
    }

    It 'does not run WinGet during WhatIf' {
        (Install-JindaSoftware -WhatIf) | Should Be $false
        $script:wingetCalls.Count | Should Be 0
        $script:wingetUpgradeCalls.Count | Should Be 0
        $script:wingetSourceCalls.Count | Should Be 0
        Assert-MockCalled Invoke-WebRequest -Times 0 -Exactly -Scope It
    }

    It 'reports missing WinGet before attempting any package' {
        Mock Get-Command { $null } -ParameterFilter { $Name -eq 'winget.exe' }
        { Install-JindaSoftware } | Should Throw 'WinGet is missing'
        $script:wingetCalls.Count | Should Be 0
    }

    It 'skips configured apps and their related extension or direct-install steps' {
        Mock Get-JindaSkippedApps { @('Google.Chrome', 'TeamViewer.TeamViewer', 'Microsoft.VisualStudioCode', 'LastPass.LastPass', 'Yodeck.Player', 'Xibo.Player', '9NKSQGP7F2NH') }
        Install-JindaSoftware -InstallPowerShell7 -InstallYodeck -InstallXibo | Should Be $false
        $ids = @($script:wingetCalls | ForEach-Object { $_[2] })
        $ids.Count | Should Be 15
        foreach ($id in @('Google.Chrome', 'TeamViewer.TeamViewer', 'Microsoft.VisualStudioCode', 'LastPass.LastPass', '9NKSQGP7F2NH')) {
            ($ids -contains $id) | Should Be $false
        }
        $ids[-1] | Should Be 'Adobe.Acrobat.Reader.64-bit'
        Assert-MockCalled Install-JindaYodeck -Times 0 -Exactly -Scope It
        Assert-MockCalled Install-JindaXibo -Times 0 -Exactly -Scope It
        Assert-MockCalled Install-JindaVSCodePowerShellExtension -Times 0 -Exactly -Scope It
    }

    It 'installs TeamViewer first in the essential group and still installs the VS Code extension' {
        Install-JindaSoftware -AppGroup Essential | Should Be $false
        ($script:appOrder -join ',') | Should Be 'TeamViewer.TeamViewer,Google.Chrome,Microsoft.VisualStudioCode,Notepad++.Notepad++,LastPass.LastPass,Git.Git,voidtools.Everything'
        Assert-MockCalled Install-JindaVSCodePowerShellExtension -Times 1 -Exactly -Scope It
        Assert-MockCalled Install-JindaOpenSSH -Times 0 -Exactly -Scope It
    }

    It 'installs only PowerShell 7 when explicitly selected with both app groups skipped' {
        Install-JindaSoftware -SkipApps -InstallPowerShell7 | Should Be $false
        ($script:appOrder -join ',') | Should Be 'Microsoft.PowerShell'
        ($script:wingetCalls[0] -join ' ') | Should Match '--installer-type msix --scope user$'
    }

    It 'keeps the local skip list effective when only essential apps are selected' {
        Mock Get-JindaSkippedApps { @('TeamViewer.TeamViewer', 'LastPass.LastPass') }
        Install-JindaSoftware -AppGroup Essential | Should Be $false
        ($script:appOrder -join ',') | Should Be 'Google.Chrome,Microsoft.VisualStudioCode,Notepad++.Notepad++,Git.Git,voidtools.Everything'
    }

    It 'installs the optional apps and handles the independent SSH choice' {
        Install-JindaSoftware -AppGroup Optional -EnableOpenSSH | Should Be $false
        ($script:appOrder -join ',') | Should Be 'XPFFZHVGQWWLHB,Reolink.Reolink,dotPDN.PaintDotNet,Zoom.Zoom,VideoLAN.VLC,ScooterSoftware.BeyondCompare.5,9NT1R1C2HH7J,OpenAI.ChatGPT,OpenWhisperSystems.Signal,OBSProject.OBSStudio,Adobe.Acrobat.Reader.64-bit,9NKSQGP7F2NH'
        Assert-MockCalled Install-JindaOpenSSH -Times 1 -Exactly -Scope It
        Assert-MockCalled Install-JindaYodeck -Times 0 -Exactly -Scope It
        Assert-MockCalled Install-JindaXibo -Times 0 -Exactly -Scope It
        Assert-MockCalled Install-JindaVSCodePowerShellExtension -Times 0 -Exactly -Scope It
    }

    It 'does not require or update WinGet when every app is skipped' {
        Mock Get-JindaSkippedApps { Get-JindaSoftwarePackages | ForEach-Object { $_.Id } }
        Install-JindaSoftware | Should Be $false
        $script:wingetCalls.Count | Should Be 0
        $script:wingetUpgradeCalls.Count | Should Be 0
        Assert-MockCalled Get-Command -Times 0 -Exactly -Scope It -ParameterFilter { $Name -eq 'winget.exe' }
        Assert-MockCalled Install-JindaYodeck -Times 0 -Exactly -Scope It
    }

    It 'stops before WinGet or any app when skip configuration cannot be read or validated' {
        Mock Get-JindaSkippedApps { throw 'Invalid skip configuration' }
        { Install-JindaSoftware } | Should Throw 'Invalid skip configuration'
        $script:wingetCalls.Count | Should Be 0
        $script:wingetUpgradeCalls.Count | Should Be 0
        Assert-MockCalled Install-JindaYodeck -Times 0 -Exactly -Scope It
    }

    It 'includes all twenty active WinGet packages once, excluding Discord and Teams, and Yodeck once in the same run' {
        Install-JindaSoftware -InstallPowerShell7 -InstallYodeck | Should Be $false
        $ids = @($script:wingetCalls | ForEach-Object { $_[2] })
        $expected = @('TeamViewer.TeamViewer','Microsoft.PowerShell','Google.Chrome','Microsoft.VisualStudioCode',
            'XPFFZHVGQWWLHB','Notepad++.Notepad++','Reolink.Reolink','dotPDN.PaintDotNet',
            'LastPass.LastPass','Git.Git','Zoom.Zoom','VideoLAN.VLC','voidtools.Everything','ScooterSoftware.BeyondCompare.5',
            '9NT1R1C2HH7J','OpenAI.ChatGPT','OpenWhisperSystems.Signal','OBSProject.OBSStudio','Adobe.Acrobat.Reader.64-bit','9NKSQGP7F2NH')
        @($ids | Select-Object -Unique).Count | Should Be 20
        ($ids -contains 'Discord.Discord') | Should Be $false
        ($ids -contains 'Microsoft.Teams') | Should Be $false
        ($ids -contains 'OpenAI.Codex') | Should Be $false
        foreach ($id in $expected) { ($ids -contains $id) | Should Be $true }
        Assert-MockCalled Install-JindaYodeck -Times 1 -Exactly -Scope It
    }

    It 'uses Store IDs and never forces unsupported scopes' {
        Install-JindaSoftware -InstallPowerShell7 | Out-Null
        foreach ($call in $script:wingetCalls) {
            $id = $call[2]
            if ($id -in @('XPFFZHVGQWWLHB', '9NT1R1C2HH7J', '9NKSQGP7F2NH')) {
                $call[[array]::IndexOf($call, '--source') + 1] | Should Be 'msstore'
            } else {
                $call[[array]::IndexOf($call, '--source') + 1] | Should Be 'winget'
            }
            if ($id -in @('XPFFZHVGQWWLHB', '9NT1R1C2HH7J', 'OpenAI.ChatGPT', '9NKSQGP7F2NH', 'Reolink.Reolink', 'LastPass.LastPass')) {
                ($call -contains '--scope') | Should Be $false
            } elseif ($id -in @('Microsoft.PowerShell', 'OpenWhisperSystems.Signal')) {
                $call[[array]::IndexOf($call, '--scope') + 1] | Should Be 'user'
            } else {
                $call[[array]::IndexOf($call, '--scope') + 1] | Should Be 'machine'
            }
            if ($id -eq 'ScooterSoftware.BeyondCompare.5') {
                $call[[array]::IndexOf($call, '--locale') + 1] | Should Be 'en'
            }
            if ($id -eq 'OpenAI.ChatGPT') {
                $call[[array]::IndexOf($call, '--installer-type') + 1] | Should Be 'msix'
            }
            if ($id -eq 'OBSProject.OBSStudio') {
                $call[[array]::IndexOf($call, '--installer-type') + 1] | Should Be 'nullsoft'
            }
        }
    }

    It 'installs WhatsApp last, after both explicitly selected players' {
        Install-JindaSoftware -InstallPowerShell7 -InstallYodeck -InstallXibo | Should Be $false
        ($script:appOrder | Select-Object -Last 3) -join ',' | Should Be 'Yodeck,Xibo,9NKSQGP7F2NH'
        $script:appOrder.Count | Should Be 22
    }

    It 'skips Store apps with sign-in errors and continues with other apps' {
        $script:wingetExitCodes[14] = -2147023584
        $script:wingetExitCodes[19] = -1978335114
        Install-JindaSoftware -InstallPowerShell7 -InstallYodeck -WarningVariable warnings | Should Be $false
        ($warnings -join ' ') | Should Match 'ChatGPT Classic:.*0x80070520'
        ($warnings -join ' ') | Should Match 'WhatsApp:.*0x8A150076'
        ($warnings -join ' ') | Should Match 'Apps skipped because a sign-in session was unavailable: ChatGPT Classic, WhatsApp\.'
        $script:wingetCalls.Count | Should Be 20
        Assert-MockCalled Install-JindaYodeck -Times 1 -Exactly -Scope It
    }

    It 'keeps a sign-in error fatal for an app outside the Store source' {
        $script:wingetExitCodes[15] = -2147023584
        { Install-JindaSoftware -InstallPowerShell7 } | Should Throw 'WinGet failed (exit code -2147023584 / 0x80070520)'
        $script:wingetCalls.Count | Should Be 16
    }

    It 'skips Codex desktop in session zero and still attempts the other apps' {
        $script:windowsSessionId = 0
        Install-JindaSoftware -InstallPowerShell7 -WarningVariable warnings | Should Be $false
        ($warnings -join ' ') | Should Match 'Codex desktop.*installation requires an interactive Windows session'
        ($script:appOrder -contains 'OpenAI.ChatGPT') | Should Be $false
        $script:wingetCalls.Count | Should Be 19
        $script:appOrder[-1] | Should Be '9NKSQGP7F2NH'
    }

    It 'keeps the MSIX deployment error fatal in an interactive session' {
        $script:wingetExitCodes[15] = -2147009255
        { Install-JindaSoftware -InstallPowerShell7 } | Should Throw 'WinGet failed (exit code -2147009255 / 0x80073D19)'
        $script:wingetCalls.Count | Should Be 16
    }

    It 'preserves a fatal WhatsApp error after every other app has been attempted' {
        $script:wingetExitCodes[19] = -1978335217
        { Install-JindaSoftware -InstallPowerShell7 -InstallYodeck } | Should Throw 'WhatsApp: WinGet failed'
        $script:wingetCalls.Count | Should Be 20
        ($script:appOrder | Select-Object -Last 10) -join ',' | Should Be 'VideoLAN.VLC,voidtools.Everything,ScooterSoftware.BeyondCompare.5,9NT1R1C2HH7J,OpenAI.ChatGPT,OpenWhisperSystems.Signal,OBSProject.OBSStudio,Adobe.Acrobat.Reader.64-bit,Yodeck,9NKSQGP7F2NH'
        Assert-MockCalled Install-JindaYodeck -Times 1 -Exactly -Scope It
    }

    It 'installs OpenSSH once through Windows features instead of WinGet' {
        Install-JindaSoftware -EnableOpenSSH | Should Be $false
        Assert-MockCalled Install-JindaOpenSSH -Times 1 -Exactly -Scope It
        (@($script:wingetCalls | ForEach-Object { $_[2] }) -contains 'Windows.OpenSSH') | Should Be $false
    }

    It 'skips OpenSSH setup when selected in skip-apps.conf' {
        Mock Get-JindaSkippedApps { @('Windows.OpenSSH') }
        Install-JindaSoftware -EnableOpenSSH | Should Be $false
        Assert-MockCalled Install-JindaOpenSSH -Times 0 -Exactly -Scope It
    }

    It 'propagates an OpenSSH restart requirement' {
        Mock Install-JindaOpenSSH { $true }
        Install-JindaSoftware -InstallPowerShell7 -EnableOpenSSH | Should Be $true
        $script:wingetCalls.Count | Should Be 20
    }

    It 'stops on an OpenSSH installation failure before the next app' {
        Mock Install-JindaOpenSSH { throw 'OpenSSH installation failed' }
        { Install-JindaSoftware -InstallPowerShell7 -EnableOpenSSH } | Should Throw 'OpenSSH installation failed'
        $script:wingetCalls.Count | Should Be 3
    }

    It 'leaves OpenSSH untouched unless explicitly enabled' {
        Install-JindaSoftware | Should Be $false
        Assert-MockCalled Install-JindaOpenSSH -Times 0 -Exactly -Scope It
        $script:wingetCalls.Count | Should Be 19
    }

    It 'installs only OpenSSH without requiring, updating or repairing WinGet when apps are skipped' {
        Mock Get-Command { throw 'WinGet must not be required for SSH-only setup' } -ParameterFilter { $Name -eq 'winget.exe' }
        Install-JindaSoftware -EnableOpenSSH -SkipApps | Should Be $false
        Assert-MockCalled Install-JindaOpenSSH -Times 1 -Exactly -Scope It
        Assert-MockCalled Install-JindaYodeck -Times 0 -Exactly -Scope It
        $script:wingetCalls.Count | Should Be 0
        $script:wingetUpgradeCalls.Count | Should Be 0
        Assert-MockCalled Invoke-WebRequest -Times 0 -Exactly -Scope It
    }

    It 'respects the skip file even when SSH is the only selected component' {
        Mock Get-JindaSkippedApps { @('Windows.OpenSSH') }
        Install-JindaSoftware -EnableOpenSSH -SkipApps -SshPublicKey 'ssh-ed25519 example-key' | Should Be $false
        Assert-MockCalled Install-JindaOpenSSH -Times 0 -Exactly -Scope It
        Assert-MockCalled Get-Command -Times 0 -Exactly -Scope It -ParameterFilter { $Name -eq 'winget.exe' }
    }

    It 'propagates a Yodeck restart requirement' {
        Mock Install-JindaYodeck { $true }
        Install-JindaSoftware -InstallYodeck | Should Be $true
    }

    It 'reports a Yodeck failure before attempting WhatsApp' {
        Mock Install-JindaYodeck { throw 'Yodeck: installation failed' }
        { Install-JindaSoftware -InstallPowerShell7 -InstallYodeck } | Should Throw 'Yodeck: installation failed'
        $script:wingetCalls.Count | Should Be 19
        (@($script:wingetCalls | ForEach-Object { $_[2] }) -contains '9NKSQGP7F2NH') | Should Be $false
    }

    It 'installs only Xibo without using WinGet or changing Yodeck' {
        Install-JindaSoftware -SkipApps -InstallXibo | Should Be $false
        Assert-MockCalled Install-JindaXibo -Times 1 -Exactly -Scope It
        Assert-MockCalled Install-JindaYodeck -Times 0 -Exactly -Scope It
        Assert-MockCalled Install-JindaOpenSSH -Times 0 -Exactly -Scope It
        Assert-MockCalled Get-Command -Times 0 -Exactly -Scope It -ParameterFilter { $Name -eq 'winget.exe' }
    }

}

Describe 'Complete installation preview' {
    It 'does not execute Yodeck side effects when the real combined flow receives WhatIf' {
        $script:wingetCalls = New-Object 'System.Collections.Generic.List[object]'
        Mock Get-Command { [pscustomobject]@{ Source = 'Invoke-JindaFakeWinget' } } -ParameterFilter { $Name -eq 'winget.exe' }
        Mock Invoke-WebRequest { throw 'Unexpected download in WhatIf' }
        Mock Start-Process { throw 'Unexpected installer in WhatIf' }
        Mock New-Item { throw 'Unexpected write in WhatIf' }
        Mock Get-WindowsCapability { throw 'Unexpected capability access in WhatIf' }
        Install-JindaSoftware -EnableOpenSSH -InstallYodeck -InstallXibo -WhatIf | Should Be $false
        Assert-MockCalled Invoke-WebRequest -Times 0 -Exactly -Scope It
        Assert-MockCalled Start-Process -Times 0 -Exactly -Scope It
        Assert-MockCalled New-Item -Times 0 -Exactly -Scope It
        Assert-MockCalled Get-WindowsCapability -Times 0 -Exactly -Scope It
        $script:wingetCalls.Count | Should Be 0
    }
}

# Run the installer entry-point statements with mocked work, never exit the test host.
$installerAst = [Management.Automation.Language.Parser]::ParseFile((Join-Path (Split-Path -Parent $PSScriptRoot) 'install-software.ps1'), [ref]$null, [ref]$null)
$installerTry = $installerAst.EndBlock.Statements[-1].Clauses[0].Item2.Statements[0]
$installerBody = ($installerTry.Body.Statements | Where-Object { $_ -isnot [Management.Automation.Language.ExitStatementAst] } | ForEach-Object { $_.Extent.Text }) -join "`n"
$script:installerEntry = [scriptblock]::Create($installerBody.Replace('$PSCommandPath', "'C:\Test Folder\install-software.ps1'"))

Describe 'Installer entry point preserves the OpenSSH choice' {
    BeforeEach {
        Mock Invoke-JindaManagedScript { & $Work }
        Mock Install-JindaSoftware { $false }
    }

    It 'forwards both opt-in and app-skip flags to runtime relaunch and installation' {
        $EnableOpenSSH = $true
        $SkipApps = $true
        $InstallPowerShell7 = $true
        $LanIPAddress = '192.168.50.40'
        & $script:installerEntry
        Assert-MockCalled Invoke-JindaManagedScript -Times 1 -Exactly -Scope It -ParameterFilter {
            ($ScriptArguments -join ' ') -eq '-EnableOpenSSH -SkipApps -InstallPowerShell7 -LanIPAddress 192.168.50.40'
        }
        Assert-MockCalled Install-JindaSoftware -Times 1 -Exactly -Scope It -ParameterFilter {
            $EnableOpenSSH -and $SkipApps -and $InstallPowerShell7 -and $LanIPAddress -eq '192.168.50.40'
        }
    }

    It 'keeps direct installation opt-out by default' {
        $EnableOpenSSH = $false
        $SkipApps = $false
        & $script:installerEntry
        Assert-MockCalled Invoke-JindaManagedScript -Times 1 -Exactly -Scope It -ParameterFilter { $ScriptArguments.Count -eq 0 }
        Assert-MockCalled Install-JindaSoftware -Times 1 -Exactly -Scope It -ParameterFilter { -not $EnableOpenSSH -and -not $SkipApps -and -not $InstallPowerShell7 -and $AppGroup -eq 'All' }
    }

    It 'keeps the app group through runtime relaunch and installation' {
        $AppGroup = 'Essential'
        & $script:installerEntry
        Assert-MockCalled Invoke-JindaManagedScript -Times 1 -Exactly -Scope It -ParameterFilter {
            ($ScriptArguments -join ' ') -eq '-AppGroup Essential'
        }
        Assert-MockCalled Install-JindaSoftware -Times 1 -Exactly -Scope It -ParameterFilter { $AppGroup -eq 'Essential' }
    }
}
