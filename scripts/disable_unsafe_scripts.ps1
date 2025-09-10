# Script to re-enable a secure PowerShell execution policy after lab testing
# Identifies script purpose: Restore default RemoteSigned policy

# Section: Set execution policy back to RemoteSigned
# Identifies policy restoration: Allows local scripts, requires remote signatures
try {
    Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
    Write-Host "Execution policy restored to RemoteSigned for the current user."
} catch {
    Write-Host "Error restoring execution policy: $_"
    Write-Host "Ensure you are running as Administrator."
}

# Final confirmation
Write-Host "Verify with 'Get-ExecutionPolicy -Scope CurrentUser' (should show 'RemoteSigned')."