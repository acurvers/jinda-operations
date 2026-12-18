# Auteur: Alexander (eerste Git-commit), Codex (AI) (deze wijziging)
# Datum aanmaak: 2026-10-11
# Laatste wijziging: 2026-12-18
# Doel: De Windows-setup en doorgifte van opties aan installatiescripts offline testen.
# AI-chatnaam: Onbekend
# AI-chatlink: Onbekend
# Wijzigingshistorie:
# 2026-12-18 - Test dat de exclusieve touch-plan-pc-keuze alleen zijn eigen configuratie uitvoert - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Test dat alleen de salonagenda wordt ingesteld bij de exclusieve setupkeuze - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Test DS218-voorbereiding zonder lokaal apparaatcredential - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Controleer de nieuwe PowerShell-opstartmelding vóór en na UAC - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Test de installatie van Remote Computer ID, het label, de integriteitscontrole en start bij aanmelden - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de volgorde van RDP, WinRM en OpenSSH en het doorgeven van de OpenSSH-herstartcode - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de LTS-startcontrole en uitgestelde verwijdering van PowerShell 7 uit de Store - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de promptloze logupload en de vroege HTTPS-bereikbaarheidscontrole - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test dat alleen de gekozen energiestap naar de configuratie gaat - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de systeembrede WinRM-MSI, integriteitscontrole en PowerShell-worker - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de vroege DS218-voorbereiding, opgeslagen referentie en logupload bij O en fouten - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de versie en namen van falende stappen in het setuplog - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de eindrapportage van remote toegang, luisteradressen en regelfilters - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de beveiligde apparaatreferentie en upload zonder credentialprompt - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de O-keuzes, afhankelijkheden en het meenemen van het plan bij UAC - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de eenmalige NAS-referentie en de optionele Tailscale-installatie - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de HTTPS-logroute en het aparte Win11Debloat-proces - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de beveiligde HTTPS-logupload - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de export van setup-logs - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Bied systeembrede PowerShell 7 aan voor WinRM - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Voeg zes privacykeuzes voor het huidige profiel toe - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Verwijder Discord in de oorspronkelijke gebruikerssessie - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-15 - Test de doorgifte van de optionele PowerShell 7-installatie - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-09 - Test doorgifte van de VS Code-keuze aan het installatiescript - Controleer SSH- en WinRM-toegang - codex://threads/01a259e7-82e1-74e1-9e92-ee564da4390d
# 2026-12-09 - Test voorwaardelijke WinGet-registratie en doorgaan na Nee - Controleer SSH- en WinRM-toegang - codex://threads/01a259e7-82e1-74e1-9e92-ee564da4390d
. (Join-Path (Split-Path -Parent $PSScriptRoot) 'init.ps1')

function Invoke-JindaTestAppInstallerRegistration {
    $script:registrationArguments = @($args)
    $global:LASTEXITCODE = $script:registrationExitCode
}

function Invoke-JindaTestRegisteredWinGet {
    $script:registeredWinGetArguments = @($args)
    $global:LASTEXITCODE = 0
    'v1.29.380'
}

Describe 'Registration of an existing App Installer' {
    BeforeEach {
        $script:registrationArguments = @()
        $script:registrationExitCode = 0
        $script:registeredWinGetArguments = @()
        Mock Write-Host {}
        Mock Get-Command {} -ParameterFilter { $Name -eq 'winget.exe' }
        Mock Get-AppxPackage {} -ParameterFilter { $Name -eq 'Microsoft.DesktopAppInstaller' }
        Mock Get-AppxPackage { [pscustomobject]@{ Name = 'Microsoft.DesktopAppInstaller' } } -ParameterFilter {
            $AllUsers -and $Name -eq 'Microsoft.DesktopAppInstaller'
        }
        Mock Get-JindaWindowsPowerShell { 'Invoke-JindaTestAppInstallerRegistration' }
    }

    It 'detects an existing package that is not registered for this account' {
        Test-JindaWinGetRegistrationNeeded | Should Be $true
    }

    It 'skips registration when the WinGet command is already available' {
        Mock Get-Command { [pscustomobject]@{ Source = 'Invoke-JindaTestRegisteredWinGet' } } -ParameterFilter { $Name -eq 'winget.exe' }
        Test-JindaWinGetRegistrationNeeded | Should Be $false
        Assert-MockCalled Get-AppxPackage -Times 0 -Exactly -Scope It
    }

    It 'does not try to register an App Installer already registered for this account' {
        Mock Get-AppxPackage { [pscustomobject]@{ Name = 'Microsoft.DesktopAppInstaller' } } -ParameterFilter {
            -not $AllUsers -and $Name -eq 'Microsoft.DesktopAppInstaller'
        }
        Test-JindaWinGetRegistrationNeeded | Should Be $false
        Assert-MockCalled Get-AppxPackage -Times 0 -Exactly -Scope It -ParameterFilter { $AllUsers }
    }

    It 'does not treat an entirely absent package as a registration issue' {
        Mock Get-AppxPackage {} -ParameterFilter { $AllUsers -and $Name -eq 'Microsoft.DesktopAppInstaller' }
        Test-JindaWinGetRegistrationNeeded | Should Be $false
    }

    It 'registers the existing package and verifies that the resolved WinGet executable starts' {
        Mock Get-Command { [pscustomobject]@{ Source = 'Invoke-JindaTestRegisteredWinGet' } } -ParameterFilter { $Name -eq 'winget.exe' }
        Register-JindaExistingWinGet
        ($script:registrationArguments -join ' ') | Should Match '-NonInteractive -Command .*Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe'
        ($script:registeredWinGetArguments -join ' ') | Should Be '--version'
    }

    It 'reports a failure from the registration command before checking WinGet' {
        $script:registrationExitCode = 1
        { Register-JindaExistingWinGet } | Should Throw 'App Installer registration failed'
        Assert-MockCalled Get-Command -Times 0 -Exactly -Scope It -ParameterFilter { $Name -eq 'winget.exe' }
    }
}

Describe 'Reporting Windows version and update status' {
    BeforeEach {
        Mock Write-Host {}
        Mock Write-Warning {}
        $updates = [pscustomobject]@{
            Items = @(
                [pscustomobject]@{ Title = 'Windows cumulative update'; KBArticleIDs = @('5020001') }
                [pscustomobject]@{ Title = 'Security update (KB5020002)'; KBArticleIDs = @('5020002') }
                [pscustomobject]@{ Title = 'Driver update'; KBArticleIDs = @() }
            )
            Count = 3
        }
        $updates | Add-Member ScriptMethod Item { param($Index) $this.Items[$Index] }
        $script:searcher = [pscustomobject]@{
            Online = $false; Criteria = ''; Result = [pscustomobject]@{ ResultCode = 2; Updates = $updates }
        }
        $script:searcher | Add-Member ScriptMethod Search { param($Criteria) $this.Criteria = $Criteria; $this.Result }
        $script:session = [pscustomobject]@{ Searcher = $script:searcher }
        $script:session | Add-Member ScriptMethod CreateUpdateSearcher { $this.Searcher }
        Mock New-Object { $script:session } -ParameterFilter { $ComObject -eq 'Microsoft.Update.Session' }
        Mock New-Object { [pscustomobject]@{ RebootRequired = $true } } -ParameterFilter { $ComObject -eq 'Microsoft.Update.SystemInfo' }
    }

    It 'prints the Windows edition, release and build revision' {
        Mock Get-CimInstance { [pscustomobject]@{ Caption = 'Microsoft Windows 11 Pro'; BuildNumber = '26200' } }
        Mock Get-ItemProperty { [pscustomobject]@{ DisplayVersion = '25H2'; UBR = 1234 } }
        Write-JindaWindowsVersion
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'Windows: Microsoft Windows 11 Pro 25H2 (build 26200.1234)' }
    }

    It 'uses the edition lifecycle dates and reports the latest generally available upgrade release' -TestCases @(
        @{ Installed = '25H2'; Now = '2026-07-01'; ExpectedLatest = '25H2'; ExpectedSupport = 'Supported until 2027-10-13 06:59 PT.' }
        @{ Installed = '26H1'; Now = '2026-07-01'; ExpectedLatest = '25H2'; ExpectedSupport = 'Supported until 2028-03-15 06:59 PT.' }
        @{ Installed = '24H2'; Now = '2026-11-15'; ExpectedLatest = '26H2'; ExpectedSupport = 'Support ended on 2026-10-14 06:59 PT.' }
        @{ Installed = '99H2'; Now = '2026-11-15'; ExpectedLatest = '26H2'; ExpectedSupport = "Unknown for version '99H2'." }
    ) {
        param($Installed, $Now, $ExpectedLatest, $ExpectedSupport)
        $script:releaseDate = [datetime]::ParseExact($Now, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture).AddHours(12)
        Mock Get-Date { $script:releaseDate }
        Mock Invoke-WebRequest {
            [pscustomobject]@{ Content = @'
| Version | Start Date | End Date |
| --- | --- | --- |
| Version 26H2 | 9/29/2026 8:00:00 AM | 10/10/2028 6:59:59 AM |
| Version 26H1 | 2/10/2026 8:00:00 AM | 3/15/2028 6:59:59 AM |
| Version 25H2 | 9/30/2025 8:00:00 AM | 10/13/2027 6:59:59 AM |
| Version 24H2 | 10/1/2024 8:00:00 AM | 10/14/2026 6:59:59 AM |
'@ }
        }

        Write-JindaWindows11Support -EditionId Professional -DisplayVersion $Installed
        Assert-MockCalled Invoke-WebRequest -Times 1 -Exactly -Scope It -ParameterFilter {
            $Uri.AbsoluteUri -eq 'https://learn.microsoft.com/en-us/lifecycle/products/windows-11-home-and-pro' -and
            $Headers['Accept'] -eq 'text/markdown'
        }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq "Windows release support: $ExpectedSupport" }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq "Latest general Windows 11 release from Microsoft: $ExpectedLatest" }
    }

    It 'still prints the installed version when the Microsoft lookup fails' {
        Mock Get-CimInstance { [pscustomobject]@{ Caption = 'Microsoft Windows 11 Enterprise'; BuildNumber = '26100' } }
        Mock Get-ItemProperty { [pscustomobject]@{ DisplayVersion = '24H2'; UBR = 1234; EditionID = 'Enterprise'; InstallationType = 'Client' } }
        Mock Invoke-WebRequest { throw 'Microsoft Learn unavailable' }
        Write-JindaWindowsVersion -IncludeSupport
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'Windows: Microsoft Windows 11 Enterprise 24H2 (build 26100.1234)' }
        Assert-MockCalled Invoke-WebRequest -Times 1 -Exactly -Scope It -ParameterFilter { $Uri.AbsoluteUri -like '*/windows-11-enterprise-and-education' }
        Assert-MockCalled Write-Warning -Times 1 -Exactly -Scope It -ParameterFilter { $Message -like 'Could not verify Windows release support*' }
    }

    It 'searches online and reports update titles, KB numbers and pending restart' {
        Write-JindaWindowsUpdateStatus -CheckForUpdates
        $script:searcher.Online | Should Be $true
        $script:searcher.Criteria | Should Be 'IsInstalled = 0 and IsHidden = 0'
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'Windows Update: 3 available update(s) returned.' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq '  - Windows cumulative update (KB5020001)' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq '  - Security update (KB5020002)' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq '  - Driver update' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'Windows Update restart required: Yes' }
        Assert-MockCalled Write-Warning -Times 0 -Exactly -Scope It
    }

    It 'reports zero updates after a successful empty search' {
        $script:searcher.Result.Updates.Count = 0
        Write-JindaWindowsUpdateStatus -CheckForUpdates
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'Windows Update: 0 available update(s) returned.' }
        Assert-MockCalled Write-Warning -Times 0 -Exactly -Scope It
    }

    It 'warns when update results may be incomplete' {
        $script:searcher.Result.ResultCode = 3
        Write-JindaWindowsUpdateStatus -CheckForUpdates
        Assert-MockCalled Write-Warning -Times 1 -Exactly -Scope It -ParameterFilter { $Message -like '*results may be incomplete*' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'Windows Update: 3 available update(s) returned.' }
    }

    It 'reports a scan error and still reports whether Windows Update needs a restart' {
        Mock New-Object { throw 'Update service unavailable' } -ParameterFilter { $ComObject -eq 'Microsoft.Update.Session' }
        Write-JindaWindowsUpdateStatus -CheckForUpdates
        Assert-MockCalled Write-Warning -Times 1 -Exactly -Scope It -ParameterFilter { $Message -eq 'Windows Update check failed: Update service unavailable' }
        Assert-MockCalled Write-Host -Times 0 -Exactly -Scope It -ParameterFilter { $Object -like '*available update(s) returned*' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'Windows Update restart required: Yes' }
    }

    It 'only reads the local restart status when the scan is declined' {
        Mock New-Object { [pscustomobject]@{ RebootRequired = $false } } -ParameterFilter { $ComObject -eq 'Microsoft.Update.SystemInfo' }
        Write-JindaWindowsUpdateStatus
        Assert-MockCalled New-Object -Times 0 -Exactly -Scope It -ParameterFilter { $ComObject -eq 'Microsoft.Update.Session' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'Windows Update restart required: No' }
    }
}

Describe 'Initialization orchestrates the two existing scripts' {
    BeforeEach {
        $script:initEvents = New-Object 'System.Collections.Generic.List[string]'
        $script:initLaunches = New-Object 'System.Collections.Generic.List[object]'
        $script:initExitCodes = @(0, 0)
        Mock Get-JindaSetupOptions {
            $script:initEvents.Add('choices')
            [pscustomobject]@{ InstallEssentialApps = $true; InstallOptionalApps = $true; RemoteDesktop = $false; PowerShellRemoting = $false; OpenSSH = $false; RemoveBundledApps = $false; LanIPAddress = '' }
        }
        Mock New-Item {}
        Mock Repair-JindaWinGet { $script:initEvents.Add('repair') }
        Mock Test-JindaSystemPowerShell7 { $true }
        Mock Test-JindaDesktopSession { $false }
        Mock Test-JindaInteractiveConsole { $false }
        Mock Initialize-JindaUploadTailscale { throw 'Tailscale upload preparation must run before initialization' }
        Mock Start-JindaWin11Debloat { $script:initEvents.Add('debloat') }
        Mock Test-JindaWinGetRegistrationNeeded { $false }
        Mock Register-JindaExistingWinGet { $script:initEvents.Add('register') }
        Mock Uninstall-JindaDiscord {}
        Mock Test-Path { $script:initEvents.Add("validate:$LiteralPath"); $true }
        Mock Invoke-WebRequest { throw 'Unexpected download' }
        Mock Write-Host {}
        Mock Write-JindaWindowsVersion {}
        Mock Write-JindaWindowsUpdateStatus {}
        Mock Get-JindaPowerShell {
            if ($script:initLaunches.Count -eq 0) { 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe' }
            else { 'C:\Program Files\PowerShell\7\pwsh.exe' }
        }
        Mock Invoke-JindaChildProcess {
            $script:initEvents.Add("run:$ScriptPath")
            $script:initLaunches.Add([pscustomobject]@{ Executable=$Executable; Path=$ScriptPath; Arguments=$ScriptArguments; Elevate=$Elevate; NonInteractive=$NonInteractive })
            $script:initExitCodes[$script:initLaunches.Count - 1]
        }
    }

    It 'validates both bundled scripts before installing and reselects PowerShell for configuration' {
        Invoke-JindaInitialization | Should Be 0
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'Jinda setup completed.' }
        Assert-MockCalled Write-Host -Times 0 -Exactly -Scope It -ParameterFilter { $Object -like '*Restart Windows*' }
        Assert-MockCalled Uninstall-JindaDiscord -Times 0 -Exactly -Scope It
        Assert-MockCalled Start-JindaWin11Debloat -Times 0 -Exactly -Scope It
        Assert-MockCalled Initialize-JindaUploadTailscale -Times 0 -Exactly -Scope It
        Assert-MockCalled Write-JindaWindowsVersion -Times 1 -Exactly -Scope It -ParameterFilter { -not $IncludeSupport }
        Assert-MockCalled Write-JindaWindowsVersion -Times 1 -Exactly -Scope It -ParameterFilter { $IncludeSupport }
        Assert-MockCalled Write-JindaWindowsUpdateStatus -Times 1 -Exactly -Scope It -ParameterFilter { -not $CheckForUpdates }
        $script:initEvents[0] | Should Be 'choices'
        $script:initEvents[1] | Should Match '^validate:.*install-software.ps1$'
        $script:initEvents[2] | Should Match '^validate:.*set-windows-english.ps1$'
        $script:initEvents[3] | Should Match '^validate:.*skip-apps.conf$'
        $script:initEvents[4] | Should Match '^run:.*install-software.ps1$'
        $script:initEvents[5] | Should Match '^run:.*set-windows-english.ps1$'
        $script:initLaunches[0].Executable | Should Match 'WindowsPowerShell'
        $script:initLaunches[1].Executable | Should Be 'C:\Program Files\PowerShell\7\pwsh.exe'
        ($script:initLaunches[1].Arguments -join ' ') | Should Be '-Keyboard USInternational'
        ($script:initLaunches[0].Arguments -contains '-EnableOpenSSH') | Should Be $false
        ($script:initLaunches[0].Arguments -contains '-SshPublicKey') | Should Be $false
        foreach ($launch in $script:initLaunches) {
            [bool]$launch.Elevate | Should Be $false
            [bool]$launch.NonInteractive | Should Be $true
        }
    }

    It 'passes the optional normal US keyboard to configuration' {
        Invoke-JindaInitialization -Keyboard US | Should Be 0
        ($script:initLaunches[1].Arguments -join ' ') | Should Be '-Keyboard US'
    }

    It 'passes the selected app group and VS Code choice to the installer' -TestCases @(
        @{ Essential = $true; Optional = $false; Expected = '-AppGroup Essential -CloseVSCodeForUpdate' }
        @{ Essential = $false; Optional = $true; Expected = '-AppGroup Optional' }
    ) {
        param($Essential, $Optional, $Expected)
        $script:appChoices = [pscustomobject]@{
            InstallEssentialApps = $Essential; InstallOptionalApps = $Optional
            CloseVSCodeForUpdate = $Essential
            RemoteDesktop = $false; PowerShellRemoting = $false; OpenSSH = $false
            RemoveBundledApps = $false; LanIPAddress = ''
        }
        Mock Get-JindaSetupOptions { $script:appChoices }
        Invoke-JindaInitialization -RepairWinGet | Should Be 0
        $script:initLaunches.Count | Should Be 2
        ($script:initLaunches[0].Arguments -join ' ') | Should Be $Expected
        Assert-MockCalled Repair-JindaWinGet -Times 1 -Exactly -Scope It
    }

    It 'does not repair WinGet unless requested' {
        Invoke-JindaInitialization | Should Be 0
        Assert-MockCalled Repair-JindaWinGet -Times 0 -Exactly -Scope It
        Assert-MockCalled Register-JindaExistingWinGet -Times 0 -Exactly -Scope It
    }

    It 'offers WinGet registration with a Yes default before running the installer' {
        Mock Test-JindaWinGetRegistrationNeeded { $true }
        Mock Test-JindaInteractiveConsole { $true }
        Mock Read-Host { '' }
        Invoke-JindaInitialization | Should Be 0
        Assert-MockCalled Read-Host -Times 1 -Exactly -Scope It -ParameterFilter {
            $Prompt -eq 'Register WinGet for this Windows account? [Y/n]'
        }
        ($script:initEvents -join ';') | Should Match 'validate:.*skip-apps\.conf;register;run:.*install-software\.ps1'
    }

    It 'keeps WinRM and OpenSSH selected when WinGet registration is declined' {
        Mock Test-JindaWinGetRegistrationNeeded { $true }
        Mock Get-JindaSetupOptions {
            [pscustomobject]@{
                InstallEssentialApps = $true; InstallOptionalApps = $true; InstallClamAV = $true; InstallPowerShell7 = $true
                CloseVSCodeForUpdate = $true; OpenSSH = $true; PowerShellRemoting = $true
                LanIPAddress = '192.168.50.201'
            }
        }
        Invoke-JindaInitialization -RegisterWinGet No -RepairWinGet | Should Be 0
        $script:initLaunches.Count | Should Be 2
        ($script:initLaunches[0].Arguments -contains '-EnableWinRM') | Should Be $true
        ($script:initLaunches[1].Arguments -contains '-EnableOpenSSH') | Should Be $true
        ($script:initLaunches[1].Arguments -contains '-SkipApps') | Should Be $true
        $script:initLaunches[1].Arguments -contains '-InstallClamAV' | Should Be $false
        $script:initLaunches[1].Arguments -contains '-InstallPowerShell7' | Should Be $false
        $script:initLaunches[1].Arguments -contains '-CloseVSCodeForUpdate' | Should Be $false
        Assert-MockCalled Register-JindaExistingWinGet -Times 0 -Exactly -Scope It
        Assert-MockCalled Repair-JindaWinGet -Times 0 -Exactly -Scope It
    }

    It 'skips WinGet apps without a prompt in a non-interactive session unless explicitly allowed' {
        Mock Test-JindaWinGetRegistrationNeeded { $true }
        Mock Test-JindaInteractiveConsole { $false }
        Mock Read-Host { throw 'Unexpected prompt' }
        Mock Get-JindaSetupOptions {
            [pscustomobject]@{
                InstallEssentialApps = $true; InstallOptionalApps = $false; InstallPowerShell7 = $false
                InstallClamAV = $false; CloseVSCodeForUpdate = $false
            }
        }
        Invoke-JindaInitialization | Should Be 0
        $script:initLaunches.Count | Should Be 1
        $script:initLaunches[0].Path | Should Match 'set-windows-english\.ps1$'
        Assert-MockCalled Read-Host -Times 0 -Exactly -Scope It
        Assert-MockCalled Register-JindaExistingWinGet -Times 0 -Exactly -Scope It
    }

    It 'registers in non-interactive mode when explicitly allowed' {
        Mock Test-JindaWinGetRegistrationNeeded { $true }
        Mock Test-JindaInteractiveConsole { $false }
        Mock Read-Host { throw 'Unexpected prompt' }
        Invoke-JindaInitialization -RegisterWinGet Yes | Should Be 0
        Assert-MockCalled Register-JindaExistingWinGet -Times 1 -Exactly -Scope It
        Assert-MockCalled Read-Host -Times 0 -Exactly -Scope It
    }

    It 'passes only the selected player when both app groups are declined' {
        Mock Get-JindaSetupOptions {
            [pscustomobject]@{
                InstallEssentialApps = $false; InstallOptionalApps = $false
                InstallYodeck = $false; InstallXibo = $true
                RemoteDesktop = $false; PowerShellRemoting = $false; OpenSSH = $false
            }
        }
        Invoke-JindaInitialization -InstallProjectionPlayers Yes -InstallYodeck No -InstallXibo Yes -RepairWinGet | Should Be 0
        ($script:initLaunches[0].Arguments -join ' ') | Should Be '-SkipApps -InstallXibo'
        Assert-MockCalled Repair-JindaWinGet -Times 0 -Exactly -Scope It
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq '  Install Xibo Player: Yes' }
    }

    It 'passes the ClamAV selection to the installer when the app groups are declined' {
        Mock Get-JindaSetupOptions {
            [pscustomobject]@{
                InstallEssentialApps = $false; InstallOptionalApps = $false; InstallClamAV = $true
                RemoteDesktop = $false; PowerShellRemoting = $false; OpenSSH = $false
            }
        }
        Invoke-JindaInitialization -InstallClamAV Yes -RepairWinGet | Should Be 0
        ($script:initLaunches[0].Arguments -join ' ') | Should Be '-SkipApps -InstallClamAV'
        Assert-MockCalled Repair-JindaWinGet -Times 1 -Exactly -Scope It
    }

    It 'runs the WinGet preparation and installer for PowerShell 7 on its own' {
        Mock Get-JindaSetupOptions {
            [pscustomobject]@{ InstallEssentialApps = $false; InstallOptionalApps = $false; InstallPowerShell7 = $true }
        }
        Invoke-JindaInitialization -InstallPowerShell7 Yes -RepairWinGet | Should Be 0
        ($script:initLaunches[0].Arguments -join ' ') | Should Be '-SkipApps -InstallPowerShell7'
        Assert-MockCalled Get-JindaSetupOptions -Times 1 -Exactly -Scope It -ParameterFilter { $InstallPowerShell7 -eq 'Yes' }
        Assert-MockCalled Test-JindaWinGetRegistrationNeeded -Times 1 -Exactly -Scope It
        Assert-MockCalled Repair-JindaWinGet -Times 1 -Exactly -Scope It
    }

    It 'repairs after validating both scripts and before starting either child script' {
        Invoke-JindaInitialization -RepairWinGet | Should Be 0
        $script:initEvents[0] | Should Be 'choices'
        $script:initEvents[1] | Should Match '^validate:.*install-software.ps1$'
        $script:initEvents[2] | Should Match '^validate:.*set-windows-english.ps1$'
        $script:initEvents[3] | Should Match '^validate:.*skip-apps.conf$'
        $script:initEvents[4] | Should Be 'repair'
        $script:initEvents[5] | Should Match '^run:.*install-software.ps1$'
        $script:initEvents[6] | Should Match '^run:.*set-windows-english.ps1$'
        Assert-MockCalled Repair-JindaWinGet -Times 1 -Exactly -Scope It
    }

    It 'starts neither installation nor configuration when repair fails' {
        Mock Repair-JindaWinGet { throw 'Repair failed' }
        { Invoke-JindaInitialization -RepairWinGet } | Should Throw 'Repair failed'
        $script:initLaunches.Count | Should Be 0
    }

    It 'continues with configuration after a software restart requirement and preserves code 3010' {
        $script:initExitCodes = @(3010, 0)
        Invoke-JindaInitialization | Should Be 3010
        $script:initLaunches.Count | Should Be 2
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'Jinda setup completed. Restart Windows to apply the changes.' }
    }

    It 'passes a WinRM-only plan to the restricted configuration worker' {
        $options = [pscustomobject]@{ OnlyStep = 'PowerShellRemoting'; PowerShellRemoting = $true; LanIPAddress = '10.20.30.40' }
        Invoke-JindaInitialization -SetupOptions $options -RepairWinGet | Should Be 0
        $script:initLaunches.Count | Should Be 1
        ($script:initLaunches[0].Arguments -join ' ') | Should Be '-Keyboard USInternational -SelectedStepsOnly -EnableWinRM -LanIPAddress 10.20.30.40 -WindowsLanguageWorker'
        Assert-MockCalled Repair-JindaWinGet -Times 0 -Exactly -Scope It
        Assert-MockCalled Write-JindaWindowsUpdateStatus -Times 0 -Exactly -Scope It
    }

    It 'passes the AC power choice to configuration without starting the software installer' {
        Mock Get-JindaSetupOptions { [pscustomobject]@{ KeepPcOnline = $true; OnlyStep = 'KeepPcOnline' } }
        Mock Test-JindaDesktopSession { $true }
        Mock Read-Host { throw 'Unexpected additional prompt' }
        Invoke-JindaInitialization -KeepPcOnline Yes | Should Be 0
        Assert-MockCalled Get-JindaSetupOptions -Times 1 -Exactly -Scope It -ParameterFilter { $KeepPcOnline -eq 'Yes' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq '  Keep the PC awake on AC power: Yes' }
        Assert-MockCalled Write-JindaWindowsUpdateStatus -Times 0 -Exactly -Scope It
        $script:initLaunches.Count | Should Be 1
        $script:initLaunches[0].Path | Should Match 'set-windows-english\.ps1$'
        ($script:initLaunches[0].Arguments -join ' ') | Should Be '-Keyboard USInternational -SelectedStepsOnly -KeepPcOnline'
    }

    It 'runs the salon calendar alone without other installers or Windows changes' {
        Mock Set-JindaSalonCalendar {}
        $options = [pscustomobject]@{ OnlyStep = 'ConfigureSalonCalendar'; ConfigureSalonCalendar = $true }
        Invoke-JindaInitialization -SetupOptions $options | Should Be 0
        $script:initLaunches.Count | Should Be 0
        Assert-MockCalled Set-JindaSalonCalendar -Times 1 -Exactly -Scope It
        Assert-MockCalled Write-JindaWindowsUpdateStatus -Times 0 -Exactly -Scope It
    }

    It 'configures a touch plan PC without running other setup steps' {
        Mock Set-JindaTouchPlanPc {}
        $options = [pscustomobject]@{ OnlyStep = 'ConfigureTouchPlanPc'; ConfigureTouchPlanPc = $true }
        Invoke-JindaInitialization -SetupOptions $options | Should Be 0
        $script:initLaunches.Count | Should Be 0
        Assert-MockCalled Set-JindaTouchPlanPc -Times 1 -Exactly -Scope It
        Assert-MockCalled Write-JindaWindowsUpdateStatus -Times 0 -Exactly -Scope It
    }

    It 'runs Store removal alone and waits for a required MSI restart' {
        Mock Uninstall-JindaStorePowerShell7 {}
        Mock Install-JindaWinRMPowerShell7 { 3010 }
        $options = [pscustomobject]@{ OnlyStep = 'RemoveStorePowerShell7'; RemoveStorePowerShell7 = $true; InstallWinRMPowerShell7 = $false }
        Invoke-JindaInitialization -SetupOptions $options | Should Be 0
        $options.InstallWinRMPowerShell7 = $true
        Invoke-JindaInitialization -SetupOptions $options | Should Be 3010
        $script:initLaunches.Count | Should Be 0
        Assert-MockCalled Uninstall-JindaStorePowerShell7 -Times 1 -Exactly -Scope It
    }

    It 'runs a PowerShell-only plan without starting the Windows configuration worker' {
        $options = [pscustomobject]@{ OnlyStep = 'InstallPowerShell7'; InstallPowerShell7 = $true }
        Invoke-JindaInitialization -SetupOptions $options | Should Be 0
        $script:initLaunches.Count | Should Be 1
        $script:initLaunches[0].Path | Should Match 'install-software.ps1$'
        ($script:initLaunches[0].Arguments -join ' ') | Should Be '-SkipApps -InstallPowerShell7 -SelectedStepsOnly'
    }

    It 'removes bundled apps without running the installer and preserves the configuration restart code' {
        Mock Get-JindaSetupOptions {
            [pscustomobject]@{ InstallEssentialApps = $false; InstallOptionalApps = $false; RemoteDesktop = $false; PowerShellRemoting = $false; OpenSSH = $false; RemoveBundledApps = $true; LanIPAddress = '' }
        }
        $script:initExitCodes = @(3010)
        Invoke-JindaInitialization -RemoveBundledApps Yes | Should Be 3010
        Assert-MockCalled Get-JindaSetupOptions -Times 1 -Exactly -Scope It -ParameterFilter { $RemoveBundledApps -eq 'Yes' }
        $script:initLaunches.Count | Should Be 1
        $script:initLaunches[0].Path | Should Match 'set-windows-english.ps1$'
        ($script:initLaunches[0].Arguments -join ' ') | Should Be '-Keyboard USInternational -RemoveBundledApps'
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'Jinda setup completed. Restart Windows to apply the changes.' }
    }

    It 'does not start configuration after an installation failure' {
        $script:initExitCodes = @(1, 0)
        { Invoke-JindaInitialization } | Should Throw 'Software installation failed'
        $script:initLaunches.Count | Should Be 1
    }

    It 'honors the desktop choice and opens Win11Debloat between app installation and Windows configuration' -TestCases @(
        @{ Answer = $true }
        @{ Answer = $false }
    ) {
        param($Answer)
        Mock Test-JindaDesktopSession { $true }
        Mock Read-JindaYesNo { $Answer } -ParameterFilter { $Prompt -like '*Win11Debloat*' }
        Invoke-JindaInitialization | Should Be 0
        Assert-MockCalled Read-JindaYesNo -Times 1 -Exactly -Scope It -ParameterFilter { $Prompt -like '*Win11Debloat*' -and -not $Default }
        $stages = @($script:initEvents | Where-Object { $_ -like 'run:*' -or $_ -eq 'debloat' })
        $stages[0] | Should Match 'install-software\.ps1$'
        if ($Answer) {
            $stages.Count | Should Be 3
            $stages[1] | Should Be 'debloat'
        } else {
            $stages.Count | Should Be 2
        }
        $stages[-1] | Should Match 'set-windows-english\.ps1$'
    }

    It 'opens Win11Debloat after configuration when Jinda is removing bundled apps' {
        Mock Test-JindaDesktopSession { $true }
        Mock Read-JindaYesNo { $true } -ParameterFilter { $Prompt -like '*Win11Debloat*' }
        Mock Get-JindaSetupOptions { [pscustomobject]@{ RemoveBundledApps = $true } }
        Invoke-JindaInitialization | Should Be 0
        $stages = @($script:initEvents | Where-Object { $_ -like 'run:*' -or $_ -eq 'debloat' })
        $stages[0] | Should Match 'set-windows-english\.ps1$'
        $stages[1] | Should Be 'debloat'
    }

    It 'logs the Chrome download choice and passes it to configuration even without app installation' {
        Mock Get-JindaSetupOptions { [pscustomobject]@{ LockChromeDownloads = $true } }
        Invoke-JindaInitialization -LockChromeDownloads Yes | Should Be 0
        Assert-MockCalled Get-JindaSetupOptions -Times 1 -Exactly -Scope It -ParameterFilter { $LockChromeDownloads -eq 'Yes' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq '  Restrict Chrome downloads to the Downloads folder: Yes' }
        $script:initLaunches.Count | Should Be 1
        ($script:initLaunches[0].Arguments -join ' ') | Should Be '-Keyboard USInternational -LockChromeDownloads'
    }

    It 'logs and runs the selected Windows Update check independently of app installation' {
        Mock Get-JindaSetupOptions { [pscustomobject]@{ CheckWindowsUpdates = $true } }
        Invoke-JindaInitialization -CheckWindowsUpdates Yes | Should Be 0
        Assert-MockCalled Get-JindaSetupOptions -Times 1 -Exactly -Scope It -ParameterFilter { $CheckWindowsUpdates -eq 'Yes' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq '  Check for Windows updates: Yes' }
        Assert-MockCalled Write-JindaWindowsUpdateStatus -Times 1 -Exactly -Scope It -ParameterFilter { $CheckForUpdates }
        $script:initLaunches.Count | Should Be 1
    }

    It 'removes Discord and records the choice even when both app groups are declined' {
        Mock Get-JindaSetupOptions {
            [pscustomobject]@{
                InstallEssentialApps = $false; InstallOptionalApps = $false
                RemoteDesktop = $false; PowerShellRemoting = $false; OpenSSH = $false
                RemoveBundledApps = $false; RemoveDiscord = $true; LanIPAddress = ''
            }
        }
        Invoke-JindaInitialization -RemoveDiscord Yes | Should Be 0
        Assert-MockCalled Get-JindaSetupOptions -Times 1 -Exactly -Scope It -ParameterFilter { $RemoveDiscord -eq 'Yes' }
        Assert-MockCalled Uninstall-JindaDiscord -Times 1 -Exactly -Scope It
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq '  Uninstall Discord: Yes' }
        $script:initLaunches.Count | Should Be 1
        $script:initLaunches[0].Path | Should Match 'set-windows-english.ps1$'
    }

    It 'reports configuration failure instead of reporting success' {
        $script:initExitCodes = @(0, 1)
        { Invoke-JindaInitialization } | Should Throw 'Windows configuration failed'
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter {
            $Object -eq '[START] Run Windows configuration (set-windows-english.ps1)'
        }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter {
            $Object -eq '[FAILED] Run Windows configuration (set-windows-english.ps1): Windows configuration failed (exit code 1).'
        }
    }

    It 'never installs when the configuration script is missing from the package' {
        Mock Test-Path {
            if ($LiteralPath -like '*/set-windows-english.ps1' -or $LiteralPath -like '*\set-windows-english.ps1') { return $false }
            $script:initEvents.Add("validate:$LiteralPath")
            $true
        }
        { Invoke-JindaInitialization } | Should Throw 'Incomplete script package'
        $script:initLaunches.Count | Should Be 0
    }

    It 'does not repair or launch anything when the app skip file is missing' {
        Mock Test-Path { $LiteralPath -notlike '*skip-apps.conf' }
        { Invoke-JindaInitialization -RepairWinGet } | Should Throw 'Incomplete script package'
        $script:initLaunches.Count | Should Be 0
        Assert-MockCalled Repair-JindaWinGet -Times 0 -Exactly -Scope It
    }

    It 'has no downloads, process launches or filesystem writes during WhatIf' {
        Invoke-JindaInitialization -RepairWinGet -WhatIf | Should Be 0
        Assert-MockCalled New-Item -Times 0 -Exactly -Scope It
        Assert-MockCalled Invoke-WebRequest -Times 0 -Exactly -Scope It
        Assert-MockCalled Initialize-JindaUploadTailscale -Times 0 -Exactly -Scope It
        Assert-MockCalled Invoke-JindaChildProcess -Times 0 -Exactly -Scope It
        Assert-MockCalled Repair-JindaWinGet -Times 0 -Exactly -Scope It
        Assert-MockCalled Get-JindaSetupOptions -Times 0 -Exactly -Scope It
    }

    It 'skips installer validation, execution and repair when apps are declined' {
        Mock Get-JindaSetupOptions {
            [pscustomobject]@{ InstallEssentialApps = $false; InstallOptionalApps = $false; RemoteDesktop = $true; PowerShellRemoting = $false; OpenSSH = $false; LanIPAddress = '10.20.30.40' }
        }
        Invoke-JindaInitialization -RepairWinGet | Should Be 0
        $script:initLaunches.Count | Should Be 1
        $script:initLaunches[0].Path | Should Match 'set-windows-english.ps1$'
        ($script:initLaunches[0].Arguments -join ' ') | Should Be '-Keyboard USInternational -EnableRemoteDesktop -LanIPAddress 10.20.30.40'
        [bool]$script:initLaunches[0].NonInteractive | Should Be $true
        Assert-MockCalled Test-Path -Times 0 -Exactly -Scope It -ParameterFilter { $LiteralPath -like '*install-software.ps1' }
        Assert-MockCalled Test-Path -Times 0 -Exactly -Scope It -ParameterFilter { $LiteralPath -like '*skip-apps.conf' }
        Assert-MockCalled Repair-JindaWinGet -Times 0 -Exactly -Scope It
    }

    It 'can enable only SSH without app installation or WinGet repair' {
        Mock Get-JindaSetupOptions {
            [pscustomobject]@{ InstallEssentialApps = $false; InstallOptionalApps = $false; RemoteDesktop = $false; PowerShellRemoting = $false; OpenSSH = $true; LanIPAddress = '10.20.30.40' }
        }
        Invoke-JindaInitialization -RepairWinGet | Should Be 0
        $script:initLaunches.Count | Should Be 2
        $script:initLaunches[0].Path | Should Match 'install-software.ps1$'
        ($script:initLaunches[0].Arguments -join ' ') |
            Should Match '^-EnableOpenSSH -LanIPAddress 10\.20\.30\.40 -SshPublicKey ssh-ed25519 [A-Za-z0-9+/]{68} salon-oss-admin -SkipApps$'
        ($script:initLaunches[1].Arguments -join ' ') | Should Be '-Keyboard USInternational'
        Assert-MockCalled Repair-JindaWinGet -Times 0 -Exactly -Scope It
        Assert-MockCalled Test-Path -Times 1 -Exactly -Scope It -ParameterFilter { $LiteralPath -like '*skip-apps.conf' }
    }

    It 'runs only the OpenSSH worker for an exclusive OpenSSH plan' {
        $options = [pscustomobject]@{ OnlyStep = 'OpenSSH'; OpenSSH = $true; LanIPAddress = '10.20.30.40' }
        Invoke-JindaInitialization -SetupOptions $options | Should Be 0
        $script:initLaunches.Count | Should Be 1
        $script:initLaunches[0].Path | Should Match 'install-software\.ps1$'
        ($script:initLaunches[0].Arguments -join ' ') | Should Match '-EnableOpenSSH .* -SkipApps -SelectedStepsOnly$'
    }

    It 'configures RDP and WinRM before a separate OpenSSH install and preserves its restart code' {
        $script:initExitCodes = @(0, 0, 3010)
        $options = [pscustomobject]@{
            InstallEssentialApps = $true; OpenSSH = $true; RemoteDesktop = $true
            PowerShellRemoting = $true; LanIPAddress = '10.20.30.40'
        }
        Invoke-JindaInitialization -SetupOptions $options -SshPublicKey 'ssh-ed25519 example-key' | Should Be 3010
        $script:initLaunches.Count | Should Be 3
        $script:initLaunches[0].Path | Should Match 'install-software\.ps1$'
        $script:initLaunches[0].Arguments -contains '-EnableOpenSSH' | Should Be $false
        $script:initLaunches[1].Path | Should Match 'set-windows-english\.ps1$'
        ($script:initLaunches[1].Arguments -join ' ') | Should Match '-EnableRemoteDesktop -EnableWinRM -LanIPAddress 10\.20\.30\.40'
        $script:initLaunches[2].Path | Should Match 'install-software\.ps1$'
        ($script:initLaunches[2].Arguments -join ' ') | Should Be '-EnableOpenSSH -LanIPAddress 10.20.30.40 -SshPublicKey ssh-ed25519 example-key -SkipApps -SelectedStepsOnly'
    }

    It 'passes SSH opt-in to the installer alongside ordinary apps' {
        Mock Get-JindaSetupOptions {
            [pscustomobject]@{ InstallEssentialApps = $true; InstallOptionalApps = $true; RemoteDesktop = $false; PowerShellRemoting = $false; OpenSSH = $true; LanIPAddress = '10.20.30.40' }
        }
        Invoke-JindaInitialization | Should Be 0
        ($script:initLaunches[0].Arguments -join ' ') |
            Should Match '^-EnableOpenSSH -LanIPAddress 10\.20\.30\.40 -SshPublicKey ssh-ed25519 [A-Za-z0-9+/]{68} salon-oss-admin$'
    }

    It 'uses an explicitly supplied key in place of the salon key' {
        Mock Get-JindaSetupOptions {
            [pscustomobject]@{ InstallEssentialApps = $false; InstallOptionalApps = $false; RemoteDesktop = $false; PowerShellRemoting = $false; OpenSSH = $true; LanIPAddress = '10.20.30.40' }
        }
        $publicKey = 'ssh-ed25519 example-key salon pc'
        Invoke-JindaInitialization -SshPublicKey $publicKey | Should Be 0
        $script:initLaunches[0].Arguments[3] | Should Be '-SshPublicKey'
        $script:initLaunches[0].Arguments[4] | Should Be $publicKey
    }

    It 'rejects a missing installer before an SSH-only run' {
        Mock Get-JindaSetupOptions {
            [pscustomobject]@{ InstallEssentialApps = $false; InstallOptionalApps = $false; RemoteDesktop = $false; PowerShellRemoting = $false; OpenSSH = $true; LanIPAddress = '' }
        }
        Mock Test-Path { $LiteralPath -notlike '*install-software.ps1' }
        { Invoke-JindaInitialization } | Should Throw 'Incomplete script package'
        $script:initLaunches.Count | Should Be 0
    }

    It 'passes both remote choices and the selected LAN to configuration' {
        Mock Get-JindaSetupOptions {
            [pscustomobject]@{
                InstallEssentialApps = $true; InstallOptionalApps = $false
                RemoteDesktop = $true; PowerShellRemoting = $true
                OpenSSH = $false; RemoveBundledApps = $false
                LanIPAddress = '10.20.30.40'; LanInterfaceAlias = 'Ethernet'; LanPrefixLength = 24
            }
        }
        Invoke-JindaInitialization -WindowsHelloStatus 'Settings opened' | Should Be 0
        ($script:initLaunches[1].Arguments -join ' ') | Should Be '-Keyboard USInternational -EnableRemoteDesktop -EnableWinRM -LanIPAddress 10.20.30.40 -WindowsLanguageWorker'
        $script:initLaunches[1].Executable | Should Match '\\WindowsPowerShell\\'
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'Setup choices' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq '  Install essential apps: Yes' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq '  Install optional apps: No' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq '  LAN for remote access: Ethernet - 10.20.30.40/24' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq '  Windows Hello: Settings opened' }
    }

    It 'does not download or start anything when initial choices cannot be resolved' {
        Mock Get-JindaSetupOptions { throw 'No LAN available' }
        { Invoke-JindaInitialization } | Should Throw 'No LAN available'
        Assert-MockCalled New-Item -Times 0 -Exactly -Scope It
        Assert-MockCalled Invoke-WebRequest -Times 0 -Exactly -Scope It
        $script:initLaunches.Count | Should Be 0
    }

    It 'offers the MSI before configuring WinRM and skips only WinRM when declined' -TestCases @(
        @{ Answer = $true }
        @{ Answer = $false }
    ) {
        param($Answer)
        $script:msiInstalled = $false
        Mock Get-JindaSetupOptions {
            [pscustomobject]@{ PowerShellRemoting = $true; RemoteDesktop = $true; LanIPAddress = '192.168.50.40' }
        }
        Mock Test-JindaInteractiveConsole { $true }
        Mock Test-JindaSystemPowerShell7 { $script:msiInstalled }
        Mock Read-JindaYesNo { $Answer }
        Mock Install-JindaWinRMPowerShell7 { $script:msiInstalled = $true; 0 }
        Invoke-JindaInitialization | Should Be 0
        $script:initLaunches.Count | Should Be 1
        ($script:initLaunches[0].Arguments -contains '-EnableRemoteDesktop') | Should Be $true
        ($script:initLaunches[0].Arguments -contains '-EnableWinRM') | Should Be $Answer
        $script:msiInstalled | Should Be $Answer
    }

}

# Exercise the real parameter binding and entry-point statements without exiting the test host.
$initAst = [Management.Automation.Language.Parser]::ParseFile((Join-Path (Split-Path -Parent $PSScriptRoot) 'init.ps1'), [ref]$null, [ref]$null)
$entryStatements = $initAst.EndBlock.Statements[-1].Clauses[0].Item2.Statements
$entryBody = ($entryStatements | Where-Object { $_ -isnot [Management.Automation.Language.ExitStatementAst] } | ForEach-Object { $_.Extent.Text }) -join "`n"
$script:initEntry = [scriptblock]::Create("[CmdletBinding(SupportsShouldProcess = `$true)]`n" + $initAst.ParamBlock.Extent.Text + "`n" + $entryBody.Replace('$PSCommandPath', "'C:\Test Folder\init.ps1'"))

Describe 'Initialization collects the plan before changing the desktop and preserves it over UAC' {
    BeforeEach {
        $script:entryPlan = [pscustomobject]@{
            OnlyStep = ''; DisableRecommendationsAndOffers = $true
            RemoveUserDiscord = $true; WindowsHelloPin = $true; OpenSSH = $true
            RegisterWinGet = $false; LanIPAddress = '10.20.30.40'
        }
        $script:entryEvents = New-Object 'System.Collections.Generic.List[string]'
        $script:relayedArguments = @()
        Mock Invoke-JindaLogUploadPreparation { $script:entryEvents.Add('prepare-upload'); 0 }
        Mock Get-JindaSetupOptions { $script:entryEvents.Add('choices'); $script:entryPlan }
        Mock Resolve-JindaSetupDependencies { $script:entryEvents.Add('dependencies') }
        Mock Set-JindaSetupLan { $script:entryEvents.Add('lan') }
        Mock New-Item {}
        Mock Start-Transcript { $script:entryEvents.Add('transcript') }
        Mock Stop-Transcript {}
        Mock Publish-JindaSetupLog {}
        Mock Publish-JindaStartupLog { $script:entryEvents.Add('publish-startup') }
        Mock Disable-JindaRecommendationsAndOffers { $script:entryEvents.Add('privacy') }
        Mock Uninstall-JindaDiscord { $script:entryEvents.Add('discord') }
        Mock Invoke-JindaWindowsHelloPinSetup { $script:entryEvents.Add('pin'); 'Settings opened' }
        Mock Invoke-JindaInitialization { 0 }
        Mock Write-JindaRemoteAccessSummary { $script:entryEvents.Add('summary') }
        Mock Get-JindaPowerShell { 'C:\Program Files\PowerShell\7\pwsh.exe' }
        Mock Get-JindaCurrentPowerShell { 'C:\Program Files\PowerShell\7\pwsh.exe' }
        Mock Test-JindaAdministrator { $false }
        Mock Invoke-JindaChildProcess { $script:relayedArguments = $ScriptArguments; $script:entryEvents.Add('elevate'); 0 }
    }

    It 'installs Remote Computer ID for the original account in an exclusive run' {
        $script:entryPlan = [pscustomobject]@{ OnlyStep = 'InstallRemoteComputerId'; InstallRemoteComputerId = $true }
        Mock Install-JindaRemoteComputerId { $script:entryEvents.Add('computer-id') }
        & $script:initEntry -InstallRemoteComputerId Yes
        Assert-MockCalled Get-JindaSetupOptions -Times 1 -Exactly -Scope It -ParameterFilter { $InstallRemoteComputerId -eq 'Yes' }
        ($script:entryEvents -join ',') | Should Be 'prepare-upload,transcript,choices,dependencies,lan,computer-id,summary,elevate'
        Assert-MockCalled Invoke-JindaChildProcess -Times 1 -Exactly -Scope It -ParameterFilter {
            $ScriptArguments -contains 'Publish' -and $ScriptArguments -notcontains '-SetupPlan'
        }
    }

    It 'prepares uploads before the choices, even with a legacy Tailscale No parameter' {
        Mock Write-Host {}
        Mock Get-JindaPowerShellRuntimeDescription { 'Windows PowerShell 5.1.26100.9711 (built into Windows)' }
        & $script:initEntry -InstallTailscale No -RepairWinGet -Keyboard US
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter {
            $Object -eq '[START] init.ps1 | Windows PowerShell 5.1.26100.9711 (built into Windows) | setup entry'
        }
        ($script:entryEvents -join ',') | Should Be 'prepare-upload,transcript,choices,dependencies,lan,privacy,discord,pin,elevate'
        Assert-MockCalled Get-JindaSetupOptions -Times 1 -Exactly -Scope It -ParameterFilter { $IncludeStartup }
        ($script:relayedArguments -contains '-RepairWinGet') | Should Be $true
        ($script:relayedArguments -contains '-RuntimeReady') | Should Be $true
        ($script:relayedArguments -contains '-StartupLogPath') | Should Be $true
        $planIndex = [Array]::IndexOf($script:relayedArguments, '-SetupPlan') + 1
        $decoded = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($script:relayedArguments[$planIndex])) | ConvertFrom-Json
        $decoded.OpenSSH | Should Be $true
        $decoded.LanIPAddress | Should Be '10.20.30.40'
        ($script:relayedArguments -contains 'Settings opened') | Should Be $true
    }

    It 'rehydrates the plan after relaunch without asking or repeating desktop work' {
        Mock Test-JindaAdministrator { $true }
        Mock Write-Host {}
        $encoded = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($script:entryPlan | ConvertTo-Json -Compress)))
        & $script:initEntry -RuntimeReady -SetupPlan $encoded -RepairWinGet -Keyboard US -WindowsHelloStatus 'Settings opened' -StartupLogPath 'C:\Users\Nuc\AppData\Local\JindaOperations\Logs\init-startup-20261216-120000-456.log'
        ($script:entryEvents -join ',') | Should Be 'publish-startup,transcript,summary'
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -like 'Jinda init * | Last modified: *' }
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -like '[[]START] init.ps1 | *PowerShell * | administrator' }
        Assert-MockCalled Invoke-JindaInitialization -Times 1 -Exactly -Scope It -ParameterFilter {
            $SetupOptions.OpenSSH -and $SetupOptions.LanIPAddress -eq '10.20.30.40' -and
            $Keyboard -eq 'US' -and $RepairWinGet -and $WindowsHelloStatus -eq 'Settings opened'
        }
    }

    It 'writes the summary even if the administrator worker fails' {
        Mock Test-JindaAdministrator { $true }
        Mock Invoke-JindaInitialization { throw 'Synthetic initialization error' }
        Mock Write-Host {}
        $encoded = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($script:entryPlan | ConvertTo-Json -Compress)))
        & $script:initEntry -RuntimeReady -SetupPlan $encoded
        ($script:entryEvents -join ',') | Should Be 'transcript,summary'
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter { $Object -eq 'ERROR: Synthetic initialization error' }
        Assert-MockCalled Publish-JindaSetupLog -Times 1 -Exactly -Scope It
    }

    It 'skips planning and all side effects in WhatIf mode' {
        & $script:initEntry -WhatIf
        $script:entryEvents.Count | Should Be 0
        Assert-MockCalled Invoke-JindaChildProcess -Times 0 -Exactly -Scope It
        Assert-MockCalled Publish-JindaSetupLog -Times 0 -Exactly -Scope It
    }

    It 'uploads a user-only run without launching the administrator setup worker' {
        Set-JindaOnlyStep -Options $script:entryPlan -Step DisableRecommendationsAndOffers
        & $script:initEntry -RepairWinGet
        ($script:entryEvents -join ',') | Should Be 'prepare-upload,transcript,choices,dependencies,lan,privacy,summary,elevate'
        Assert-MockCalled Invoke-JindaChildProcess -Times 1 -Exactly -Scope It -ParameterFilter {
            $ScriptArguments -contains 'Publish' -and $ScriptArguments -contains '-StartupLogPath' -and $ScriptArguments -notcontains '-SetupPlan'
        }
    }

    It 'preserves a late O across UAC without running earlier desktop selections' {
        Mock Resolve-JindaSetupDependencies {
            $script:entryEvents.Add('dependencies')
            Set-JindaOnlyStep -Options $Options -Step OpenSSH
        }
        & $script:initEntry -RepairWinGet
        ($script:entryEvents -join ',') | Should Be 'prepare-upload,transcript,choices,dependencies,lan,elevate'
        $planIndex = [Array]::IndexOf($script:relayedArguments, '-SetupPlan') + 1
        $decoded = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($script:relayedArguments[$planIndex])) | ConvertFrom-Json
        $decoded.OnlyStep | Should Be 'OpenSSH'
        $decoded.DisableRecommendationsAndOffers | Should Be $false
        ($script:relayedArguments -contains '-RepairWinGet') | Should Be $false
        Assert-MockCalled Publish-JindaSetupLog -Times 0 -Exactly -Scope It
    }

    It 'uploads the startup transcript when setup choices fail before the worker' {
        Mock Test-JindaAdministrator { $true }
        Mock Get-JindaSetupOptions { throw 'Choice handling failed' }
        & $script:initEntry
        ($script:entryEvents -join ',') | Should Be 'prepare-upload,transcript,publish-startup'
        Assert-MockCalled Invoke-JindaInitialization -Times 0 -Exactly -Scope It
    }

    It 'still logs and continues to the setup choices when upload preparation fails' {
        Mock Invoke-JindaLogUploadPreparation { throw 'Test Tailscale failure' }
        Mock Write-Warning {}
        & $script:initEntry
        ($script:entryEvents -join ',') | Should Be 'transcript,choices,dependencies,lan,privacy,discord,pin,elevate'
        Assert-MockCalled Write-Warning -Times 1 -Exactly -Scope It -ParameterFilter { $Message -like '*Test Tailscale failure*' }
    }
}

Describe 'DS218 preparation worker' {
    BeforeEach {
        $script:preparationEvents = New-Object 'System.Collections.Generic.List[string]'
        Mock Test-JindaAdministrator { $true }
        Mock Get-JindaPowerShell { 'C:\pwsh.exe' }
        Mock Get-JindaCurrentPowerShell { 'C:\pwsh.exe' }
        Mock New-Item {}
        Mock Start-Transcript { $script:preparationEvents.Add('start-log') }
        Mock Initialize-JindaUploadTailscale { $script:preparationEvents.Add('tailscale'); 3010 }
        Mock Get-JindaUploadCredential {
            [pscredential]::new('demo-test', (ConvertTo-SecureString 'mock-password' -AsPlainText -Force))
        }
        Mock Stop-Transcript { $script:preparationEvents.Add('close-log') }
        Mock Publish-JindaSetupLog { $script:preparationEvents.Add('publish') }
    }

    It 'prepares Tailscale when the upload endpoint is unreachable and publishes the closed transcript' {
        Mock Test-JindaLogEndpoint { $false }
        Invoke-JindaLogUploadPreparation -ScriptPath 'C:\init.ps1' -Build 'test build' | Should Be 3010
        ($script:preparationEvents -join ',') | Should Be 'start-log,tailscale,close-log,publish'
        Assert-MockCalled Publish-JindaSetupLog -Times 1 -Exactly -Scope It -ParameterFilter {
            $Path -like '*\init-upload-*.log'
        }
    }

    It 'skips Tailscale startup when the DS218 already answers over HTTPS' {
        Mock Test-JindaLogEndpoint { $true }
        Invoke-JindaLogUploadPreparation -ScriptPath 'C:\init.ps1' -Build 'test build' | Should Be 0
        ($script:preparationEvents -join ',') | Should Be 'start-log,close-log,publish'
        Assert-MockCalled Initialize-JindaUploadTailscale -Times 0 -Exactly -Scope It
    }

    It 'reports missing provisioning before attempting Tailscale preparation' {
        Mock Get-JindaUploadCredential {}
        Mock Test-JindaLogEndpoint { $true }
        Mock Write-Host {}
        Invoke-JindaLogUploadPreparation -ScriptPath 'C:\init.ps1' -Build 'test build' | Should Be 1
        ($script:preparationEvents -join ',') | Should Be 'start-log,close-log,publish'
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter {
            $Object -like '*Set-JindaMachineUploadCredential*'
        }
        Assert-MockCalled Test-JindaLogEndpoint -Times 0 -Exactly -Scope It
        Assert-MockCalled Initialize-JindaUploadTailscale -Times 0 -Exactly -Scope It
    }
}

Describe 'Remote access summary' {
    BeforeEach {
        $script:summaryLines = New-Object 'System.Collections.Generic.List[string]'
        Mock Write-Host { $script:summaryLines.Add([string]$Object) }
        Mock Write-Warning { $script:summaryLines.Add([string]$Message) }
        Mock Get-CimInstance {
            [pscustomobject]@{ Name = 'TermService'; State = 'Running'; StartMode = 'Auto'; ProcessId = 210 }
            [pscustomobject]@{ Name = 'sshd'; State = 'Running'; StartMode = 'Auto'; ProcessId = 220 }
            [pscustomobject]@{ Name = 'WinRM'; State = 'Running'; StartMode = 'Auto'; ProcessId = 230 }
        }
        Mock Get-NetTCPConnection {
            [pscustomobject]@{ LocalAddress = '0.0.0.0'; LocalPort = 3390; OwningProcess = 210 }
            [pscustomobject]@{ LocalAddress = '::'; LocalPort = 2222; OwningProcess = 220 }
            [pscustomobject]@{ LocalAddress = '0.0.0.0'; LocalPort = 22; OwningProcess = 999 }
            [pscustomobject]@{ LocalAddress = '0.0.0.0'; LocalPort = 5985; OwningProcess = 4 }
        }
        Mock Get-NetUDPEndpoint {
            [pscustomobject]@{ LocalAddress = '::'; LocalPort = 3390; OwningProcess = 210 }
        }
        Mock Get-ItemPropertyValue { 3390 }
        Mock Get-WSManInstance {
            [pscustomobject]@{ Enabled = 'true'; Transport = 'HTTPS'; Port = 5987; ListeningOn = @('192.168.52.44, 100.92.8.12', '::1') }
            [pscustomobject]@{ Enabled = 'false'; Transport = 'HTTP'; Port = 5985; ListeningOn = @('192.168.52.44') }
        }
        Mock Get-NetFirewallRule {}
    }

    It 'shows the actual RDP and SSH sockets and the enabled WinRM listening addresses' {
        Write-JindaRemoteAccessSummary
        $summary = $script:summaryLines -join [Environment]::NewLine
        $summary | Should Match 'RDP \(TermService\) - Running'
        $summary | Should Match 'OpenSSH \(sshd\) - Running'
        $summary | Should Match 'WinRM \(WinRM\) - Running'
        $summary | Should Match 'TCP 0\.0\.0\.0:3390'
        $summary | Should Match 'UDP \[::\]:3390'
        $summary | Should Match 'TCP \[::\]:2222'
        $summary | Should Match 'TCP/HTTPS 192\.168\.52\.44:5987'
        $summary | Should Match 'TCP/HTTPS 100\.92\.8\.12:5987'
        $summary | Should Match 'TCP/HTTPS \[::1\]:5987'
        $summary | Should Not Match ':22\b|:5985\b'
    }

    It 'prints the enforcement status and scope of the matching effective rules' {
        Mock Get-NetFirewallRule {
            $definitions = @(
                @{ Name = 'OpenSSH-Server-In-TCP'; Enabled = 'True'; Action = 'Allow'; Profile = 'Any'; EnforcementStatus = 'Full' }
                @{ Name = 'RemoteDesktop-UserMode-In-TCP'; Enabled = 'False'; Action = 'Allow'; Profile = 'Private'; EnforcementStatus = 'DisabledObject' }
                @{ Name = 'Unrelated-Rule'; Enabled = 'True'; Action = 'Allow'; Profile = 'Any'; EnforcementStatus = 'Full' }
            )
            foreach ($definition in $definitions) {
                $rule = [Microsoft.Management.Infrastructure.CimInstance]::new('JindaTestFirewallRule')
                Add-Member -InputObject $rule -NotePropertyMembers $definition
                $rule.PSObject.TypeNames.Insert(0, 'Microsoft.Management.Infrastructure.CimInstance#root/standardcimv2/MSFT_NetFirewallRule')
                $rule
            }
        }
        Mock Get-NetFirewallAddressFilter {
            [pscustomobject]@{ LocalAddress = '192.168.52.44'; RemoteAddress = @('10.6.0.0/24', '100.92.8.12') }
        }
        Mock Get-NetFirewallPortFilter { [pscustomobject]@{ Protocol = 'TCP'; LocalPort = '22' } }
        Mock Get-NetFirewallInterfaceFilter { [pscustomobject]@{ InterfaceAlias = 'Ethernet' } }
        Write-JindaRemoteAccessSummary
        $summary = $script:summaryLines -join [Environment]::NewLine
        $summary | Should Match 'OpenSSH-Server-In-TCP \| enabled True \| Allow \| profile Any \| enforcement Full'
        $summary | Should Match 'RemoteDesktop-UserMode-In-TCP \| enabled False \| Allow \| profile Private \| enforcement DisabledObject'
        $summary | Should Match 'TCP 22 \| interface Ethernet \| local 192\.168\.52\.44 \| remote 10\.6\.0\.0/24, 100\.92\.8\.12'
        $summary | Should Not Match 'Unrelated-Rule'
        Assert-MockCalled Get-NetFirewallRule -Times 1 -Exactly -Scope It -ParameterFilter {
            $PolicyStore -eq 'ActiveStore' -and $Direction -eq 'Inbound'
        }
    }

    It 'reports stopped or missing services and keeps going without WinRM read permissions' {
        Mock Get-CimInstance {
            [pscustomobject]@{ Name = 'TermService'; State = 'Stopped'; StartMode = 'Manual'; ProcessId = 0 }
            [pscustomobject]@{ Name = 'WinRM'; State = 'Running'; StartMode = 'Auto'; ProcessId = 230 }
        }
        Mock Get-WSManInstance { throw 'Access is denied' }
        Write-JindaRemoteAccessSummary
        $summary = $script:summaryLines -join [Environment]::NewLine
        $summary | Should Match 'RDP \(TermService\) - Stopped'
        $summary | Should Match 'OpenSSH \(sshd\) - not installed'
        $summary | Should Match 'Could not read WinRM listener configuration: Access is denied'
        $summary | Should Match 'TCP 0\.0\.0\.0:5985'
        $summary | Should Match 'No matching inbound rules found'
        $summary | Should Not Match ':3390\b|:2222\b'
    }
}

Describe 'Recommendations and offers registry settings' {
    It 'writes only the expected current-user DWORD values' {
        $script:privacyValues = @{}
        Mock Test-Path { $true } -ParameterFilter { $LiteralPath -like 'HKCU:*' }
        Mock New-ItemProperty {
            if ($Path -notlike 'HKCU:*' -or $PropertyType -ne 'DWord') { throw 'Unexpected registry target or type' }
            $script:privacyValues[$Name] = $Value
        }
        Disable-JindaRecommendationsAndOffers
        $expected = @{
            TailoredExperiencesWithDiagnosticDataEnabled = 0
            HttpAcceptLanguageOptOut = 1
            Start_TrackProgs = 0
            EnableAccountNotifications = 0
            'SubscribedContent-338393Enabled' = 0
            'SubscribedContent-353694Enabled' = 0
            'SubscribedContent-353696Enabled' = 0
            'SubscribedContent-353698Enabled' = 0
            Enabled = 0
        }
        $script:privacyValues.Count | Should Be $expected.Count
        foreach ($name in $expected.Keys) {
            $script:privacyValues.ContainsKey($name) | Should Be $true
            $script:privacyValues[$name] | Should Be $expected[$name]
        }
    }
}

Describe 'DS218 transcript publication' {
    BeforeEach {
        Mock Get-JindaUploadCredential {
            [pscredential]::new('demo-test', (ConvertTo-SecureString 'mock-password' -AsPlainText -Force))
        }
        Mock Get-NetIPAddress {}
        Mock Get-Credential { throw 'Unexpected credential prompt' }
        Mock Set-JindaMachineUploadCredential {}
    }

    It 'includes the Windows computer name and addresses in a distinct filename' {
        Mock Get-NetIPAddress { [pscustomobject]@{ IPAddress = '192.168.52.44'; AddressState = 'Preferred' } }
        Mock Send-JindaSetupLog {}
        Publish-JindaSetupLog -Path 'C:\Temp\init.log'
        Assert-MockCalled Send-JindaSetupLog -Times 1 -Exactly -Scope It -ParameterFilter {
            $Path -eq 'C:\Temp\init.log' -and $Name -like "$env:COMPUTERNAME-192.168.52.44-*-init.log"
        }
    }

    It 'reports a failed HTTPS upload without failing setup and points to the local file' {
        Mock Get-NetIPAddress {}
        Mock Send-JindaSetupLog { throw 'Network unavailable' }
        Mock Write-Warning {}
        Publish-JindaSetupLog -Path 'C:\Temp\init.log'
        Assert-MockCalled Write-Warning -Times 1 -Exactly -Scope It -ParameterFilter { $Message -like '*Local copy: C:\Temp\init.log*' }
    }

    It 'keeps the log locally when the PC is not provisioned without asking for credentials' {
        Mock Get-JindaUploadCredential {}
        Mock Send-JindaSetupLog {}
        Mock Write-Warning {}
        Publish-JindaSetupLog -Path 'C:\Temp\init.log'
        Assert-MockCalled Send-JindaSetupLog -Times 0 -Exactly -Scope It
        Assert-MockCalled Get-Credential -Times 0 -Exactly -Scope It
        Assert-MockCalled Write-Warning -Times 1 -Exactly -Scope It -ParameterFilter { $Message -like '*C:\Temp\init.log*' }
    }

    It 'uses the existing device credential during preparation without prompting' {
        Mock Send-JindaSetupLog {}
        Publish-JindaSetupLog -Path 'C:\Temp\init-upload.log'
        Assert-MockCalled Send-JindaSetupLog -Times 1 -Exactly -Scope It -ParameterFilter { $Credential.UserName -eq 'demo-test' }
        Assert-MockCalled Get-Credential -Times 0 -Exactly -Scope It
        Assert-MockCalled Set-JindaMachineUploadCredential -Times 0 -Exactly -Scope It
    }

    It 'keeps the transcript after HTTP 401 without prompting or replacing the stored credential' {
        Mock Send-JindaSetupLog { throw [UnauthorizedAccessException]::new('HTTP 401') }
        Mock Write-Warning {}
        Publish-JindaSetupLog -Path 'C:\Temp\init-upload.log'
        Assert-MockCalled Send-JindaSetupLog -Times 1 -Exactly -Scope It
        Assert-MockCalled Get-Credential -Times 0 -Exactly -Scope It
        Assert-MockCalled Set-JindaMachineUploadCredential -Times 0 -Exactly -Scope It
        Assert-MockCalled Write-Warning -Times 1 -Exactly -Scope It -ParameterFilter { $Message -like '*Local copy: C:\Temp\init-upload.log*HTTP 401*' }
    }
}

Describe 'Win11Debloat launcher' {
    It 'starts Windows PowerShell in a separate window without waiting' {
        Mock Get-JindaWindowsPowerShell { 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe' }
        Mock Start-Process {}
        Mock Write-Host {}
        Start-JindaWin11Debloat
        Assert-MockCalled Start-Process -Times 1 -Exactly -Scope It -ParameterFilter {
            $FilePath -like '*\WindowsPowerShell\v1.0\powershell.exe' -and $WindowStyle -eq 'Normal' -and
            -not $Wait -and -not $NoNewWindow -and $ArgumentList -contains '-EncodedCommand' -and
            $ArgumentList -notcontains '-NonInteractive'
        }
    }
}

function Invoke-JindaTestLogCurl {
    $script:logCurlConfiguration = @($input)
    $script:logCurlArguments = $args
    $global:LASTEXITCODE = $script:logCurlExitCode
    $script:logCurlStatus
}

Describe 'DS218 HTTPS setup log upload' {
    BeforeEach {
        $script:logCurlExitCode = 0
        $script:logCurlStatus = '201'
        Mock Get-Command { [pscustomobject]@{ Source = 'Invoke-JindaTestLogCurl' } } -ParameterFilter { $Name -eq 'curl.exe' }
    }

    It 'provides Basic authentication through stdin and validates the endpoint result' {
        Mock Test-JindaAdministrator { $false }
        Mock Test-Path { $true } -ParameterFilter { $LiteralPath -like '*JindaLogs.credential.xml' }
        Mock Import-Clixml {
            [pscredential]::new('demo-test', (ConvertTo-SecureString 'mock-password' -AsPlainText -Force))
        }
        Send-JindaSetupLog -Path 'C:\Temp\init.log' -Name 'DEMO-test.log'
        $script:logCurlConfiguration[0] | Should Be 'header = "Authorization: Basic ZGVtby10ZXN0Om1vY2stcGFzc3dvcmQ="'
        ($script:logCurlArguments -join ' ') | Should Not Match 'mock-password|ZGVtby'
        ($script:logCurlArguments -join ' ') | Should Match 'https://jinda-logs\.ds218ac\.synology\.me/'
        ($script:logCurlArguments -contains '--insecure') | Should Be $false
    }

    It 'checks the upload endpoint over HTTPS without sending a credential or uploading a file' {
        $script:logCurlStatus = '405'
        Test-JindaLogEndpoint | Should Be $true
        ($script:logCurlArguments -contains '--head') | Should Be $true
        ($script:logCurlArguments -contains 'jinda-logs.ds218ac.synology.me:443:100.111.212.67') | Should Be $true
        ($script:logCurlArguments -contains 'https://jinda-logs.ds218ac.synology.me/') | Should Be $true
        ($script:logCurlArguments -join ' ') | Should Not Match 'Authorization|--config|--data-binary|--insecure'
        $script:logCurlConfiguration.Count | Should Be 0
    }

    It 'requires the expected response and a successful TLS connection' {
        $script:logCurlStatus = '404'
        Test-JindaLogEndpoint | Should Be $false
        $script:logCurlStatus = '405'
        $script:logCurlExitCode = 60
        Test-JindaLogEndpoint | Should Be $false
    }
}

Describe 'DS218 device provisioning without an installer prompt' {
    It 'restricts the device key and reads a machine-encrypted credential without a user file' {
        $script:encryptedUpload = $null
        Mock Test-JindaAdministrator { $true }
        Mock Test-Path { $true } -ParameterFilter { $LiteralPath -eq 'HKLM:\SOFTWARE\JindaLogsUpload' }
        Mock Set-JindaMachineUploadCredentialAcl {}
        Mock New-ItemProperty { $script:encryptedUpload = $Value } -ParameterFilter {
            $LiteralPath -eq 'HKLM:\SOFTWARE\JindaLogsUpload' -and $PropertyType -eq 'Binary'
        }
        Mock Get-ItemPropertyValue { return ,$script:encryptedUpload } -ParameterFilter { $LiteralPath -eq 'HKLM:\SOFTWARE\JindaLogsUpload' }
        $credential = [pscredential]::new('demo-test', (ConvertTo-SecureString 'mock-password' -AsPlainText -Force))
        Set-JindaMachineUploadCredential -Credential $credential
        Assert-MockCalled Set-JindaMachineUploadCredentialAcl -Times 1 -Exactly -Scope It -ParameterFilter {
            $AclObject.AreAccessRulesProtected -and
            (($AclObject.GetAccessRules($true, $false, [Security.Principal.SecurityIdentifier]) |
                ForEach-Object { $_.IdentityReference.Value } | Sort-Object) -join ',') -eq 'S-1-5-18,S-1-5-32-544'
        }
        [Text.Encoding]::UTF8.GetString($script:encryptedUpload) | Should Not Match 'mock-password'
        $saved = Get-JindaUploadCredential
        $saved.UserName | Should Be 'demo-test'
        $saved.GetNetworkCredential().Password | Should Be 'mock-password'
    }
}

Describe 'Tailscale MSI validation' {
    It 'refuses to execute a download if the hash differs from the published checksum' {
        Mock Save-JindaDownloadWithProgress {}
        Mock Get-FileHash { [pscustomobject]@{ Hash = 'invalid' } }
        Mock Invoke-JindaMsiWithProgress {}
        Mock Write-Host {}
        { Install-JindaTailscaleClient } | Should Throw 'published SHA-256'
        Assert-MockCalled Invoke-JindaMsiWithProgress -Times 0 -Exactly -Scope It
    }
}

Describe 'PowerShell 7.6 LTS MSI for WinRM' {
    BeforeEach {
        $script:winrmMsiInstalled = $false
        Mock Test-JindaSystemPowerShell7 { $script:winrmMsiInstalled }
        Mock Save-JindaDownloadWithProgress {}
        Mock Get-FileHash {
            $architecture = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
            $hash = if ($architecture -eq 'ARM64') {'ACB5B9C62D4EE060A62421E6FB1E862707A34AE1E850F989691F0FC3477AA72B'}
                else {'630C66F5D33CC658B30A3D1DF597DA9A02324A8704F4A912D20A99A09AB9DB87'}
            [pscustomobject]@{ Hash = $hash }
        }
        Mock Invoke-JindaMsiWithProgress { $script:winrmMsiInstalled = $true; 0 }
        Mock Test-Path { $false }
    }

    It 'installs the verified Microsoft release for the machine and delegates WinRM configuration to the worker' {
        Install-JindaWinRMPowerShell7 | Should Be 0
        Assert-MockCalled Save-JindaDownloadWithProgress -Times 1 -Exactly -Scope It -ParameterFilter {
            $Uri.AbsoluteUri -match '^https://github\.com/PowerShell/PowerShell/releases/download/v7\.6\.11/PowerShell-7\.6\.11-win-(x64|arm64)\.msi$'
        }
        Assert-MockCalled Invoke-JindaMsiWithProgress -Times 1 -Exactly -Scope It -ParameterFilter {
            $Properties -eq 'ALLUSERS=1 ENABLE_PSREMOTING=0'
        }
    }

    It 'does not try to install an MSI with an unexpected digest' {
        Mock Get-FileHash { [pscustomobject]@{ Hash = 'invalid' } }
        { Install-JindaWinRMPowerShell7 } | Should Throw 'SHA-256 published by Microsoft'
        Assert-MockCalled Invoke-JindaMsiWithProgress -Times 0 -Exactly -Scope It
    }

    It 'does not report success until the MSI runtime is available' {
        Mock Invoke-JindaMsiWithProgress { 0 }
        { Install-JindaWinRMPowerShell7 } | Should Throw 'was not detected'
    }

    It 'propagates restart required without trying to use PowerShell before the restart' {
        Mock Invoke-JindaMsiWithProgress { 3010 }
        Install-JindaWinRMPowerShell7 | Should Be 3010
        Assert-MockCalled Test-JindaSystemPowerShell7 -Times 1 -Exactly -Scope It
    }
}

function Get-JindaTailscaleStatus {
    param([string]$Path)
    throw 'Tailscale status must be mocked in init tests.'
}

function Invoke-JindaTailscaleCli {
    param([string]$Path, [string[]]$Arguments)
    throw 'Tailscale commands must be mocked in init tests.'
}

function Invoke-JindaTestLtsExecutable {
    $global:LASTEXITCODE = $script:ltsStartupExit
}

Describe 'Remote Computer ID installation' {
    BeforeEach {
        $script:previousLocalAppData = $env:LOCALAPPDATA
        $script:previousAppData = $env:APPDATA
        $env:LOCALAPPDATA = Join-Path $TestDrive ([guid]::NewGuid().ToString('N'))
        $env:APPDATA = Join-Path $env:LOCALAPPDATA 'Roaming'
        Mock Save-JindaDownloadWithProgress { Set-Content -LiteralPath $Path -Value 'fixture' }
        Mock Get-FileHash { [pscustomobject]@{ Hash = 'A4FD897833492389BB505D1E317212DF1900247ABD4AC4C95084EE18C95D31CF' } }
        Mock Test-Path { $true } -ParameterFilter { $LiteralPath -eq 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' }
        Mock New-ItemProperty {}
    }
    AfterEach {
        $env:LOCALAPPDATA = $script:previousLocalAppData
        $env:APPDATA = $script:previousAppData
    }

    It 'starts at sign-in and displays only a single computer name at the bottom right' {
        $configFolder = Join-Path $env:APPDATA 'RemoteComputerID'
        New-Item -Path $configFolder -ItemType Directory -Force | Out-Null
        $config = Join-Path $configFolder 'settings.ini'
        Set-Content -LiteralPath $config -Value @('Text={USERNAME}', 'FontSize=18', 'Position=TopLeft')
        Install-JindaRemoteComputerId
        Install-JindaRemoteComputerId
        $settings = Get-Content -LiteralPath $config
        ($settings -join ',') | Should Be 'FontSize=18,Text={COMPUTERNAME},Position=BottomRight,OnlyInRemote=False,AllScreens=False,Visible=True,AutoUpdate=False'
        $binary = Join-Path $env:LOCALAPPDATA 'Programs\RemoteComputerID\RemoteComputerID.exe'
        (Test-Path -LiteralPath $binary -PathType Leaf) | Should Be $true
        Assert-MockCalled Save-JindaDownloadWithProgress -Times 1 -Exactly -Scope It
        Assert-MockCalled New-ItemProperty -Times 2 -Exactly -Scope It -ParameterFilter {
            $Name -eq 'RemoteComputerID' -and $Value -eq ('"{0}"' -f $binary)
        }
    }

    It 'refuses a download with the wrong checksum before setting up the app' {
        Mock Get-FileHash { [pscustomobject]@{ Hash = 'bad' } }
        { Install-JindaRemoteComputerId } | Should Throw 'does not match the SHA-256'
        Assert-MockCalled New-ItemProperty -Times 0 -Exactly -Scope It
        @(Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Programs\RemoteComputerID') -File).Count | Should Be 0
    }
}

Describe 'PowerShell Store app removal' {
    BeforeEach {
        $script:ltsStartupExit = 0
        $script:storePackageRemoved = $false
        Mock Get-JindaWinRMPowerShellRuntime { [pscustomobject]@{ Path = 'Invoke-JindaTestLtsExecutable' } }
        Mock Get-AppxPackage {
            if (-not $script:storePackageRemoved) {
                [pscustomobject]@{ Version = '7.7.1.0'; IsBundle = $false; PackageFullName = 'Microsoft.PowerShell_7.7.1.0_x64' }
            }
        }
        Mock Remove-AppxPackage { $script:storePackageRemoved = $true }
    }

    It 'removes the stable Store app for every user only after the MSI executable starts' {
        Uninstall-JindaStorePowerShell7
        Assert-MockCalled Remove-AppxPackage -Times 1 -Exactly -Scope It -ParameterFilter {
            $AllUsers -and $Package -eq 'Microsoft.PowerShell_7.7.1.0_x64'
        }
        Assert-MockCalled Get-AppxPackage -Times 2 -Exactly -Scope It -ParameterFilter {
            $AllUsers -and $Name -eq 'Microsoft.PowerShell'
        }
    }

    It 'leaves the Store app available if the LTS executable fails to start' {
        $script:ltsStartupExit = 1
        { Uninstall-JindaStorePowerShell7 } | Should Throw 'did not start successfully'
        Assert-MockCalled Remove-AppxPackage -Times 0 -Exactly -Scope It
    }
}

Describe 'Tailscale sign-in for DS218 uploads' {
    BeforeEach {
        $script:tailStatus = 0
        Mock Test-JindaInteractiveConsole { $true }
        Mock Invoke-JindaTailscaleCli { [pscustomobject]@{ ExitCode = 1 } }
        Mock Start-Process {}
        Mock Start-Sleep {}
        Mock Write-Host {}
    }

    It 'keeps the existing tailnet without opening a browser when connected' {
        Mock Get-JindaTailscaleStatus { [pscustomobject]@{ BackendState = 'Running' } }
        Connect-JindaUploadTailscale -Path 'tailscale.exe'
        Assert-MockCalled Invoke-JindaTailscaleCli -Times 0 -Exactly -Scope It
        Assert-MockCalled Start-Process -Times 0 -Exactly -Scope It
    }

    It 'waits for the Tailscale service to report a usable state on startup' {
        Mock Get-JindaTailscaleStatus {
            $script:tailStatus++
            if ($script:tailStatus -lt 3) { throw 'Tailscale did not report its connection state.' }
            [pscustomobject]@{ BackendState = 'Running' }
        }
        Connect-JindaUploadTailscale -Path 'tailscale.exe'
        Assert-MockCalled Get-JindaTailscaleStatus -Times 3 -Exactly -Scope It
        Assert-MockCalled Start-Sleep -Times 2 -Exactly -Scope It
        Assert-MockCalled Invoke-JindaTailscaleCli -Times 0 -Exactly -Scope It
    }

    It 'opens the official sign-in page and checks for a successful login before returning' {
        Mock Get-JindaTailscaleStatus {
            $script:tailStatus++
            if ($script:tailStatus -ge 3) { return [pscustomobject]@{ BackendState = 'Running' } }
            [pscustomobject]@{ BackendState = 'NeedsLogin'; AuthURL = 'https://login.tailscale.com/a/test' }
        }
        Connect-JindaUploadTailscale -Path 'tailscale.exe' -NewInstall
        Assert-MockCalled Invoke-JindaTailscaleCli -Times 1 -Exactly -Scope It -ParameterFilter {
            ($Arguments -join ' ') -eq 'up --json --timeout=5s --accept-dns=false --accept-routes=false'
        }
        Assert-MockCalled Start-Process -Times 1 -Exactly -Scope It -ParameterFilter { $FilePath -eq 'https://login.tailscale.com/a/test' }
        $script:tailStatus | Should Be 3
    }

    It 'refuses a sign-in URL from a different domain' {
        Mock Get-JindaTailscaleStatus {
            [pscustomobject]@{ BackendState = 'NeedsLogin'; AuthURL = 'https://login.tailscale.com.example.invalid/a/test' }
        }
        { Connect-JindaUploadTailscale -Path 'tailscale.exe' } | Should Throw 'official browser sign-in URL'
        Assert-MockCalled Start-Process -Times 0 -Exactly -Scope It
    }
}
