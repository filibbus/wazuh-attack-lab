# Detection Results & MTTD Analysis

**All trials executed: 25 April 2026 | Agent: RAKU (10.3.13.58) | Times: UTC+1 (BST)**

---

## Summary Table

| # | TTP | Technique | T0 | MTTD | Rule ID | Level | Detected |
|---|-----|-----------|-----|------|---------|-------|----------|
| 1 | T1046 | Nmap Network Recon | 07:28:00 | ~30s | 533 | 3 | ✅ Yes |
| 2 | T1110 | Hydra RDP Brute Force | 16:27:36 | ~2 min | 60115 | 9 | ✅ Yes |
| 3 | T1565 | Mass File Creation (FIM) | 17:30:00 | <1s | 554 | 3 | ✅ Yes |
| 4 | T1070 | Windows Event Log Clearing | 16:30:47 | <1s | 63103 | 5 | ✅ Yes |

---

## T1046 — Network Service Discovery (Nmap)

- **Tool:** Nmap 7.95, SYN scan `-sS -sV`, ports: 22, 80, 135, 139, 443, 445, 3389
- **Open ports found:** TCP/135 (msrpc), TCP/3389 (ms-wbt-server / RDP)
- **Wazuh rule:** 533 | Level 3 | Tactic: Reconnaissance
- **MTTD:** ~30 seconds (intentional debounce in Wazuh scan-pattern rule)
- **Forensic payload:** Source IP, protocol family, targeted ports

## T1110 — Brute Force: RDP (Hydra)

- **Tool:** Hydra 9.6, rockyou.txt wordlist, 4 parallel tasks, target: Administrator
- **Behaviour:** 14 attempts before Windows account-lockout policy tripped
- **Wazuh rule:** 60115 | Level 9 | Tactics: Credential Access + Impact | Techniques: T1110 + T1531
- **MTTD:** ~2 minutes (dominated by Windows lockout threshold, not Wazuh latency)
- **Forensic payload:** Target account, logon ID, caller computer name, Event ID 4740

## T1565 — Data Manipulation: Mass File Creation (FIM)

- **Tool:** PowerShell loop, 50 files in `C:\Temp\SimulatedData`
- **Wazuh rule:** 554 | Level 3 | File Integrity Monitoring (realtime)
- **MTTD:** <1 second (FIM receives filesystem callbacks instantly on file write)
- **Forensic payload:** File paths, timestamps, agent ID

## T1070 — Indicator Removal: Windows Event Log Clearing

- **Tool:** `wevtutil cl Security/System/Application` (elevated PowerShell)
- **Windows event generated:** Event ID 1102 ("The audit log was cleared")
- **Wazuh rule:** 63103 | Level 5 | Tactic: Defense Evasion | Technique: T1070
- **MTTD:** <1 second (Event ID 1102 fires synchronously on log clear)
- **Forensic payload:** Subject user name (Raku), domain, logon ID (0x265350), process ID (1832)
- **Key finding:** Alert persisted on remote manager despite local log destruction

---

## Key Observations

1. **Detection mechanism drives MTTD** — not platform speed. Wazuh adds negligible latency once the underlying OS event exists.
2. **Centralised logging defeats T1070** — the alert was written remotely before the attacker finished clearing local logs.
3. **Level 9 alert (T1110) is operationally actionable** — high-confidence signal that survives analyst triage.
4. **Default ruleset sufficient** — no custom rules were written; all detections used Wazuh's shipped defaults.
