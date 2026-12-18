# Auteur: Alexander (eerste Git-commit), Codex (AI) (deze wijziging)
# Datum aanmaak: 2026-11-04
# Laatste wijziging: 2026-12-18
# Doel: Opties en prompts voor de Windows-installatie testen.
# AI-chatnaam: Onbekend
# AI-chatlink: Onbekend
# Wijzigingshistorie:
# 2026-12-18 - Test de touch-plan-pc-keuze en exclusieve uitvoering - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Test de standaardkeuze en uitsluitende setup van de salonagenda - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Test de geïnstalleerde PowerShell 7-versie in de prompt vanuit Windows PowerShell - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Controleer de PowerShell LTS- en MSI-aanduidingen op de installatieregel - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Controleer de huidige PowerShell-versie op de installatieregel - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Test de keuze voor Remote Computer ID vóór UAC - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de aparte PowerShell Store-verwijderkeuze en de MSI-afhankelijkheid - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de standaardkeuze en uitsluitende energiestap voor netstroom - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de WinRM-afhankelijkheid op de LTS-MSI zonder WinGet - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Controleer dat DS218-voorbereiding losstaat van de setupkeuzes - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Controleer dat de setupkeuzes geen uploadwachtwoord vragen - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de O-keuzes, gewiste selecties en de projectiesubkeuzes - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Verwijder Discord in de oorspronkelijke gebruikerssessie - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-15 - Test de onafhankelijke PowerShell 7-keuze en standaardwaarde - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-09 - Test de keuze voor het sluiten van VS Code - Controleer SSH- en WinRM-toegang - codex://threads/01a259e7-82e1-74e1-9e92-ee564da4390d
. (Join-Path (Split-Path -Parent $PSScriptRoot) 'init.ps1')

Describe 'Optional Windows Hello PIN enrollment' {
    BeforeEach {
        $script:pinSetupAnswer = ''
        Mock Test-JindaDesktopSession { $true }
        Mock Get-JindaWindowsHelloAvailability { 'NotConfiguredForUser' }
        Mock Read-Host {
            if ($Prompt -like 'Set up a Windows Hello PIN*') { $script:pinSetupAnswer }
        }
        Mock Start-Process {}
    }

    It 'opens the Windows enrollment dialog after a Yes answer' {
        $script:pinSetupAnswer = 'y'
        Invoke-JindaWindowsHelloPinSetup | Should Be 'Settings opened'
        Assert-MockCalled Read-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Prompt -match '\[y/N\]$' }
        Assert-MockCalled Start-Process -Times 1 -Exactly -Scope It -ParameterFilter {
            $FilePath -eq 'ms-settings:signinoptions-launchpinenrollment'
        }
    }

    It 'defaults to No when the user presses Enter' {
        Invoke-JindaWindowsHelloPinSetup | Should Be 'Skipped'
        Assert-MockCalled Read-Host -Times 1 -Exactly -Scope It
        Assert-MockCalled Start-Process -Times 0 -Exactly -Scope It
    }

    It 'skips a user who has already set up Windows Hello even when Yes is selected' {
        Mock Get-JindaWindowsHelloAvailability { 'Available' }
        Invoke-JindaWindowsHelloPinSetup -Choice Yes | Should Be 'Already available'
        Assert-MockCalled Read-Host -Times 0 -Exactly -Scope It
        Assert-MockCalled Start-Process -Times 0 -Exactly -Scope It
    }

    It 'skips a session without the original interactive desktop user' {
        Mock Test-JindaDesktopSession { $false }
        Invoke-JindaWindowsHelloPinSetup | Should Be 'No desktop session'
        Assert-MockCalled Get-JindaWindowsHelloAvailability -Times 0 -Exactly -Scope It
        Assert-MockCalled Read-Host -Times 0 -Exactly -Scope It
        Assert-MockCalled Start-Process -Times 0 -Exactly -Scope It
    }

    It 'reports an unavailable Windows Hello check without opening Settings' {
        Mock Get-JindaWindowsHelloAvailability { 'DisabledByPolicy' }
        Invoke-JindaWindowsHelloPinSetup -WarningVariable warnings | Should Be 'Unavailable'
        ($warnings -join ' ') | Should Match 'DisabledByPolicy'
        Assert-MockCalled Start-Process -Times 0 -Exactly -Scope It
    }

    It 'skips the checks and dialog in WhatIf mode' {
        Invoke-JindaWindowsHelloPinSetup -WhatIf
        Assert-MockCalled Test-JindaDesktopSession -Times 0 -Exactly -Scope It
        Assert-MockCalled Start-Process -Times 0 -Exactly -Scope It
    }
}

Describe 'Choices are collected once before unattended setup' {
    BeforeEach {
        $script:answers = New-Object 'System.Collections.Generic.Queue[string]'
        $script:prompts = New-Object 'System.Collections.Generic.List[string]'
        Mock Read-Host { $script:prompts.Add($Prompt); $script:answers.Dequeue() }
        Mock Test-JindaDiscordInstalled { $false }
        Mock Test-JindaDesktopSession { $true }
        Mock Select-JindaLanAddress {
            [pscustomobject]@{ IPAddress = '10.20.30.40'; InterfaceAlias = 'Ethernet'; PrefixLength = 24 }
        }
    }

    It 'defaults to essential apps only and skips the individual player questions' {
        foreach ($answer in @('', '', '', '', '', '', '', '', '', '', '', '', '', '')) { $script:answers.Enqueue($answer) }
        Mock Get-JindaPowerShellCandidates {
            [pscustomobject]@{ Version = [version]'7.6.11'; Path = 'C:\Program Files\PowerShell\7\pwsh.exe' }
            [pscustomobject]@{ Version = [version]'7.7.1'; Path = 'C:\Program Files\WindowsApps\Microsoft.PowerShell_7.7.1.0_x64\pwsh.exe' }
        }
        $options = Get-JindaSetupOptions
        $options.InstallEssentialApps | Should Be $true
        $options.CloseVSCodeForUpdate | Should Be $true
        $options.InstallOptionalApps | Should Be $false
        $options.InstallPowerShell7 | Should Be $false
        $options.InstallYodeck | Should Be $false
        $options.InstallXibo | Should Be $false
        $options.InstallClamAV | Should Be $false
        $options.RemoteDesktop | Should Be $false
        $options.PowerShellRemoting | Should Be $false
        $options.OpenSSH | Should Be $false
        $options.RemoveBundledApps | Should Be $false
        $options.RemoveDiscord | Should Be $false
        $options.LockChromeDownloads | Should Be $true
        $options.CheckWindowsUpdates | Should Be $false
        $options.KeepPcOnline | Should Be $false
        $options.RemoveStorePowerShell7 | Should Be $false
        $script:prompts.Count | Should Be 14
        $script:prompts[0] | Should Be 'Install essential apps (TeamViewer, VS Code, Everything, Notepad++, Chrome, LastPass and Git Bash)? [Y/n/o]'
        $script:prompts[1] | Should Be 'Stop VS Code if needed for update? [Y/n/o]'
        $script:prompts[2] | Should Be 'Install optional apps? [y/N/o]'
        $script:prompts[3] | Should Be 'Install or update PowerShell 7? [PowerShell 7.7.1 (non-LTS, Store/MSIX)] [y/N/o]'
        $script:prompts[4] | Should Be 'Install projection players? [y/N/o]'
        $script:prompts[5] | Should Be 'Install ClamAV for on-demand scans? [y/N/o]'
        $script:prompts[6] | Should Be 'Enable Remote Desktop (RDP) on the LAN? [y/N/o]'
        $script:prompts[7] | Should Be 'Enable PowerShell remoting (WinRM) on the LAN? [y/N/o]'
        $script:prompts[8] | Should Be 'Install OpenSSH for the selected LAN and authorize the salon SSH key for local users? [y/N/o]'
        $script:prompts[9] | Should Be 'Uninstall unwanted apps? [y/N/o]'
        $script:prompts[10] | Should Be 'Restrict Chrome downloads to the Downloads folder? [Y/n/o]'
        $script:prompts[11] | Should Be 'Check for Windows updates? [y/N/o]'
        $script:prompts[12] | Should Be 'Keep the PC awake on AC power? [y/N/o]'
        $script:prompts[13] | Should Be 'Remove the PowerShell 7 Store app for all users after verifying the system-wide 7.6 LTS MSI? [y/N/o]'
        Assert-MockCalled Select-JindaLanAddress -Times 0 -Exactly -Scope It
    }

    It 'offers Discord removal only when installed and defaults to No' -TestCases @(
        @{ Answer = ''; Expected = $false }
        @{ Answer = 'y'; Expected = $true }
    ) {
        param($Answer, $Expected)
        Mock Test-JindaDiscordInstalled { $true }
        $script:answers.Enqueue($Answer)
        $options = Get-JindaSetupOptions -InstallPowerShell7 No -InstallClamAV No -InstallApps No -InstallProjectionPlayers No -RemoteDesktop No -PowerShellRemoting No -OpenSSH No -RemoveBundledApps No -LockChromeDownloads No -CheckWindowsUpdates No -KeepPcOnline No -RemoveStorePowerShell7 No
        $options.RemoveDiscord | Should Be $Expected
        $script:prompts.Count | Should Be 1
        $script:prompts[0] | Should Be 'Uninstall Discord? [y/N/o]'
    }

    It 'accepts independent yes/no choices and selects the LAN before returning' {
        foreach ($answer in @('n', 'y', 'y', 'n', 'y', 'y', 'n', 'y', 'y', 'n', 'y', 'y', 'n')) { $script:answers.Enqueue($answer) }
        $options = Get-JindaSetupOptions
        $options.InstallEssentialApps | Should Be $false
        $options.InstallOptionalApps | Should Be $true
        $options.InstallPowerShell7 | Should Be $true
        $options.InstallClamAV | Should Be $true
        $options.RemoteDesktop | Should Be $true
        $options.PowerShellRemoting | Should Be $false
        $options.LanIPAddress | Should Be '10.20.30.40'
        $options.LanInterfaceAlias | Should Be 'Ethernet'
        $options.LanPrefixLength | Should Be 24
        $options.OpenSSH | Should Be $true
        $options.RemoveBundledApps | Should Be $true
        $options.LockChromeDownloads | Should Be $false
        $options.CheckWindowsUpdates | Should Be $true
        $options.KeepPcOnline | Should Be $true
        Assert-MockCalled Select-JindaLanAddress -Times 1 -Exactly -Scope It
    }

    It 'clears apps and remote access choices when only the AC power settings are requested' {
        $script:answers.Enqueue('o')
        $options = Get-JindaSetupOptions -InstallApps Yes -CloseVSCodeForUpdate No -InstallPowerShell7 No -InstallClamAV No -InstallProjectionPlayers No -RemoteDesktop Yes -PowerShellRemoting Yes -OpenSSH Yes -RemoveBundledApps No -LockChromeDownloads Yes -CheckWindowsUpdates Yes
        $options.OnlyStep | Should Be 'KeepPcOnline'
        ($options.PSObject.Properties | Where-Object { $_.Value -is [bool] -and $_.Value }).Name | Should Be 'KeepPcOnline'
        $script:prompts.Count | Should Be 1
        Assert-MockCalled Select-JindaLanAddress -Times 0 -Exactly -Scope It
    }

    It 'clears previous selections for Store removal only' {
        $script:answers.Enqueue('o')
        $options = Get-JindaSetupOptions -InstallApps Yes -CloseVSCodeForUpdate No -InstallPowerShell7 Yes -InstallClamAV No -InstallProjectionPlayers No -RemoteDesktop Yes -PowerShellRemoting Yes -OpenSSH Yes -RemoveBundledApps No -LockChromeDownloads Yes -CheckWindowsUpdates Yes -KeepPcOnline No
        $options.OnlyStep | Should Be 'RemoveStorePowerShell7'
        ($options.PSObject.Properties | Where-Object { $_.Value -is [bool] -and $_.Value }).Name | Should Be 'RemoveStorePowerShell7'
        Assert-MockCalled Select-JindaLanAddress -Times 0 -Exactly -Scope It
    }

    It 'offers two independent player choices even when both regular app groups are declined' {
        foreach ($answer in @('y', '', 'y')) { $script:answers.Enqueue($answer) }
        $options = Get-JindaSetupOptions -InstallPowerShell7 No -InstallClamAV No -InstallApps No -RemoteDesktop No -PowerShellRemoting No -OpenSSH No -RemoveBundledApps No -LockChromeDownloads No -CheckWindowsUpdates No -KeepPcOnline No -RemoveStorePowerShell7 No
        $options.InstallYodeck | Should Be $false
        $options.InstallXibo | Should Be $true
        ($script:prompts -join ', ') | Should Be 'Install projection players? [y/N/o], Install Yodeck Player? [y/N/o], Install Xibo Player? [y/N/o]'
    }

    It 'reprompts invalid answers and accepts Dutch yes' {
        foreach ($answer in @('maybe', ' JA ')) { $script:answers.Enqueue($answer) }
        Read-JindaYesNo -Prompt 'Test' | Should Be $true
        $script:prompts.Count | Should Be 2
    }

    It 'clears earlier approvals, explicit choices and later defaults when O is selected' {
        foreach ($answer in @('y', 'y', 'o')) { $script:answers.Enqueue($answer) }
        $options = Get-JindaSetupOptions -InstallPowerShell7 Yes -OpenSSH Yes
        $options.OnlyStep | Should Be 'InstallOptionalApps'
        $options.InstallOptionalApps | Should Be $true
        $options.InstallEssentialApps | Should Be $false
        $options.CloseVSCodeForUpdate | Should Be $false
        $options.InstallPowerShell7 | Should Be $false
        $options.OpenSSH | Should Be $false
        $options.LockChromeDownloads | Should Be $false
        $script:prompts.Count | Should Be 3
        Assert-MockCalled Select-JindaLanAddress -Times 0 -Exactly -Scope It
    }

    It 'clears the earlier user privacy choice when O is picked later without prompting for an upload credential' {
        Mock Test-JindaInteractiveConsole { $true }
        Mock Get-JindaUploadCredential { throw 'The setup options must not read or ask for a credential' }
        Mock Get-JindaWindowsHelloAvailability { 'Available' }
        foreach ($answer in @('y', 'n', 'n', 'o')) { $script:answers.Enqueue($answer) }
        $options = Get-JindaSetupOptions -IncludeStartup
        $options.OnlyStep | Should Be 'InstallPowerShell7'
        $options.InstallPowerShell7 | Should Be $true
        $options.DisableRecommendationsAndOffers | Should Be $false
        ($options.PSObject.Properties.Name -contains 'InstallTailscale') | Should Be $false
        $options.OpenWin11Debloat | Should Be $false
        $script:prompts.Count | Should Be 4
        Assert-MockCalled Get-JindaUploadCredential -Times 0 -Exactly -Scope It
    }

    It 'offers Remote Computer ID with No by default and supports running it alone' -TestCases @(
        @{Answer=''; Selected=$false; OnlyStep=''}
        @{Answer='o'; Selected=$true; OnlyStep='InstallRemoteComputerId'}
    ) {
        param($Answer, $Selected, $OnlyStep)
        Mock Test-JindaDesktopSession { $false }
        $script:answers.Enqueue($Answer)
        $options = Get-JindaSetupOptions -IncludeStartup -DisableRecommendationsAndOffers Yes -InstallApps No -InstallPowerShell7 No -InstallProjectionPlayers No -InstallClamAV No -RemoteDesktop No -PowerShellRemoting No -OpenSSH No -RemoveBundledApps No -RemoveDiscord No -LockChromeDownloads No -CheckWindowsUpdates No -KeepPcOnline No -RemoveStorePowerShell7 No -ConfigureSalonCalendar No -ConfigureTouchPlanPc No
        $options.InstallRemoteComputerId | Should Be $Selected
        $options.OnlyStep | Should Be $OnlyStep
        $options.DisableRecommendationsAndOffers | Should Be (-not $Selected)
        $script:prompts[0] | Should Match 'start Remote Computer ID at sign-in for this Windows account\? \[y/N/o\]$'
    }

    It 'offers the salon calendar with No by default and supports running it alone' -TestCases @(
        @{Answer=''; Selected=$false; OnlyStep=''}
        @{Answer='o'; Selected=$true; OnlyStep='ConfigureSalonCalendar'}
    ) {
        param($Answer, $Selected, $OnlyStep)
        Mock Test-JindaDesktopSession { $false }
        $script:answers.Enqueue($Answer)
        $options = Get-JindaSetupOptions -IncludeStartup -DisableRecommendationsAndOffers Yes -InstallApps No -InstallPowerShell7 No -InstallProjectionPlayers No -InstallClamAV No -RemoteDesktop No -PowerShellRemoting No -OpenSSH No -RemoveBundledApps No -RemoveDiscord No -LockChromeDownloads No -CheckWindowsUpdates No -KeepPcOnline No -RemoveStorePowerShell7 No -InstallRemoteComputerId No -ConfigureTouchPlanPc No
        $options.ConfigureSalonCalendar | Should Be $Selected
        $options.OnlyStep | Should Be $OnlyStep
        $options.DisableRecommendationsAndOffers | Should Be (-not $Selected)
        $script:prompts[0] | Should Match 'open the Jinda calendar in Chrome\? \[y/N/o\]$'
    }

    It 'offers the touch plan PC choice with No as the default' {
        Mock Test-JindaDesktopSession { $false }
        $script:answers.Enqueue('')
        $options = Get-JindaSetupOptions -IncludeStartup -DisableRecommendationsAndOffers Yes -InstallApps No -InstallPowerShell7 No -InstallProjectionPlayers No -InstallClamAV No -RemoteDesktop No -PowerShellRemoting No -OpenSSH No -RemoveBundledApps No -RemoveDiscord No -LockChromeDownloads No -CheckWindowsUpdates No -KeepPcOnline No -RemoveStorePowerShell7 No -InstallRemoteComputerId No -ConfigureSalonCalendar No
        $options.ConfigureTouchPlanPc | Should Be $false
        $script:prompts[0] | Should Be 'Configure as touch plan PC? [y/N/o]'
    }

    It 'selects only the touch plan PC without any interactive prompts' {
        $options = Get-JindaSetupOptions -IncludeStartup -ConfigureTouchPlanPc Only -InstallApps Yes -OpenSSH Yes
        $options.OnlyStep | Should Be 'ConfigureTouchPlanPc'
        $options.ConfigureTouchPlanPc | Should Be $true
        $options.OpenSSH | Should Be $false
        $options.InstallEssentialApps | Should Be $false
        $script:prompts.Count | Should Be 0
    }

    It 'asks only which player to install after O at the projection group' {
        foreach ($answer in @('o', 'y', 'n')) { $script:answers.Enqueue($answer) }
        $options = Get-JindaSetupOptions -InstallApps No -InstallPowerShell7 No
        $options.OnlyStep | Should Be 'InstallProjectionPlayers'
        $options.InstallYodeck | Should Be $true
        $options.InstallXibo | Should Be $false
        $options.LockChromeDownloads | Should Be $false
        ($script:prompts -join ', ') | Should Be 'Install projection players? [y/N/o], Install Yodeck Player? [y/N/o], Install Xibo Player? [y/N/o]'
    }

    It 'narrows a projection group to Xibo when O follows a Yes for Yodeck' {
        foreach ($answer in @('y', 'o')) { $script:answers.Enqueue($answer) }
        $options = Get-JindaSetupOptions -InstallApps No -InstallPowerShell7 No -InstallProjectionPlayers Yes
        $options.OnlyStep | Should Be 'InstallXibo'
        $options.InstallYodeck | Should Be $false
        $options.InstallXibo | Should Be $true
        $script:prompts.Count | Should Be 2
    }

    It 'selects the LAN when SSH is the only remote access option' {
        $options = Get-JindaSetupOptions -InstallPowerShell7 No -InstallClamAV No -InstallApps No -InstallProjectionPlayers No -RemoteDesktop No -PowerShellRemoting No -OpenSSH Yes -RemoveBundledApps No -LockChromeDownloads No -CheckWindowsUpdates No -KeepPcOnline No -RemoveStorePowerShell7 No
        $options.LanIPAddress | Should Be '10.20.30.40'
        Assert-MockCalled Select-JindaLanAddress -Times 1 -Exactly -Scope It
    }

    It 'uses explicit parameter choices without prompts' {
        $options = Get-JindaSetupOptions -InstallPowerShell7 Yes -InstallClamAV Yes -InstallEssentialApps No -InstallOptionalApps Yes -InstallProjectionPlayers Yes -InstallYodeck Yes -InstallXibo No -RemoteDesktop No -PowerShellRemoting Yes -OpenSSH Yes -RemoveBundledApps Yes -LockChromeDownloads Yes -CheckWindowsUpdates Yes -KeepPcOnline No -RemoveStorePowerShell7 No -LanIPAddress '10.20.30.40'
        $options.InstallEssentialApps | Should Be $false
        $options.InstallOptionalApps | Should Be $true
        $options.InstallYodeck | Should Be $true
        $options.InstallXibo | Should Be $false
        $options.RemoteDesktop | Should Be $false
        $options.PowerShellRemoting | Should Be $true
        $options.OpenSSH | Should Be $true
        $options.RemoveBundledApps | Should Be $true
        $options.LockChromeDownloads | Should Be $true
        $options.CheckWindowsUpdates | Should Be $true
        Assert-MockCalled Read-Host -Times 0 -Exactly -Scope It
        Assert-MockCalled Select-JindaLanAddress -Times 1 -Exactly -Scope It -ParameterFilter { $Address -eq '10.20.30.40' }
    }

    It 'uses the legacy app choice for both groups unless a group is explicitly set' {
        Mock Test-JindaDesktopSession { $false }
        $options = Get-JindaSetupOptions -InstallPowerShell7 No -InstallClamAV No -InstallApps Yes -InstallProjectionPlayers No -RemoteDesktop No -PowerShellRemoting No -OpenSSH No -RemoveBundledApps No -LockChromeDownloads No -CheckWindowsUpdates No -KeepPcOnline No -RemoveStorePowerShell7 No
        $options.InstallEssentialApps | Should Be $true
        $options.CloseVSCodeForUpdate | Should Be $false
        $options.InstallOptionalApps | Should Be $true
        $options = Get-JindaSetupOptions -InstallPowerShell7 No -InstallClamAV No -InstallApps No -InstallEssentialApps Yes -InstallProjectionPlayers No -RemoteDesktop No -PowerShellRemoting No -OpenSSH No -RemoveBundledApps No -LockChromeDownloads No -CheckWindowsUpdates No -KeepPcOnline No -RemoveStorePowerShell7 No
        $options.InstallEssentialApps | Should Be $true
        $options.InstallOptionalApps | Should Be $false
        Assert-MockCalled Read-Host -Times 0 -Exactly -Scope It
    }
}

Describe 'Dependencies for an exclusive setup step' {
    BeforeEach {
        Mock Test-JindaInteractiveConsole { $true }
        Mock Test-JindaSystemPowerShell7 { $false }
        Mock Test-JindaWinGetRegistrationNeeded { $true }
        Mock Write-Warning {}
        $script:plan = [pscustomobject]@{ OnlyStep = 'PowerShellRemoting'; PowerShellRemoting = $true; InstallEssentialApps = $false }
    }

    It 'offers the missing system-wide LTS MSI without requiring WinGet for WinRM' {
        Mock Read-Host { 'y' }
        Resolve-JindaSetupDependencies -Options $script:plan -AllowOnly
        $script:plan.InstallWinRMPowerShell7 | Should Be $true
        $script:plan.RegisterWinGet | Should Be $false
        $script:plan.InstallEssentialApps | Should Be $false
        Assert-MockCalled Read-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Prompt -eq 'Install the system-wide PowerShell 7.6 LTS MSI required for WinRM? [y/N]' }
        Assert-MockCalled Test-JindaWinGetRegistrationNeeded -Times 0 -Exactly -Scope It
    }

    It 'skips WinRM and avoids asking about WinGet after its MSI is declined' {
        Mock Read-Host { 'n' }
        Resolve-JindaSetupDependencies -Options $script:plan -AllowOnly
        $script:plan.PowerShellRemoting | Should Be $false
        $script:plan.InstallWinRMPowerShell7 | Should Be $false
        Assert-MockCalled Read-Host -Times 1 -Exactly -Scope It
        Assert-MockCalled Test-JindaWinGetRegistrationNeeded -Times 0 -Exactly -Scope It
    }

    It 'offers only the LTS prerequisite for an exclusive Store removal' {
        $plan = [pscustomobject]@{ OnlyStep = 'RemoveStorePowerShell7'; RemoveStorePowerShell7 = $true }
        Mock Read-Host { 'y' }
        Resolve-JindaSetupDependencies -Options $plan -AllowOnly
        $plan.InstallWinRMPowerShell7 | Should Be $true
        $plan.RemoveStorePowerShell7 | Should Be $true
        Assert-MockCalled Read-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Prompt -eq 'Install the system-wide PowerShell 7.6 LTS MSI required for Store app removal? [y/N]' }
        Assert-MockCalled Test-JindaWinGetRegistrationNeeded -Times 0 -Exactly -Scope It
    }

    It 'accepts O at dependency prompts in a non-exclusive plan' {
        $script:plan.OnlyStep = ''
        $script:plan.InstallEssentialApps = $true
        Mock Test-JindaWinGetRegistrationNeeded { $false }
        Mock Read-Host { 'o' }
        Resolve-JindaSetupDependencies -Options $script:plan -AllowOnly
        $script:plan.OnlyStep | Should Be 'InstallWinRMPowerShell7'
        $script:plan.InstallWinRMPowerShell7 | Should Be $true
        $script:plan.PowerShellRemoting | Should Be $false
        $script:plan.InstallEssentialApps | Should Be $false
    }
}

Describe 'LAN selection at startup' {
    BeforeEach {
        $script:addresses = @(
            [pscustomobject]@{ IPAddress='10.20.30.40'; PrefixLength=24; InterfaceAlias='Ethernet'; InterfaceIndex=7; AddressState='Preferred' }
        )
        Mock Get-NetIPAddress { $script:addresses }
        Mock Read-Host { '2' }
    }

    It 'selects the only active address without another question' {
        (Select-JindaLanAddress).IPAddress | Should Be '10.20.30.40'
        Assert-MockCalled Read-Host -Times 0 -Exactly -Scope It
    }

    It 'asks which interface when multiple addresses are active' {
        $script:addresses += [pscustomobject]@{ IPAddress='10.40.50.60'; PrefixLength=24; InterfaceAlias='Wi-Fi'; InterfaceIndex=9; AddressState='Preferred' }
        $selected = Select-JindaLanAddress
        $selected.IPAddress | Should Be '10.40.50.60'
        $selected.InterfaceAlias | Should Be 'Wi-Fi'
        Assert-MockCalled Read-Host -Times 1 -Exactly -Scope It
    }

    It 'uses an explicit active IPv4 address without asking' {
        (Select-JindaLanAddress -Address '10.20.30.40').IPAddress | Should Be '10.20.30.40'
        Assert-MockCalled Read-Host -Times 0 -Exactly -Scope It
    }

    It 'rejects inactive addresses and IPv6' {
        { Select-JindaLanAddress -Address '10.20.30.99' } | Should Throw 'exactly one active interface'
        { Select-JindaLanAddress -Address '::1' } | Should Throw 'IPv4'
    }

    It 'does not select loopback or APIPA as the LAN' {
        $script:addresses[0].IPAddress = '127.0.0.1'
        { Select-JindaLanAddress } | Should Throw 'No active IPv4 LAN'
        $script:addresses[0].IPAddress = '169.254.1.2'
        { Select-JindaLanAddress } | Should Throw 'No active IPv4 LAN'
    }
}

function Invoke-TestDiscordWinGet {
    $script:discordWinGetArguments = @($args)
    $global:LASTEXITCODE = $script:discordWinGetExitCode
}

Describe 'Discord desktop removal' {
    It 'recognizes the official Discord entry and ignores other Discord variants' {
        $script:uninstallEntries = @(
            [pscustomobject]@{ DisplayName = 'Discord PTB'; Publisher = 'Discord Inc.' }
            [pscustomobject]@{ DisplayName = 'Discord'; Publisher = 'Other Publisher' }
        )
        Mock Get-ItemProperty { $script:uninstallEntries }
        Test-JindaDiscordInstalled | Should Be $false
        $script:uninstallEntries += [pscustomobject]@{ DisplayName = 'Discord'; Publisher = 'Discord Inc.' }
        Test-JindaDiscordInstalled | Should Be $true
    }

    It 'calls WinGet silently for Discord and verifies the removal' {
        $script:discordWinGetArguments = @()
        $script:discordWinGetExitCode = 0
        Mock Test-JindaDiscordInstalled { $script:discordWinGetArguments.Count -eq 0 }
        Mock Get-Command { [pscustomobject]@{ Source = 'Invoke-TestDiscordWinGet' } } -ParameterFilter { $Name -eq 'winget.exe' }
        Mock Write-Host {}

        Uninstall-JindaDiscord

        ($script:discordWinGetArguments -join ' ') |
            Should Be 'uninstall --id Discord.Discord --exact --scope machine --source winget --silent --accept-source-agreements --disable-interactivity'
        Assert-MockCalled Test-JindaDiscordInstalled -Times 2 -Exactly -Scope It
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'Discord was uninstalled.' }
    }

    It 'reports an uninstall failure without claiming Discord was removed' {
        $script:discordWinGetExitCode = 1
        Mock Test-JindaDiscordInstalled { $true }
        Mock Get-Command { [pscustomobject]@{ Source = 'Invoke-TestDiscordWinGet' } } -ParameterFilter { $Name -eq 'winget.exe' }
        Mock Write-Host {}

        { Uninstall-JindaDiscord } | Should Throw 'WinGet uninstall failed (exit code 1 / 0x00000001)'
        Assert-MockCalled Write-Host -Times 0 -Exactly -Scope It -ParameterFilter { $Object -eq 'Discord was uninstalled.' }
    }
}
