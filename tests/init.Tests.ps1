# Auteur: Alexander (eerste Git-commit), Codex (AI) (deze wijziging)
# Datum aanmaak: 2026-10-11
# Laatste wijziging: 2026-12-16
# Doel: De Windows-setup en doorgifte van opties aan installatiescripts offline testen.
# AI-chatnaam: Onbekend
# AI-chatlink: Onbekend
# Wijzigingshistorie:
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
        Mock Initialize-JindaUploadTailscale { $script:initEvents.Add('tailscale'); 0 }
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
        ($script:initLaunches[0].Arguments -contains '-EnableOpenSSH') | Should Be $true
        ($script:initLaunches[0].Arguments -contains '-SkipApps') | Should Be $true
        $script:initLaunches[0].Arguments -contains '-InstallClamAV' | Should Be $false
        $script:initLaunches[0].Arguments -contains '-InstallPowerShell7' | Should Be $false
        $script:initLaunches[0].Arguments -contains '-CloseVSCodeForUpdate' | Should Be $false
        ($script:initLaunches[1].Arguments -contains '-EnableWinRM') | Should Be $true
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

    It 'offers Tailscale independently from the app choices and configures it before Windows' -TestCases @(
        @{ Answer = $true }
        @{ Answer = $false }
    ) {
        param($Answer)
        Mock Test-JindaInteractiveConsole { $true }
        Mock Get-JindaSetupOptions { [pscustomobject]@{} }
        Mock Read-JindaYesNo { $Answer } -ParameterFilter { $Prompt -like '*Tailscale*' }
        Invoke-JindaInitialization | Should Be 0
        Assert-MockCalled Read-JindaYesNo -Times 1 -Exactly -Scope It -ParameterFilter { $Prompt -like '*Tailscale*' -and -not $Default }
        $stages = @($script:initEvents | Where-Object { $_ -like 'run:*' -or $_ -eq 'tailscale' })
        if ($Answer) {
            $stages.Count | Should Be 2
            $stages[0] | Should Be 'tailscale'
        } else {
            $stages.Count | Should Be 1
        }
        $stages[-1] | Should Match 'set-windows-english\.ps1$'
    }

    It 'continues Windows setup when Tailscale setup fails' {
        Mock Initialize-JindaUploadTailscale { throw 'Simulated Tailscale failure' }
        Mock Write-Warning {}
        Invoke-JindaInitialization -InstallTailscale Yes | Should Be 0
        Assert-MockCalled Write-Warning -Times 1 -Exactly -Scope It -ParameterFilter { $Message -like '*Simulated Tailscale failure*' }
        $script:initLaunches[-1].Path | Should Match 'set-windows-english\.ps1$'
    }

    It 'keeps the restart request from the Tailscale installer' {
        Mock Initialize-JindaUploadTailscale { 3010 }
        Invoke-JindaInitialization -InstallTailscale Yes | Should Be 3010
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
        ($script:initLaunches[1].Arguments -join ' ') | Should Be '-Keyboard USInternational -EnableRemoteDesktop -EnableWinRM -LanIPAddress 10.20.30.40'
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

# Exercise the actual entry-point statements without terminating the test host.
$initAst = [Management.Automation.Language.Parser]::ParseFile((Join-Path (Split-Path -Parent $PSScriptRoot) 'init.ps1'), [ref]$null, [ref]$null)
$entryStatements = $initAst.EndBlock.Statements[-1].Clauses[0].Item2.Statements
$entryBody = ($entryStatements | Where-Object { $_ -isnot [Management.Automation.Language.ExitStatementAst] } | ForEach-Object { $_.Extent.Text }) -join "`n"
# An anonymous scriptblock has no PSCommandPath; supply the path a real file has.
$script:initEntry = [scriptblock]::Create($entryBody.Replace('$PSCommandPath', "'C:\Test Folder\init.ps1'"))

Describe 'Initialization entry point forwards the repair switch' {
    BeforeEach {
        Mock Get-JindaPowerShell { 'C:\Program Files\PowerShell\7\pwsh.exe' }
        Mock Get-JindaCurrentPowerShell { 'C:\Program Files\PowerShell\7\pwsh.exe' }
        Mock Test-JindaAdministrator { $true }
        Mock Invoke-JindaChildProcess { 0 }
        Mock New-Item {}
        Mock Start-Transcript {}
        Mock Stop-Transcript {}
        Mock Publish-JindaSetupLog {}
        Mock Initialize-JindaUploadCredential {}
        $DisableRecommendationsAndOffers = 'No'
        Mock Disable-JindaRecommendationsAndOffers {}
        $script:discordInstalledForEntryTest = $false
        $script:discordRemovedBeforeElevation = $false
        Mock Test-JindaDiscordInstalled { $script:discordInstalledForEntryTest }
        Mock Invoke-JindaInitialization { 0 }
        Mock Invoke-JindaWindowsHelloPinSetup {}
    }

    It 'offers credential setup before the transcript and elevation and forwards the Tailscale choice' {
        Mock Test-JindaAdministrator { $false }
        $script:credentialSetupFinished = $false
        Mock Initialize-JindaUploadCredential { $script:credentialSetupFinished = $true }
        Mock Start-Transcript { if (-not $script:credentialSetupFinished) { throw 'Transcript started before credential setup' } }
        Mock Invoke-JindaChildProcess { if (-not $script:credentialSetupFinished) { throw 'Elevation started before credential setup' }; 0 }
        $InstallTailscale = 'Yes'
        & $script:initEntry
        Assert-MockCalled Initialize-JindaUploadCredential -Times 1 -Exactly -Scope It
        Assert-MockCalled Invoke-JindaChildProcess -Times 1 -Exactly -Scope It -ParameterFilter {
            ($ScriptArguments -join ' ') -match '-InstallTailscale Yes' -and
            $ScriptArguments -contains '-RuntimeReady'
        }
    }

    It 'skips credential setup on relaunch and in WhatIf mode' {
        $RuntimeReady = $true
        & $script:initEntry
        $RuntimeReady = $false
        $WhatIfPreference = $true
        & $script:initEntry
        Assert-MockCalled Initialize-JindaUploadCredential -Times 0 -Exactly -Scope It
    }

    It 'applies the privacy choice before elevation and applies it only once' {
        Mock Test-JindaAdministrator { $false }
        $script:privacyAppliedBeforeElevation = $false
        Mock Disable-JindaRecommendationsAndOffers { $script:privacyAppliedBeforeElevation = $true }
        Mock Invoke-JindaChildProcess { if (-not $script:privacyAppliedBeforeElevation) { throw 'Privacy settings ran too late' }; 0 }
        $DisableRecommendationsAndOffers = 'Yes'
        & $script:initEntry
        Assert-MockCalled Disable-JindaRecommendationsAndOffers -Times 1 -Exactly -Scope It
        Assert-MockCalled Invoke-JindaChildProcess -Times 1 -Exactly -Scope It -ParameterFilter { $ScriptArguments -contains '-RuntimeReady' }
    }

    It 'skips privacy settings on relaunch and in WhatIf mode' {
        $DisableRecommendationsAndOffers = 'Yes'
        $RuntimeReady = $true
        & $script:initEntry
        $RuntimeReady = $false
        $WhatIfPreference = $true
        & $script:initEntry
        Assert-MockCalled Disable-JindaRecommendationsAndOffers -Times 0 -Exactly -Scope It
    }

    It 'removes per-user Discord before requesting elevation' {
        Mock Test-JindaAdministrator { $false }
        $script:discordInstalledForEntryTest = $true
        Mock Uninstall-JindaDiscord { $script:discordRemovedBeforeElevation = $true }
        Mock Invoke-JindaChildProcess { if (-not $script:discordRemovedBeforeElevation) { throw 'Discord removal ran too late' }; 0 }
        $RemoveDiscord = 'Yes'
        & $script:initEntry
        Assert-MockCalled Uninstall-JindaDiscord -Times 1 -Exactly -Scope It -ParameterFilter { $Scope -eq 'user' }
        Assert-MockCalled Invoke-JindaChildProcess -Times 1 -Exactly -Scope It
    }

    It 'keeps the switch through an administrator relaunch' {
        Mock Test-JindaAdministrator { $false }
        Mock Invoke-JindaWindowsHelloPinSetup { 'Settings opened' }
        $RepairWinGet = $true
        $RegisterWinGet = 'Yes'
        $Keyboard = 'US'
        $InstallApps = 'No'
        $InstallEssentialApps = 'Yes'
        $InstallOptionalApps = 'No'
        $InstallPowerShell7 = 'Yes'
        $InstallProjectionPlayers = 'Yes'
        $InstallYodeck = 'No'
        $InstallXibo = 'Yes'
        $RemoteDesktop = 'Yes'
        $PowerShellRemoting = 'No'
        $OpenSSH = 'Yes'
        $RemoveDiscord = 'Yes'
        $LockChromeDownloads = 'No'
        $CheckWindowsUpdates = 'Yes'
        $LanIPAddress = '10.20.30.40'
        & $script:initEntry
        Assert-MockCalled Invoke-JindaWindowsHelloPinSetup -Times 1 -Exactly -Scope It
        Assert-MockCalled Invoke-JindaChildProcess -Times 1 -Exactly -Scope It -ParameterFilter {
            $Elevate -and $ScriptArguments -contains '-RepairWinGet' -and
            ($ScriptArguments -join ' ') -match '-RegisterWinGet Yes' -and
            $ScriptArguments -contains '-RuntimeReady' -and $ScriptArguments -contains 'US' -and
            ($ScriptArguments -join ' ') -match '-InstallApps No -RemoteDesktop Yes -PowerShellRemoting No' -and
            ($ScriptArguments -join ' ') -match '-OpenSSH Yes' -and
            ($ScriptArguments -join ' ') -match '-RemoveDiscord Yes' -and
            ($ScriptArguments -join ' ') -match '-LockChromeDownloads No' -and
            ($ScriptArguments -join ' ') -match '-CheckWindowsUpdates Yes' -and
            ($ScriptArguments -join ' ') -match '-InstallEssentialApps Yes -InstallOptionalApps No -InstallPowerShell7 Yes' -and
            ($ScriptArguments -join ' ') -match '-InstallProjectionPlayers Yes -InstallYodeck No -InstallXibo Yes' -and
            ($ScriptArguments -join ' ') -match '-WindowsHelloStatus Settings opened' -and
            $ScriptArguments -contains '10.20.30.40'
        }
        Assert-MockCalled Invoke-JindaInitialization -Times 0 -Exactly -Scope It
    }

    It 'keeps the switch through a PowerShell runtime change' {
        Mock Get-JindaCurrentPowerShell { 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe' }
        $RepairWinGet = $true
        $OpenSSH = 'No'
        & $script:initEntry
        Assert-MockCalled Invoke-JindaChildProcess -Times 1 -Exactly -Scope It -ParameterFilter {
            -not $Elevate -and $ScriptArguments -contains '-RepairWinGet' -and
            ($ScriptArguments -join ' ') -match '-OpenSSH No'
        }
    }

    It 'passes the switch into initialization once already elevated' {
        $RepairWinGet = $true
        $RegisterWinGet = 'Yes'
        $OpenSSH = 'Yes'
        $InstallEssentialApps = 'No'
        $InstallOptionalApps = 'Yes'
        $InstallPowerShell7 = 'No'
        & $script:initEntry
        Assert-MockCalled Invoke-JindaInitialization -Times 1 -Exactly -Scope It -ParameterFilter {
            $RepairWinGet -and $RegisterWinGet -eq 'Yes' -and $OpenSSH -eq 'Yes' -and $InstallEssentialApps -eq 'No' -and $InstallOptionalApps -eq 'Yes' -and $InstallPowerShell7 -eq 'No'
        }
    }

    It 'does not offer PIN enrollment again in the relaunched process' {
        $RuntimeReady = $true
        $WindowsHelloStatus = 'Settings opened'
        & $script:initEntry
        Assert-MockCalled Invoke-JindaWindowsHelloPinSetup -Times 0 -Exactly -Scope It
        Assert-MockCalled Invoke-JindaInitialization -Times 1 -Exactly -Scope It -ParameterFilter {
            $WindowsHelloStatus -eq 'Settings opened'
        }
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
    $global:LASTEXITCODE = 0
    '201'
}

Describe 'DS218 HTTPS setup log upload' {
    It 'provides Basic authentication through stdin and validates the endpoint result' {
        Mock Test-Path { $true } -ParameterFilter { $LiteralPath -like '*JindaLogs.credential.xml' }
        Mock Import-Clixml {
            [pscredential]::new('demo-test', (ConvertTo-SecureString 'mock-password' -AsPlainText -Force))
        }
        Mock Get-Command { [pscustomobject]@{ Source = 'Invoke-JindaTestLogCurl' } } -ParameterFilter { $Name -eq 'curl.exe' }
        Send-JindaSetupLog -Path 'C:\Temp\init.log' -Name 'DEMO-test.log'
        $script:logCurlConfiguration[0] | Should Be 'header = "Authorization: Basic ZGVtby10ZXN0Om1vY2stcGFzc3dvcmQ="'
        ($script:logCurlArguments -join ' ') | Should Not Match 'mock-password|ZGVtby'
        ($script:logCurlArguments -join ' ') | Should Match 'https://jinda-logs\.ds218ac\.synology\.me/'
        ($script:logCurlArguments -contains '--insecure') | Should Be $false
    }
}

Describe 'One-time DS218 credentials' {
    It 'saves a DPAPI-protected credential and skips the prompt on a second run' {
        $path = Join-Path (Join-Path $TestDrive 'JindaOperations') 'JindaLogs.credential.xml'
        Mock Get-JindaUploadCredentialPath { $path }
        Mock Test-JindaInteractiveConsole { $true }
        Mock Read-JindaYesNo { $true }
        Mock Get-Credential { [pscredential]::new('demo-test', (ConvertTo-SecureString 'mock-password' -AsPlainText -Force)) }
        Mock Write-Host {}
        Initialize-JindaUploadCredential
        Initialize-JindaUploadCredential
        Assert-MockCalled Get-Credential -Times 1 -Exactly -Scope It
        (Get-Content -LiteralPath $path -Raw) | Should Not Match 'mock-password'
        $saved = Get-JindaUploadCredential
        $saved.UserName | Should Be 'demo-test'
        $saved.GetNetworkCredential().Password | Should Be 'mock-password'
    }
}

Describe 'Tailscale MSI validation' {
    It 'refuses to execute a download if the hash differs from the published checksum' {
        Mock Invoke-WebRequest {}
        Mock Get-FileHash { [pscustomobject]@{ Hash = 'invalid' } }
        Mock Start-Process {}
        Mock Write-Host {}
        { Install-JindaTailscaleClient } | Should Throw 'published SHA-256'
        Assert-MockCalled Start-Process -Times 0 -Exactly -Scope It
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
