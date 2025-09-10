# Script to enable execution of unsafe scripts on Windows 11 for lab testing
# Identifies script purpose: Set PowerShell execution policy to Unrestricted

# Section: Set execution policy to Unrestricted
# Identifies policy change: Allows all scripts to run without signatures
try {
    Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy Unrestricted -Force
    Write-Host "Execution policy set to Unrestricted for the current user. Unsafe scripts can now run."
} catch {
    Write-Host "Error setting execution policy: $_"
    Write-Host "Ensure you are running as Administrator. Try again or check Group Policy settings."
}

# Final confirmation
Write-Host "Verify with 'Get-ExecutionPolicy -Scope CurrentUser' (should show 'Unrestricted')."
Write-Host "Use re-enable_unsafe_scripts.ps1 to restore a secure policy after testing."