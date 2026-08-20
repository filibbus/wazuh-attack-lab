# =============================================================================
# T1565 + T1070 Windows Attack Simulation Script
# Project: Comparative SIEM Detection Performance — MITRE ATT&CK Assessment
# Author:  Filibbus Daniel Kajang (University of Hertfordshire, 2026)
# Run as: Administrator on Windows 11 agent
#
# WARNING: Run ONLY against systems you own or have explicit authorisation to
# test. Use of this script against third-party systems may be unlawful.
# =============================================================================

Write-Host "=============================================="
Write-Host " Wazuh SIEM Evaluation — Windows Simulation"
Write-Host " Host: $env:COMPUTERNAME"
Write-Host " $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Write-Host "=============================================="

# ── T1565: Data Manipulation — Mass File Creation (FIM trigger) ───────────────
$dir = "C:\Temp\SimulatedData"
Write-Host ""
Write-Host "[*] T1565 — Data Manipulation: Mass File Creation"
Write-Host "[+] T0 (file creation start): $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff')"

New-Item -ItemType Directory -Path $dir -Force | Out-Null
1..50 | ForEach-Object {
    "synthetic_data_entry_$_ $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" |
        Out-File "$dir\file_$_.txt"
}
Write-Host "[+] 50 files created in $dir"
Write-Host "[+] T1565 complete. Check Wazuh for Rule 554 (Level 3, FIM)."

Start-Sleep -Seconds 5

# ── T1070: Indicator Removal — Clear Windows Event Logs ──────────────────────
Write-Host ""
Write-Host "[*] T1070 — Indicator Removal: Windows Event Log Clearing"
Write-Host "[+] T0 (log clear start): $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff')"

wevtutil cl Security
wevtutil cl System
wevtutil cl Application
Write-Host "[+] Security, System, Application logs cleared."
Write-Host "[+] T1070 complete. Check Wazuh for Rule 63103 (Level 5)."

Write-Host ""
Write-Host "[+] Done."
