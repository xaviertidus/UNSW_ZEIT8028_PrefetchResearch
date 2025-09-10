# Script to disable key security features on Windows 11 for lab vulnerability testing
# Identifies script purpose: Temporarily make OS vulnerable for controlled forensic experiment

# Section: Disable Tamper Protection (required for Defender changes)
# Identifies tamper protection handling: Modify registry to allow Defender modifications
try {
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows Defender\Features" -Name "TamperProtection" -Value 0 -Force
    Write-Host "Tamper Protection disabled."
} catch {
    Write-Host "Failed to disable Tamper Protection. May require reboot or manual intervention."
}

# Section: Disable Windows Defender features
# Identifies Defender disabling: Turn off real-time, behavior, and other protections
try {
    Set-MpPreference -DisableRealtimeMonitoring $true -DisableBehaviorMonitoring $true -DisableScriptScanning $true -DisableIntrusionPreventionSystem $true -DisableIOAVProtection $true -DisableArchiveScanning $true -DisableBlockAtFirstSeen $true -Force
    Write-Host "Windows Defender protections disabled."
} catch {
    Write-Host "Error disabling Defender: $_"
}

# Section: Disable Windows Firewall for all profiles
# Identifies Firewall disabling: Turn off firewall to allow unrestricted network access
try {
    Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled False
    Write-Host "Windows Firewall disabled for all profiles."
} catch {
    Write-Host "Error disabling Firewall: $_"
}

# Section: Disable User Account Control (UAC)
# Identifies UAC disabling: Set registry to bypass prompts
try {
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "EnableLUA" -Value 0 -Force
    Write-Host "UAC disabled. Reboot required for full effect."
} catch {
    Write-Host "Error disabling UAC: $_"
}

# Final confirmation
Write-Host "Security features disabled. Reboot the VM and verify changes. Use re-enable_security.ps1 to restore."