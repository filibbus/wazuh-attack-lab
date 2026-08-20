@echo off
:: =============================================================================
:: Wazuh Active Response — Windows Firewall Block Script
:: Project: Comparative SIEM Detection Performance — MITRE ATT&CK Assessment
:: Author:  Filibbus Daniel Kajang (University of Hertfordshire, 2026)
::
:: Deploy to: C:\Program Files (x86)\ossec-agent\active-response\bin\firewall-drop.cmd
:: Encoding:  ASCII (NOT UTF-8 with BOM — wazuh-execd will silently reject BOM files)
:: Save with: PowerShell Set-Content -Encoding ASCII
::
:: This script reads the Wazuh alert JSON from stdin, extracts the source IP,
:: and blocks it via Windows Firewall using netsh advfirewall.
:: Block rules are namespaced WAZUH_BLOCK_<ip> for audit traceability.
:: =============================================================================

setlocal EnableDelayedExpansion

:: Read entire stdin (Wazuh sends the alert JSON on stdin)
set "INPUT="
for /f "delims=" %%A in ('more') do (
  set "INPUT=!INPUT!%%A"
)

:: Extract srcip field — portable, no jq or external tools required
set "SRCIP="
for /f "tokens=2 delims=:," %%B in ('echo !INPUT! ^| findstr /c:"srcip"') do (
  set "SRCIP=%%~B"
)
set SRCIP=!SRCIP:"=!
set SRCIP=!SRCIP: =!

:: Audit log entry
echo %DATE% %TIME% firewall-drop.cmd invoked — blocking !SRCIP! >> "C:\Program Files (x86)\ossec-agent\active-response\active-responses.log"

:: Apply inbound block rule
netsh advfirewall firewall add rule ^
  name="WAZUH_BLOCK_!SRCIP!" ^
  dir=in ^
  action=block ^
  remoteip=!SRCIP! >> "C:\Program Files (x86)\ossec-agent\active-response\active-responses.log" 2>&1

:: Log completion
echo %DATE% %TIME% firewall-drop.cmd complete — exit 0 >> "C:\Program Files (x86)\ossec-agent\active-response\active-responses.log"

endlocal
exit /b 0
