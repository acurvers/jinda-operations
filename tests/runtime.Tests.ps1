# Auteur: Alexander (eerste Git-commit), Codex (AI) (deze wijziging)
# Datum aanmaak: 2026-10-11
# Laatste wijziging: 2026-12-17
# Doel: De runtime en aanroepen van het Windows-configuratiescript controleren.
# AI-chatnaam: Onbekend
# AI-chatlink: Onbekend
# Wijzigingshistorie:
# 2026-12-17 - Test de opstartmelding voor ingebouwde PowerShell, LTS-MSI en Store/MSIX - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de zichtbare workernaam en het gekozen PowerShell-programma zonder parameterwaarden - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de beperkte WinRM-configuratie zonder algemene Windows-stappen - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-11-26 - Loggrootten voor dedicated pc's - Onderzoek PRD1-storingen - codex://threads/01a212db-2b23-7b41-af70-10f760bca0ee
$projectPath = Split-Path -Parent $PSScriptRoot
. (Join-Path $projectPath 'set-windows-english.ps1')

Describe 'PowerShell startup description' {
    It 'identifies built-in Windows PowerShell' {
        Get-JindaPowerShellRuntimeDescription -Version ([version]'5.1.26100.9711') -Path 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe' |
            Should Be 'Windows PowerShell 5.1.26100.9711 (built into Windows)'
    }

    It 'identifies LTS and registered MSI independently from Store/MSIX' {
        Mock Get-JindaPowerShellMsiPaths { 'C:\Program Files\PowerShell\7\pwsh.exe' }
        Get-JindaPowerShellRuntimeDescription -Version ([version]'7.6.11') -Path 'C:\Program Files\PowerShell\7\pwsh.exe' |
            Should Be 'PowerShell 7.6.11 (LTS, system-wide MSI)'
        Get-JindaPowerShellRuntimeDescription -Version ([version]'7.7.1') -Path 'C:\Program Files\WindowsApps\Microsoft.PowerShell_7.7.1.0_x64\pwsh.exe' |
            Should Be 'PowerShell 7.7.1 (non-LTS, Store/MSIX)'
        Get-JindaPowerShellRuntimeDescription -Version ([version]'7.6.11') -Path 'C:\Portable\pwsh.exe' |
            Should Be 'PowerShell 7.6.11 (LTS, installation type unknown)'
    }
}

Describe 'Administrator and runtime selection' {
    BeforeEach {
        Mock Get-JindaPowerShell { 'C:\Program Files\PowerShell\7\pwsh.exe' }
        Mock Get-JindaCurrentPowerShell { 'C:\Program Files\PowerShell\7\pwsh.exe' }
        Mock Test-JindaAdministrator { $true }
        Mock Invoke-JindaChildProcess { 0 }
        Mock New-Item {}
        Mock Start-Transcript {}
        Mock Stop-Transcript {}
        $script:workRan = $false
    }

    It 'requests UAC and forwards keyboard, runtime marker and restart exit code' {
        Mock Test-JindaAdministrator { $false }
        Mock Invoke-JindaChildProcess { 3010 }
        $result = Invoke-JindaManagedScript -ScriptPath 'C:\Test Folder\config.ps1' -ScriptArguments @('-Keyboard', 'USInternational') -Work { $script:workRan = $true; 0 }
        $result | Should Be 3010
        $script:workRan | Should Be $false
        Assert-MockCalled Invoke-JindaChildProcess -Times 1 -Exactly -Scope It -ParameterFilter {
            $Elevate -and $Executable -eq 'C:\Program Files\PowerShell\7\pwsh.exe' -and
            $ScriptPath -eq 'C:\Test Folder\config.ps1' -and
            $ScriptArguments -contains '-RuntimeReady' -and $ScriptArguments -contains 'USInternational'
        }
    }

    It 'switches an already elevated process to the selected runtime without UAC' {
        Mock Get-JindaCurrentPowerShell { 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe' }
        Invoke-JindaManagedScript -ScriptPath 'C:\install.ps1' -Work { $script:workRan = $true; 0 } | Should Be 0
        $script:workRan | Should Be $false
        Assert-MockCalled Invoke-JindaChildProcess -Times 1 -Exactly -Scope It -ParameterFilter { -not $Elevate }
    }

    It 'executes work once when runtime and administrator rights are already correct' {
        Invoke-JindaManagedScript -ScriptPath 'C:\install.ps1' -RuntimeReady -Work { $script:workRan = $true; 3010 } | Should Be 3010
        $script:workRan | Should Be $true
        Assert-MockCalled Invoke-JindaChildProcess -Times 0 -Exactly -Scope It
        Assert-MockCalled Start-Transcript -Times 1 -Exactly -Scope It
        Assert-MockCalled Stop-Transcript -Times 1 -Exactly -Scope It
    }

    It 'does not repeatedly request UAC if relaunch failed to acquire rights' {
        Mock Test-JindaAdministrator { $false }
        { Invoke-JindaManagedScript -ScriptPath 'C:\install.ps1' -RuntimeReady -Work { $script:workRan = $true; 0 } } | Should Throw 'required administrator privileges'
        $script:workRan | Should Be $false
        Assert-MockCalled Invoke-JindaChildProcess -Times 0 -Exactly -Scope It
    }

    It 'does not elevate, create logs or execute work for WhatIf' {
        Mock Test-JindaAdministrator { $false }
        Invoke-JindaManagedScript -ScriptPath 'C:\install.ps1' -WhatIf -Work { $script:workRan = $true; 0 } | Should Be 0
        $script:workRan | Should Be $false
        Assert-MockCalled Invoke-JindaChildProcess -Times 0 -Exactly -Scope It
        Assert-MockCalled New-Item -Times 0 -Exactly -Scope It
        Assert-MockCalled Get-JindaPowerShell -Times 0 -Exactly -Scope It
    }

    It 'turns a work failure into exit code one and closes the log' {
        Invoke-JindaManagedScript -ScriptPath 'C:\config.ps1' -Work { throw 'Simulated configuration failure' } | Should Be 1
        Assert-MockCalled Stop-Transcript -Times 1 -Exactly -Scope It
    }
}

Describe 'Runtime discovery and Windows language compatibility' {
    BeforeEach {
        Mock Get-JindaPowerShellCandidates {
            [pscustomobject]@{ Path = 'C:\PowerShell\old\pwsh.exe'; Version = [version]'7.4.1' }
            [pscustomobject]@{ Path = 'C:\PowerShell\latest\pwsh.exe'; Version = [version]'7.10.1' }
            [pscustomobject]@{ Path = 'C:\PowerShell\other\pwsh.exe'; Version = [version]'7.9.9' }
        }
        Mock Get-JindaWindowsPowerShell { 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe' }
        Mock Invoke-JindaChildProcess { 0 }
        Mock Set-JindaWindowsEnglish {}
        Mock Set-JindaLocalPasswordAgePolicy {}
        Mock Set-JindaEventLogSizes {}
        Mock Set-JindaBlankPasswordPolicy {}
        Mock Set-JindaBrowserBookmarks {}
        Mock Set-JindaChromeDownloadDirectory {}
        Mock Set-JindaStoreUpdates {}
        Mock Uninstall-JindaBundledApps { $false }
        Mock Get-LanRemoteAccessPlan { [pscustomobject]@{ Address='10.20.30.40'; Subnet='10.20.30.0/24' } }
        Mock Invoke-LanRemoteAccessSetup {}
    }

    It 'selects the highest installed version numerically rather than the first PATH entry' {
        Get-JindaPowerShell | Should Be 'C:\PowerShell\latest\pwsh.exe'
    }

    It 'falls back to Windows PowerShell when no suitable stable version is installed' {
        Mock Get-JindaPowerShellCandidates {}
        Get-JindaPowerShell | Should Be 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe'
    }

    It 'keeps the language worker on Windows PowerShell even when version 7 is installed' {
        Get-JindaPowerShell -WindowsPowerShell | Should Be 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe'
        Assert-MockCalled Get-JindaPowerShellCandidates -Times 0 -Exactly -Scope It
    }

    It 'runs native language commands locally in 5.1 or delegates from PowerShell 7 without UAC' {
        Invoke-JindaConfiguration -ScriptPath 'C:\config.ps1' -Keyboard USInternational | Should Be 0
        if ($PSVersionTable.PSEdition -eq 'Desktop') {
            Assert-MockCalled Set-JindaWindowsEnglish -Times 1 -Exactly -Scope It -ParameterFilter { $Keyboard -eq 'USInternational' }
            Assert-MockCalled Set-JindaLocalPasswordAgePolicy -Times 1 -Exactly -Scope It
            Assert-MockCalled Set-JindaEventLogSizes -Times 1 -Exactly -Scope It
            Assert-MockCalled Set-JindaBrowserBookmarks -Times 1 -Exactly -Scope It
            Assert-MockCalled Set-JindaStoreUpdates -Times 1 -Exactly -Scope It
            Assert-MockCalled Invoke-JindaChildProcess -Times 0 -Exactly -Scope It
        } else {
            Assert-MockCalled Set-JindaWindowsEnglish -Times 0 -Exactly -Scope It
            Assert-MockCalled Set-JindaLocalPasswordAgePolicy -Times 0 -Exactly -Scope It
            Assert-MockCalled Set-JindaBrowserBookmarks -Times 0 -Exactly -Scope It
            Assert-MockCalled Set-JindaStoreUpdates -Times 0 -Exactly -Scope It
            Assert-MockCalled Invoke-JindaChildProcess -Times 1 -Exactly -Scope It -ParameterFilter {
                -not $Elevate -and $Executable -like '*WindowsPowerShell*' -and
                $ScriptArguments -contains '-WindowsLanguageWorker' -and
                $ScriptArguments -contains '-RuntimeReady' -and $ScriptArguments -contains 'USInternational'
            }
        }
        Assert-MockCalled Get-LanRemoteAccessPlan -Times 0 -Exactly -Scope It
        Assert-MockCalled Invoke-LanRemoteAccessSetup -Times 0 -Exactly -Scope It
        Assert-MockCalled Uninstall-JindaBundledApps -Times 0 -Exactly -Scope It
        Assert-MockCalled Set-JindaChromeDownloadDirectory -Times 0 -Exactly -Scope It
    }

    It 'runs optional app removal in Windows PowerShell and preserves the restart code' {
        Mock Uninstall-JindaBundledApps { $true }
        Mock Invoke-JindaChildProcess { 3010 }
        Invoke-JindaConfiguration -ScriptPath 'C:\config.ps1' -Keyboard US -RemoveBundledApps | Should Be 3010
        if ($PSVersionTable.PSEdition -eq 'Desktop') {
            Assert-MockCalled Uninstall-JindaBundledApps -Times 1 -Exactly -Scope It
            Assert-MockCalled Set-JindaStoreUpdates -Times 1 -Exactly -Scope It
            Assert-MockCalled Invoke-JindaChildProcess -Times 0 -Exactly -Scope It
        } else {
            Assert-MockCalled Uninstall-JindaBundledApps -Times 0 -Exactly -Scope It
            Assert-MockCalled Invoke-JindaChildProcess -Times 1 -Exactly -Scope It -ParameterFilter {
                $NonInteractive -and $ScriptArguments -contains '-RemoveBundledApps'
            }
        }
    }

    It 'runs only the selected remote access configuration and skips the standard Windows changes' {
        Invoke-JindaConfiguration -ScriptPath 'C:\config.ps1' -Keyboard US -EnableWinRM -LanIPAddress '192.168.52.42' -SelectedStepsOnly | Should Be 0
        if ($PSVersionTable.PSEdition -eq 'Desktop') {
            Assert-MockCalled Get-LanRemoteAccessPlan -Times 1 -Exactly -Scope It -ParameterFilter { $EnableWinRM -and -not $EnableRemoteDesktop -and $SkipPing }
            Assert-MockCalled Invoke-LanRemoteAccessSetup -Times 1 -Exactly -Scope It
        } else {
            Assert-MockCalled Invoke-JindaChildProcess -Times 1 -Exactly -Scope It -ParameterFilter {
                $ScriptArguments -contains '-SelectedStepsOnly' -and $ScriptArguments -contains '-EnableWinRM'
            }
        }
        Assert-MockCalled Set-JindaWindowsEnglish -Times 0 -Exactly -Scope It
        Assert-MockCalled Set-JindaLocalPasswordAgePolicy -Times 0 -Exactly -Scope It
        Assert-MockCalled Set-JindaEventLogSizes -Times 0 -Exactly -Scope It
        Assert-MockCalled Set-JindaBlankPasswordPolicy -Times 0 -Exactly -Scope It
        Assert-MockCalled Set-JindaBrowserBookmarks -Times 0 -Exactly -Scope It
        Assert-MockCalled Set-JindaStoreUpdates -Times 0 -Exactly -Scope It
    }

    It 'preserves remote choices when delegating to the noninteractive Windows worker' {
        Invoke-JindaConfiguration -ScriptPath 'C:\config.ps1' -Keyboard US -EnableRemoteDesktop -EnableWinRM -LanIPAddress '10.20.30.40' | Should Be 0
        if ($PSVersionTable.PSEdition -eq 'Desktop') {
            Assert-MockCalled Get-LanRemoteAccessPlan -Times 1 -Exactly -Scope It -ParameterFilter { $EnableRemoteDesktop -and $EnableWinRM -and $Address -eq '10.20.30.40' }
            Assert-MockCalled Invoke-LanRemoteAccessSetup -Times 1 -Exactly -Scope It
        } else {
            Assert-MockCalled Invoke-JindaChildProcess -Times 1 -Exactly -Scope It -ParameterFilter {
                $NonInteractive -and -not $Elevate -and $ScriptArguments -contains '-EnableRemoteDesktop' -and
                $ScriptArguments -contains '-EnableWinRM' -and $ScriptArguments -contains '10.20.30.40'
            }
        }
    }

    It 'applies or forwards the selected Chrome download policy' {
        Invoke-JindaConfiguration -ScriptPath 'C:\config.ps1' -Keyboard US -LockChromeDownloads | Should Be 0
        if ($PSVersionTable.PSEdition -eq 'Desktop') {
            Assert-MockCalled Set-JindaChromeDownloadDirectory -Times 1 -Exactly -Scope It
        } else {
            Assert-MockCalled Invoke-JindaChildProcess -Times 1 -Exactly -Scope It -ParameterFilter {
                $NonInteractive -and $ScriptArguments -contains '-LockChromeDownloads'
            }
        }
    }
}

Describe 'Starting an elevated child safely' {
    BeforeEach {
        Mock Start-Process { [pscustomobject]@{ ExitCode = 3010 } }
    }

    It 'quotes paths with spaces, waits for UAC completion and preserves the exit code' {
        $result = Invoke-JindaChildProcess -Executable 'C:\Program Files\PowerShell\7\pwsh.exe' -ScriptPath "C:\Test Folder\Alex's config.ps1" -ScriptArguments @('-Keyboard', 'USInternational', '-RuntimeReady') -Elevate
        $result | Should Be 3010
        Assert-MockCalled Start-Process -Times 1 -Exactly -Scope It -ParameterFilter {
            $Verb -eq 'RunAs' -and $Wait -and $PassThru -and
            $ArgumentList -like '*"C:\Test Folder\Alex''s config.ps1"*' -and
            $ArgumentList -like '*"-Keyboard" "USInternational" "-RuntimeReady"*'
        }
    }

    It 'places NonInteractive before File so it is a host option' {
        Invoke-JindaChildProcess -Executable 'C:\pwsh.exe' -ScriptPath 'C:\config.ps1' -Elevate -NonInteractive | Should Be 3010
        Assert-MockCalled Start-Process -Times 1 -Exactly -Scope It -ParameterFilter { $ArgumentList -like '*"-NonInteractive" "-File" "C:\config.ps1"*' }
    }

    It 'prints the script, executable and launch mode without logging parameter values' {
        Mock Write-Host {}
        Invoke-JindaChildProcess -Executable 'C:\pwsh.exe' -ScriptPath 'C:\init.ps1' -ScriptArguments @('-SetupPlan', 'private-plan') -Elevate | Should Be 3010
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter {
            $Object -eq '[START] Launch init.ps1 using "C:\pwsh.exe" (administrator via UAC)'
        }
        Assert-MockCalled Write-Host -Times 0 -Exactly -Scope It -ParameterFilter { $Object -like '*private-plan*' }
    }

    It 'reports rejected UAC and never starts a second process' {
        Mock Start-Process { throw 'The operation was canceled by the user' }
        { Invoke-JindaChildProcess -Executable 'C:\pwsh.exe' -ScriptPath 'C:\config.ps1' -Elevate } | Should Throw 'Accept the Windows UAC prompt'
        Assert-MockCalled Start-Process -Times 1 -Exactly -Scope It
    }

    It 'keeps runtime selection and reporting identical across the three self-contained entry scripts' {
        $pattern = '(?s)# BEGIN shared runtime.*?# END shared runtime\.'
        $install = [regex]::Match([IO.File]::ReadAllText((Join-Path $projectPath 'install-software.ps1')), $pattern).Value
        $config = [regex]::Match([IO.File]::ReadAllText((Join-Path $projectPath 'set-windows-english.ps1')), $pattern).Value
        $init = [regex]::Match([IO.File]::ReadAllText((Join-Path $projectPath 'init.ps1')), $pattern).Value
        $selection = '(?s)^.*?(?=function Invoke-JindaChildProcess \{)'
        $sharedSelection = [regex]::Match($install, $selection).Value
        $sharedSelection.Length | Should BeGreaterThan 100
        $install | Should Be $config
        [regex]::Match($init, $selection).Value | Should Be $sharedSelection
    }
}
