# PrefetchResearch Project

This project contains scripts and documentation for conducting original research on the Microsoft Windows Prefetch artefact as part of the ZEIT8028 Digital Forensics Assessment 3. The goal is to simulate a phishing attack using a mock intranet page, establish a Netcat reverse shell to exfiltrate a sensitive file (`company-secret-video.mp4`), and analyze Prefetch files to determine the infection source and timeline.

## Project Overview

- **Purpose**: Investigate the forensic value of Prefetch files by simulating an infection on a Windows 11 VM (user z5626926), exfiltrating `C:\Users\z5626926\Documents\company-secret-video.mp4`, and parsing Prefetch data to trace browser (msedge.exe) and PowerShell activity.
- **Scripts**: PowerShell scripts to manage the environment, a Python script for Prefetch analysis, and a bash script to host the mock intranet.
- **Target Environment**: Isolated VMs (Windows 11 in UTM, Kali Linux at 192.168.64.7).

## Project Structure

- `README.md`: This file, providing project documentation.
- `scripts/`: Directory containing PowerShell and Python scripts for environment setup and analysis.
- `web/`: Directory with mock intranet files and payload.

## Scripts

### PowerShell Scripts (in `scripts/`)
- `clear_prefetch.ps1`: Deletes all files in `C:\Windows\Prefetch` to start with a clean baseline.
  - **Usage**: Run as Administrator on Windows 11, confirm with 'Y'.
  - **Output**: Console messages confirming deletions.
- `disable_security.ps1`: Disables Windows Defender, Firewall, and UAC to make the VM vulnerable.
  - **Usage**: Run as Administrator after enabling unsafe scripts.
  - **Output**: Confirmation of disabled features; reboot recommended.
- `re-enable_security.ps1`: Restores Defender, Firewall, and UAC settings.
  - **Usage**: Run as Administrator post-experiment.
  - **Output**: Confirmation of re-enabled features; reboot recommended.
- `enable_unsafe_scripts.ps1`: Sets PowerShell execution policy to `Unrestricted` for the current user.
  - **Usage**: Run as Administrator before other scripts.
  - **Output**: Policy change confirmation; verify with `Get-ExecutionPolicy`.
- `re-enable_unsafe_scripts.ps1`: Restores PowerShell execution policy to `RemoteSigned`.
  - **Usage**: Run as Administrator after experiment.
  - **Output**: Policy restoration confirmation; verify with `Get-ExecutionPolicy`.

### Python Script (in `scripts/`)
- `prefetch_inspector.py`: Parses Prefetch files from a specified directory to extract version, timestamps, and filenames, with debug logging to validate operation.
  - **Usage**: Run with Python 3, e.g., `python3 prefetch_inspector.py /home/z5626926/Desktop/prefetch`.
  - **Output**: Console print of parsed Prefetch data with debug info.

### Web Hosting Scripts and Files (in `web/`)
- `index.html`: Mock intranet page with a link to download `resume.docx.ps1`, simulating a phishing attack.
  - **Usage**: Served via `start_webserver.sh` on port 80.
- `resume.docx.ps1`: PowerShell reverse shell script to establish a Netcat connection and exfiltrate `company-secret-video.mp4`.
  - **Usage**: Downloaded from `http://intranet` and executed on Windows 11.
- `start_webserver.sh`: Bash script to start a Python HTTP server on port 80, hosting `index.html` and `resume.docx.ps1`.
  - **Usage**: Run with `sudo ./start_webserver.sh` from the `web/` directory.

## Setup Instructions

1. **Create Project Folder**:
   - Place this project in `UNSW_ZEIT8028_Assignment3/PrefetchResearch/` on your Mac or Kali.
2. **VM Environment**:
   - **Windows 11 VM**: In UTM, ensure admin access, security settings disabled.
   - **Kali Linux VM**: Configure at 192.168.64.7, install Python 3.
   - Use an isolated network (e.g., NAT).
3. **Prepare Scripts**:
   - Copy PowerShell scripts to `C:\Users\z5626926\Scripts\` on Windows 11.
   - Copy Python and web scripts to respective directories on Kali.
4. **Initial Configuration**:
   - On Windows 11, run `enable_unsafe_scripts.ps1` and `disable_security.ps1`.
   - On Kali, ensure `~/Desktop/prefetch` contains exported Prefetch files.

## Usage Instructions

1. **Clean Environment**:
   - On Windows 11, run `clear_prefetch.ps1` to empty the Prefetch folder.
2. **Vulnerabilize OS**:
   - Run `disable_security.ps1` on Windows 11.
   - Reboot and verify (e.g., Defender off).
3. **Simulate Infection**:
   - On Kali, start the web server with `start_webserver.sh`.
   - On Windows 11, edit `C:\Windows\System32\drivers\etc\hosts` to add `192.168.64.7 intranet`.
   - Open `http://intranet` in Edge, download `resume.docx.ps1`, and execute:
     ```
     powershell -ExecutionPolicy Bypass -File C:\Users\z5626926\Downloads\resume.docx.ps1
     ```
   - On Kali, start Netcat:
     ```
     nc -lvp 4444
     ```
   - Run commands (e.g., `dir`, `exfil`) to generate Prefetch activity and exfiltrate `company-secret-video.mp4`.
4. **Export Prefetch Files**:
   - On Windows 11, copy `C:\Windows\Prefetch` to `C:\Users\z5626926\Documents\PrefetchBackup`.
   - Transfer to Kali: `scp -r PrefetchBackup z5626926@192.168.64.7:/home/z5626926/Desktop/prefetch`.
5. **Analyze Prefetch**:
   - On Kali, run:
     ```
     python3 scripts/prefetch_inspector.py /home/z5626926/Desktop/prefetch
     ```
   - Document output with screenshots.
6. **Restore Environment**:
   - On Windows 11, run `re-enable_unsafe_scripts.ps1` and `re-enable_security.ps1`.
   - Reboot and verify settings.

## Notes
- **Safety**: Use these scripts in lab VMs only.
- **Validation**: The Python script successfully parsed Prefetch files, showing version 30, magic MAM, and relevant strings (e.g., resume.docx.ps1, company-secret-video.mp4).
- **Adjustments**: Modify paths (e.g., Kali username) or offsets in `prefetch_inspector.py` if needed.
- **Documentation**: Include screenshots of script outputs, Netcat sessions, and browser downloads in your report appendices.

## Contribution
This project is an individual effort for ZEIT8028 Assessment 3, demonstrating original research on Prefetch forensics with a custom Python tool and manual export due to encryption challenges.