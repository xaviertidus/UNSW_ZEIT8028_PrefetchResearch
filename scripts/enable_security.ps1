# Script to re-enable security features on Windows 11 after lab testing
# Identifies script purpose: Restore protections post-experiment

# Section: Re-enable Tamper Protection
# Identifies tamper protection restoration: Reset registry to default
try {
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows Defender\Features" -Name "TamperProtection" -Value 1 -Force
    Write-Host "Tamper Protection re-enabled."
} catch {
    Write-Host "Error re-enabling Tamper Protection: $_"
}

# Section: Re-enable Windows Defender features
# Identifies Defender restoration: Turn on all protections
try {
    Set-MpPreference -DisableRealtimeMonitoring $false -DisableBehaviorMonitoring $false -DisableScriptScanning $false -DisableIntrusionPreventionSystem $false -DisableIOAVProtection $false -DisableArchiveScanning $false -DisableBlockAtFirstSeen $false -Force
    Write-Host "Windows Defender protections re-enabled."
} catch {
    Write-Host "Error re-enabling Defender: $_"
}

# Section: Re-enable Windows Firewall for all profiles
# Identifies Firewall restoration: Turn on firewall
try {
    Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True
    Write-Host "Windows Firewall re-enabled for all profiles."
} catch {
    Write-Host "Error re-enabling Firewall: $_"
}

# Section: Re-enable User Account Control (UAC)
# Identifies UAC restoration: Reset registry to default
try {
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "EnableLUA" -Value 1 -Force
    Write-Host "UAC re-enabled. Reboot required for full effect."
} catch {
    Write-Host "Error re-enabling UAC: $_"
}

# Final confirmation
Write-Host "Security features re-enabled. Reboot the VM and verify changes."