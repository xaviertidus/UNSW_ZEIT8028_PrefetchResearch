# Clear Prefetch folder on Windows 11 to start with a clean baseline
# Identifies script purpose: Reset Prefetch for controlled experiment

# Define the Prefetch directory path
$prefetchPath = "C:\Windows\Prefetch"

# Check if the directory exists to avoid errors
if (Test-Path $prefetchPath) {
    # Get all files in the Prefetch folder
    $prefetchFiles = Get-ChildItem -Path $prefetchPath -File

    # Confirm deletion with user (optional safeguard)
    $confirmation = Read-Host "This will delete all Prefetch files in $prefetchPath. Proceed? (Y/N)"
    if ($confirmation -eq 'Y' -or $confirmation -eq 'y') {
        # Delete each file, suppressing errors if locked
        foreach ($file in $prefetchFiles) {
            try {
                Remove-Item -Path $file.FullName -Force
                Write-Host "Deleted: $($file.Name)"
            } catch {
                Write-Host "Failed to delete $($file.Name). May be in use. Skip."
            }
        }
        Write-Host "Prefetch folder cleared successfully."
    } else {
        Write-Host "Deletion cancelled by user."
    }
} else {
    Write-Host "Prefetch directory not found. No action taken."
}