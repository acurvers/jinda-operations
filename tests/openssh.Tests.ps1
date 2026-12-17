# Auteur oorspronkelijke versie: Onbekend
# Datum aanmaak: 2026-11-08
# Laatste wijziging: 2026-12-17
# Oorspronkelijke AI-chatnaam en chatlink: Onbekend
# Wijzigingshistorie:
# 2026-12-17 - Test de aparte WireGuard-SSH-regel op een tweede Heesch-wifi-interface - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-17 - Test live DISM-uitvoer en de directe route vanuit Store-PowerShell - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de DISM-voortgang bij stilte en percentages, plus fout- en herstartcodes - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de DISM-uitwijkroute, gedeeltelijke installatie en herstartmelding - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-16 - Test de consolemelding op de falende OpenSSH-capabilitycheck - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-12-15 - Test het WireGuard-subnet in Heesch en Oss en LAN-toegang elders - Voeg TeamViewer-versiemonitor toe - codex://threads/01a2794e-4fc1-7120-996b-a4074f2029c7
# 2026-11-26 - Codex (AI): PowerShell via OpenSSH - Onderzoek WiFi- en routerproblemen - codex://threads/01a1b634-cd12-7cb3-b767-b3fee1874916
# Doel: Offline verificatie van de Windows OpenSSH-setup.
. (Join-Path (Split-Path -Parent $PSScriptRoot) 'install-software.ps1')

Describe 'PowerShell SSH subsystem configuration' {
    It 'preserves SFTP and Match blocks and produces the same result on a second run' {
        $rest = "Subsystem sftp sftp-server.exe`r`nMatch Group administrators`r`n    AuthorizedKeysFile admins`r`n"
        $exe = 'C:/ProgramData/ssh/jinda-pwsh.exe'
        $updated = Get-JindaSshSubsystemConfig ("Subsystem powershell old.exe`r`n" + $rest) $exe
        $updated | Should Be ("Subsystem powershell $exe -sshs`r`n" + $rest)
        (Get-JindaSshSubsystemConfig $updated $exe) | Should Be $updated
    }
}

Describe 'DISM installation progress' {
    It 'shows elapsed time during silence and uses the reported percent when it arrives' {
        $script:progressLines = [Collections.Generic.List[string]]::new()
        Mock Write-Host { $script:progressLines.Add([string]$Object) }
        $child = {
            Start-Sleep -Milliseconds 5300
            [Console]::Write('[=======42.6%               ]' + [char]13)
            [Console]::WriteLine('Installing capability')
            [Console]::Error.WriteLine('DISM diagnostic output')
            Start-Sleep -Milliseconds 1100
            exit 3010
        }
        $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($child.ToString()))
        $shell = (Get-Process -Id $PID).Path
        $logPath = Join-Path $TestDrive 'dism.log'
        Set-Content -LiteralPath $logPath -Value @('Resolving source through Windows Update', 'Unrelated debug trace')
        $result = Invoke-JindaDismInstallWithProgress -Executable $shell -Arguments @('-NoProfile', '-NonInteractive', '-EncodedCommand', $encoded) -Activity 'Install OpenSSH Server' -LogPath $logPath

        $console = $script:progressLines -join [Environment]::NewLine
        $console | Should Match '\[PROGRESS\] Install OpenSSH Server \[[>-]+\] working \| 00:00:0[5-9] elapsed'
        $console | Should Match '\[========------------\] 42% \| \d\d:\d\d:\d\d elapsed'
        $console | Should Match '\[DISM\] Installing capability'
        $console | Should Match '\[DISM\] DISM diagnostic output'
        @($script:progressLines -like '[[]DISM log] *Windows Update').Count | Should Be 1
        $console | Should Not Match 'Unrelated debug trace'
        $result.ExitCode | Should Be 3010
        ($result.Output -join ' ') | Should Match 'Installing capability'
        ($result.Output -join ' ') | Should Match 'DISM diagnostic output'
    }
}

function Invoke-JindaTestDism {
    $script:sshDismCalls.Add(($args -join ' '))
    $global:LASTEXITCODE = $script:sshDismExitCode
    if ($global:LASTEXITCODE -ne 0) { return 'Error: the requested operation failed.' }

    $capabilityName = ($args | Where-Object { $_ -like '/CapabilityName:*' }) -replace '^/CapabilityName:'
    if ($args -contains '/Add-Capability') {
        if ($script:sshDismRestart) {
            $script:sshStates[$capabilityName] = 'InstallPending'
            $global:LASTEXITCODE = 3010
        } else {
            $script:sshStates[$capabilityName] = 'Installed'
        }
        return 'The operation completed successfully.'
    }

    $state = $script:sshStates[$capabilityName] -creplace '(?<=[a-z])(?=[A-Z])', ' '
    "State : $state"
}

Describe 'Windows OpenSSH installation and local subnet access' {
    BeforeEach {
        $script:sshStates = @{
            'OpenSSH.Client~~~~0.0.1.0' = 'NotPresent'
            'OpenSSH.Server~~~~0.0.1.0' = 'NotPresent'
        }
        $script:sshStatus = 'Stopped'
        $script:sshEvents = New-Object 'System.Collections.Generic.List[string]'
        $script:sshDismCalls = New-Object 'System.Collections.Generic.List[string]'
        $script:sshDismExitCode = 0
        $script:sshDismRestart = $false
        $script:sshAddresses = @(
            [pscustomobject]@{ IPAddress = '192.168.50.40'; PrefixLength = 27; InterfaceAlias = 'Ethernet'; AddressState = 'Preferred' }
        )
        # NetSecurity exposes the raw CIM fields as named values in Windows PowerShell.
        $script:sshRule = New-CimInstance -Namespace root/standardcimv2 -ClassName MSFT_NetFirewallRule -ClientOnly -Property @{
            Enabled = [uint16]1; Profiles = [uint16]0; Direction = [uint16]1
            Action = [uint16]2; EdgeTraversalPolicy = [uint16]0
            PrimaryStatus = [uint16]1; EnforcementStatus = [uint16[]]@(1)
        }
        Mock Get-NetIPAddress { $script:sshAddresses }
        Mock Get-NetAdapter {}
        Mock Get-JindaCurrentPowerShell { 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe' }
        Mock Get-WindowsCapability { [pscustomobject]@{ State = $script:sshStates[$Name] } }
        Mock Add-WindowsCapability {
            $script:sshStates[$Name] = 'Installed'
            [pscustomobject]@{ RestartNeeded = $false }
        }
        Mock Join-Path { 'Invoke-JindaTestDism' } -ParameterFilter { $ChildPath -like '*\dism.exe' }
        Mock Test-Path { $true } -ParameterFilter { $LiteralPath -eq 'Invoke-JindaTestDism' }
        Mock Invoke-JindaDismInstallWithProgress {
            $output = @(& $Executable @Arguments)
            [pscustomobject]@{ ExitCode = $global:LASTEXITCODE; Output = $output; Elapsed = '00:00:03' }
        }
        Mock Get-NetFirewallRule { [pscustomobject]@{ Name = 'OpenSSH-Server-In-TCP' } }
        Mock Get-NetFirewallRule { $script:sshRule } -ParameterFilter { $PolicyStore -eq 'ActiveStore' }
        Mock Get-NetFirewallAddressFilter {
            [pscustomobject]@{ LocalAddress = '192.168.50.40'; RemoteAddress = @('10.6.0.0/255.255.255.0', '192.168.50.32/255.255.255.224') }
        }
        Mock Get-NetFirewallPortFilter { [pscustomobject]@{ Protocol = 'TCP'; LocalPort = '22' } }
        Mock Get-NetFirewallInterfaceFilter { [pscustomobject]@{ InterfaceAlias = 'Ethernet' } }
        Mock Set-NetFirewallRule { $script:sshEvents.Add('firewall') }
        Mock New-NetFirewallRule { $script:sshEvents.Add('firewall') }
        Mock Get-Service { [pscustomobject]@{ Status = $script:sshStatus } }
        Mock Set-Service {}
        Mock Start-Service { $script:sshEvents.Add('start'); $script:sshStatus = 'Running' }
        Mock Get-CimInstance { [pscustomobject]@{ ProcessId = 42 } }
        Mock Get-NetTCPConnection {
            [pscustomobject]@{ LocalAddress = '0.0.0.0'; LocalPort = 22; State = 'Listen'; OwningProcess = 42 }
        }
        Mock Start-Sleep {}
        Mock Write-Warning {}
        Mock Add-JindaOpenSSHManagementKey {}
        Mock Enable-JindaSshPowerShell {}
    }

    It 'installs both stable Windows features without rebooting and scopes the standard rule before starting SSH' {
        Install-JindaOpenSSH | Should Be $false
        foreach ($capabilityName in @('OpenSSH.Client~~~~0.0.1.0', 'OpenSSH.Server~~~~0.0.1.0')) {
            Assert-MockCalled Add-WindowsCapability -Times 1 -Exactly -Scope It -ParameterFilter {
                $Online -and $Name -eq $capabilityName
            }
        }
        Assert-MockCalled Set-NetFirewallRule -Times 1 -Exactly -Scope It -ParameterFilter {
            $Name -eq 'OpenSSH-Server-In-TCP' -and $PolicyStore -eq 'PersistentStore' -and
            ($RemoteAddress -join ',') -eq '192.168.50.32/27,10.6.0.0/24' -and $LocalAddress -eq '192.168.50.40' -and
            $InterfaceAlias.Count -eq 1 -and $InterfaceAlias[0].IsMatch('Ethernet') -and
            -not $InterfaceAlias[0].IsMatch('Ethernet 2') -and $EdgeTraversalPolicy -eq 'Block' -and
            $LocalPort -eq 22 -and $Protocol -eq 'TCP' -and $Action -eq 'Allow' -and
            $Direction -eq 'Inbound' -and $Enabled -eq 'True' -and [string]$Profile -eq 'Any'
        }
        ($script:sshEvents -join ',') | Should Be 'firewall,start'
        Assert-MockCalled Set-Service -Times 1 -Exactly -Scope It -ParameterFilter { $Name -eq 'sshd' -and $StartupType -eq 'Automatic' }
        Assert-MockCalled New-NetFirewallRule -Times 0 -Exactly -Scope It
        Assert-MockCalled Get-NetTCPConnection -Times 1 -Exactly -Scope It -ParameterFilter {
            $State -eq 'Listen' -and $LocalPort -eq 22
        }
        Assert-MockCalled Get-NetFirewallRule -Times 1 -Exactly -Scope It -ParameterFilter {
            $PolicyStore -eq 'ActiveStore' -and $Name -eq 'OpenSSH-Server-In-TCP'
        }
    }

    It 'recovers from the Dutch class registration error and installs both features through DISM' {
        Mock Write-Host {}
        Mock Get-WindowsCapability { throw 'Klasse is niet geregistreerd' }
        Install-JindaOpenSSH | Should Be $false
        Assert-MockCalled Write-Host -Times 1 -Exactly -Scope It -ParameterFilter {
            $Object -eq '[START] OpenSSH: Get-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0'
        }
        Assert-MockCalled Write-Warning -Times 1 -Exactly -Scope It -ParameterFilter {
            $Message -like '*OpenSSH.Client*Klasse is niet geregistreerd*Retrying with Windows dism.exe*'
        }
        ($script:sshDismCalls -join ' ') | Should Match '/Online /English /NoRestart /Add-Capability /CapabilityName:OpenSSH\.Client~~~~0\.0\.1\.0'
        ($script:sshDismCalls -join ' ') | Should Match '/Online /English /NoRestart /Add-Capability /CapabilityName:OpenSSH\.Server~~~~0\.0\.1\.0'
        $script:sshDismCalls.Count | Should Be 6
        ($script:sshEvents -join ',') | Should Be 'firewall,start'
        Assert-MockCalled Get-WindowsCapability -Times 1 -Exactly -Scope It
        Assert-MockCalled Add-WindowsCapability -Times 0 -Exactly -Scope It
    }

    It 'recognizes a wrapped HRESULT and rechecks the feature before repeating a failed write' {
        Mock Add-WindowsCapability {
            $script:sshStates[$Name] = 'Installed'
            $failure = [Runtime.InteropServices.COMException]::new('Localized message', 0x80040154)
            throw [InvalidOperationException]::new('Operation failed', $failure)
        }
        Install-JindaOpenSSH | Should Be $false
        ($script:sshDismCalls -join ' ') | Should Not Match '/Add-Capability /CapabilityName:OpenSSH\.Client'
        ($script:sshDismCalls -join ' ') | Should Match '/Add-Capability /CapabilityName:OpenSSH\.Server'
        Assert-MockCalled Add-WindowsCapability -Times 1 -Exactly -Scope It
        Assert-MockCalled Start-Service -Times 1 -Exactly -Scope It
    }

    It 'uses native DISM with a diagnostic log from the start in Store PowerShell' {
        Mock Get-JindaCurrentPowerShell { 'C:\Program Files\WindowsApps\Microsoft.PowerShell_7.7.1.0_x64\pwsh.exe' }
        Install-JindaOpenSSH | Should Be $false
        $script:sshDismCalls.Count | Should Be 6
        $script:sshDismCalls[0] | Should Match '/Get-CapabilityInfo .* /LogLevel:4 /LogPath:.*openssh-dism-'
        Assert-MockCalled Get-WindowsCapability -Times 0 -Exactly -Scope It
        Assert-MockCalled Add-WindowsCapability -Times 0 -Exactly -Scope It
    }

    It 'propagates DISM exit code 3010 and delays sshd activation' {
        Mock Get-WindowsCapability { throw 'Class not registered' }
        $script:sshDismRestart = $true
        Install-JindaOpenSSH | Should Be $true
        Assert-MockCalled Set-NetFirewallRule -Times 1 -Exactly -Scope It
        Assert-MockCalled Start-Service -Times 0 -Exactly -Scope It
    }

    It 'reports the DISM error when Windows cannot query the capability through either route' {
        Mock Get-WindowsCapability { throw 'Class not registered' }
        $script:sshDismExitCode = 87
        { Install-JindaOpenSSH } | Should Throw 'dism.exe /Get-CapabilityInfo failed'
        $script:sshDismCalls.Count | Should Be 1
        Assert-MockCalled Set-NetFirewallRule -Times 0 -Exactly -Scope It
        Assert-MockCalled Start-Service -Times 0 -Exactly -Scope It
    }

    It 'reports a failed DISM install without starting sshd' {
        Mock Get-WindowsCapability { throw 'Class not registered' }
        Mock Invoke-JindaDismInstallWithProgress {
            [pscustomobject]@{ ExitCode = 87; Output = @('DISM install diagnostics'); Elapsed = '00:00:03' }
        } -ParameterFilter { $Arguments -contains '/Add-Capability' }
        { Install-JindaOpenSSH } | Should Throw 'dism.exe /Add-Capability failed'
        Assert-MockCalled Set-NetFirewallRule -Times 0 -Exactly -Scope It
        Assert-MockCalled Start-Service -Times 0 -Exactly -Scope It
    }

    It 'warns when the IPv4 listener on TCP 22 belongs to a different process' {
        Mock Get-NetTCPConnection {
            [pscustomobject]@{ LocalAddress = '0.0.0.0'; LocalPort = 22; State = 'Listen'; OwningProcess = 99 }
        }
        Install-JindaOpenSSH | Should Be $false
        Assert-MockCalled Get-NetTCPConnection -Times 3 -Exactly -Scope It
        Assert-MockCalled Write-Warning -Times 1 -Exactly -Scope It -ParameterFilter {
            $Message -like '*no IPv4 listener owned by sshd*'
        }
    }

    It 'fails when the effective firewall policy disables the rule' {
        $script:sshRule.CimInstanceProperties['Enabled'].Value = [uint16]2
        { Install-JindaOpenSSH } | Should Throw 'Active OpenSSH firewall rule'
    }

    It 'fails when the scoped rule is present but not enforced' {
        $script:sshRule.CimInstanceProperties['PrimaryStatus'].Value = [uint16]2
        $script:sshRule.CimInstanceProperties['EnforcementStatus'].Value = [uint16[]]@(5)
        { Install-JindaOpenSSH } | Should Throw 'not enforced: ProfileInactive'
    }

    It 'fails if the effective address filter is broader than the selected LAN' {
        Mock Get-NetFirewallAddressFilter {
            [pscustomobject]@{ LocalAddress = '192.168.50.40'; RemoteAddress = 'LocalSubnet' }
        }
        { Install-JindaOpenSSH } | Should Throw 'does not match the selected LAN'
    }

    It 'requires an explicit LAN address when several active addresses are present' {
        $script:sshAddresses += [pscustomobject]@{
            IPAddress = '10.20.30.40'; PrefixLength = 24; InterfaceAlias = 'Wi-Fi'; AddressState = 'Preferred'
        }
        { Install-JindaOpenSSH } | Should Throw 'requires one active IPv4 LAN address'
        Assert-MockCalled Add-WindowsCapability -Times 0 -Exactly -Scope It
        Install-JindaOpenSSH -LanIPAddress '192.168.50.40' | Should Be $false
    }

    It 'does not reinstall features or restart an already running server' {
        $script:sshStates['OpenSSH.Client~~~~0.0.1.0'] = 'Installed'
        $script:sshStates['OpenSSH.Server~~~~0.0.1.0'] = 'Installed'
        $script:sshStatus = 'Running'
        Install-JindaOpenSSH | Should Be $false
        Assert-MockCalled Add-WindowsCapability -Times 0 -Exactly -Scope It
        Assert-MockCalled Start-Service -Times 0 -Exactly -Scope It
        Assert-MockCalled Set-NetFirewallRule -Times 1 -Exactly -Scope It
        Assert-MockCalled Add-JindaOpenSSHManagementKey -Times 0 -Exactly -Scope It
    }

    It 'provisions the optional public key after OpenSSH is running' {
        Install-JindaOpenSSH -SshPublicKey 'ssh-ed25519 example-key' | Should Be $false
        Assert-MockCalled Add-JindaOpenSSHManagementKey -Times 1 -Exactly -Scope It -ParameterFilter {
            $PublicKey -eq 'ssh-ed25519 example-key' -and $script:sshStatus -eq 'Running'
        }
    }

    It 'creates a restricted rule if Windows did not supply one' {
        Mock Get-NetFirewallRule { $null }
        Install-JindaOpenSSH | Should Be $false
        Assert-MockCalled New-NetFirewallRule -Times 1 -Exactly -Scope It -ParameterFilter {
            $Name -eq 'OpenSSH-Server-In-TCP' -and ($RemoteAddress -join ',') -eq '192.168.50.32/27,10.6.0.0/24' -and
            $LocalAddress -eq '192.168.50.40' -and $InterfaceAlias[0].IsMatch('Ethernet') -and
            $LocalPort -eq 22 -and [string]$Profile -eq 'Any'
        }
        Assert-MockCalled Set-NetFirewallRule -Times 0 -Exactly -Scope It
    }

    It 'allows the WireGuard subnet alongside the selected Heesch LAN' {
        $script:sshAddresses[0].IPAddress = '192.168.52.41'
        $script:sshAddresses[0].PrefixLength = 24
        Mock Get-NetFirewallAddressFilter {
            [pscustomobject]@{ LocalAddress = '192.168.52.41'; RemoteAddress = @('192.168.52.0/24', '10.6.0.0/24') }
        }
        Install-JindaOpenSSH | Should Be $false
        Assert-MockCalled Set-NetFirewallRule -Times 1 -Exactly -Scope It -ParameterFilter {
            ($RemoteAddress -join ',') -eq '192.168.52.0/24,10.6.0.0/24'
        }
    }

    It 'adds the WireGuard subnet on the Oss reception PC and keeps other upstream addresses LAN-only' {
        $script:sshAddresses[0].PrefixLength = 24
        $script:sshAddresses[0].IPAddress = '192.168.0.81'
        ((Get-JindaOpenSSHLan).RemoteAddresses -join ',') | Should Be '192.168.0.0/24,10.6.0.0/24'
        $script:sshAddresses[0].IPAddress = '192.168.0.82'
        ((Get-JindaOpenSSHLan).RemoteAddresses -join ',') | Should Be '192.168.0.0/24'
    }

    It 'adds Wi-Fi SSH on Heesch while retaining the primary Ethernet rule' {
        $script:sshAddresses[0].IPAddress = '192.168.52.44'
        $script:sshAddresses[0].PrefixLength = 24
        $script:sshAddresses += [pscustomobject]@{
            IPAddress = '192.168.52.124'; PrefixLength = 24; InterfaceAlias = 'Wi-Fi'; AddressState = 'Preferred'
        }
        Mock Get-NetAdapter { [pscustomobject]@{ ifIndex = 20; Status = 'Up'; NdisPhysicalMedium = 9 } }
        Mock Get-NetIPAddress { $script:sshAddresses[1] } -ParameterFilter { $InterfaceIndex -contains 20 }
        Mock Get-NetFirewallAddressFilter {
            [pscustomobject]@{ LocalAddress = '192.168.52.44'; RemoteAddress = @('192.168.52.0/24', '10.6.0.0/24') }
        }
        Install-JindaOpenSSH -LanIPAddress '192.168.52.44' | Should Be $false
        Assert-MockCalled Set-NetFirewallRule -Times 1 -Exactly -Scope It -ParameterFilter {
            $Name -eq 'Jinda-Heesch-WiFi-SSH' -and $LocalPort -eq 22 -and $LocalAddress -eq '192.168.52.124' -and
            $InterfaceAlias.Count -eq 1 -and $InterfaceAlias[0].IsMatch('Wi-Fi') -and
            ($RemoteAddress -join ',') -eq '192.168.52.40,10.6.0.0/24'
        }
        Assert-MockCalled Set-NetFirewallRule -Times 1 -Exactly -Scope It -ParameterFilter {
            $Name -eq 'OpenSSH-Server-In-TCP' -and $LocalAddress -eq '192.168.52.44'
        }
    }

    It 'reports a Windows restart requirement and postpones service activation' {
        Mock Add-WindowsCapability {
            $script:sshStates[$Name] = 'InstallPending'
            [pscustomobject]@{ RestartNeeded = $true }
        }
        Install-JindaOpenSSH | Should Be $true
        Assert-MockCalled Set-NetFirewallRule -Times 1 -Exactly -Scope It
        Assert-MockCalled Start-Service -Times 0 -Exactly -Scope It
        Assert-MockCalled Set-Service -Times 0 -Exactly -Scope It
    }

    It 'stops on an installation error without opening the firewall or starting services' {
        Mock Add-WindowsCapability { throw 'Windows Update capability download failed' }
        { Install-JindaOpenSSH } | Should Throw 'capability download failed'
        $script:sshDismCalls.Count | Should Be 0
        Assert-MockCalled Set-NetFirewallRule -Times 0 -Exactly -Scope It
        Assert-MockCalled Start-Service -Times 0 -Exactly -Scope It
    }

    It 'rejects an unsuccessful installation even if the installer returned normally' {
        Mock Add-WindowsCapability { [pscustomobject]@{ RestartNeeded = $false } }
        { Install-JindaOpenSSH } | Should Throw 'was not installed successfully'
        Assert-MockCalled Start-Service -Times 0 -Exactly -Scope It
    }

    It 'asks for completion of pending servicing instead of retrying an incompatible feature state' {
        $script:sshStates['OpenSSH.Client~~~~0.0.1.0'] = 'InstallPending'
        { Install-JindaOpenSSH } | Should Throw 'pending Windows servicing'
        Assert-MockCalled Add-WindowsCapability -Times 0 -Exactly -Scope It
    }

    It 'does not start SSH if the firewall restriction fails' {
        Mock Set-NetFirewallRule { throw 'Firewall configuration failed' }
        { Install-JindaOpenSSH } | Should Throw 'Firewall configuration failed'
        Assert-MockCalled Start-Service -Times 0 -Exactly -Scope It
    }

    It 'does not report success if the service fails to run' {
        Mock Start-Service {}
        { Install-JindaOpenSSH } | Should Throw 'sshd service is not running'
    }

    It 'makes no capability, firewall or service calls in WhatIf' {
        Install-JindaOpenSSH -WhatIf | Should Be $false
        Assert-MockCalled Get-WindowsCapability -Times 0 -Exactly -Scope It
        Assert-MockCalled Add-WindowsCapability -Times 0 -Exactly -Scope It
        Assert-MockCalled Set-NetFirewallRule -Times 0 -Exactly -Scope It
        Assert-MockCalled New-NetFirewallRule -Times 0 -Exactly -Scope It
        Assert-MockCalled Start-Service -Times 0 -Exactly -Scope It
        Assert-MockCalled Set-Service -Times 0 -Exactly -Scope It
    }
}

Describe 'OpenSSH management public key' {
    BeforeEach {
        $header = [byte[]]@(0,0,0,11,115,115,104,45,101,100,50,53,53,49,57,0,0,0,32)
        $script:managementKey = 'ssh-ed25519 ' + [Convert]::ToBase64String($header + [byte[]](1..32))
        $script:adminUserSid = [System.Security.Principal.SecurityIdentifier]::new('S-1-5-21-1-2-3-1001')
        $script:standardUserSid = [System.Security.Principal.SecurityIdentifier]::new('S-1-5-21-1-2-3-1002')
        $script:disabledUserSid = [System.Security.Principal.SecurityIdentifier]::new('S-1-5-21-1-2-3-1003')
    }

    It 'accepts one Ed25519 public key and strips the comment' {
        ConvertTo-JindaEd25519PublicKey "$script:managementKey salon admin" | Should Be $script:managementKey
    }

    It 'rejects a private key, extra lines and an invalid Ed25519 blob' {
        { ConvertTo-JindaEd25519PublicKey '-----BEGIN OPENSSH PRIVATE KEY-----' } | Should Throw 'one OpenSSH Ed25519 public key'
        { ConvertTo-JindaEd25519PublicKey ($script:managementKey + [Environment]::NewLine + $script:managementKey) } |
            Should Throw 'one OpenSSH Ed25519 public key'
        { ConvertTo-JindaEd25519PublicKey ('ssh-ed25519 ' + ('A' * 68)) } | Should Throw 'invalid OpenSSH key blob'
    }

    It 'appends once and keeps the previous key text and options' {
        Mock Set-Acl {}
        $path = Join-Path $TestDrive 'authorized_keys'
        $existing = 'restrict ssh-ed25519 previous-key existing comment'
        [IO.File]::WriteAllText($path, $existing)
        Set-JindaSshAuthorizedKey -Path $path -PublicKey $script:managementKey -UserSid $script:standardUserSid
        Set-JindaSshAuthorizedKey -Path $path -PublicKey $script:managementKey -UserSid $script:standardUserSid
        [IO.File]::ReadAllText($path) | Should Be ($existing + [Environment]::NewLine + $script:managementKey + [Environment]::NewLine)
        Assert-MockCalled Set-Acl -Times 2 -Exactly -Scope It -ParameterFilter {
            $AclObject.AreAccessRulesProtected -and
            $AclObject.GetOwner([System.Security.Principal.SecurityIdentifier]).Value -eq 'S-1-5-32-544' -and
            (($AclObject.GetAccessRules($true, $false, [System.Security.Principal.SecurityIdentifier]).IdentityReference.Value |
                Sort-Object) -join ',') -eq 'S-1-5-18,S-1-5-21-1-2-3-1002,S-1-5-32-544'
        }
    }

    It 'preserves restrictions on a copy of the same key that already exists' {
        Mock Set-Acl {}
        $path = Join-Path $TestDrive 'restricted_authorized_keys'
        $existing = 'restrict,command="cmd /c echo example" ' + $script:managementKey + ' old comment'
        [IO.File]::WriteAllText($path, $existing)
        Set-JindaSshAuthorizedKey -Path $path -PublicKey $script:managementKey
        [IO.File]::ReadAllText($path) | Should Be $existing
    }

    It 'uses the administrator file once and the enabled standard user profile' {
        Mock Get-LocalUser {
            [pscustomobject]@{ Name = 'admin'; Enabled = $true; SID = $script:adminUserSid }
            [pscustomobject]@{ Name = 'employee'; Enabled = $true; SID = $script:standardUserSid }
            [pscustomobject]@{ Name = 'disabled'; Enabled = $false; SID = $script:disabledUserSid }
        }
        Mock Get-LocalGroupMember { [pscustomobject]@{ SID = $script:adminUserSid } }
        Mock Get-JindaSshProfilePath { $TestDrive }
        Mock Set-JindaSshAuthorizedKey {}
        Add-JindaOpenSSHManagementKey -PublicKey $script:managementKey
        Assert-MockCalled Set-JindaSshAuthorizedKey -Times 2 -Exactly -Scope It
        Assert-MockCalled Set-JindaSshAuthorizedKey -Times 1 -Exactly -Scope It -ParameterFilter {
            $Path -eq (Join-Path $env:ProgramData 'ssh\administrators_authorized_keys') -and -not $UserSid
        }
        Assert-MockCalled Set-JindaSshAuthorizedKey -Times 1 -Exactly -Scope It -ParameterFilter {
            $Path -eq (Join-Path $TestDrive '.ssh\authorized_keys') -and $UserSid -eq $script:standardUserSid
        }
        Assert-MockCalled Get-JindaSshProfilePath -Times 1 -Exactly -Scope It
    }
}
