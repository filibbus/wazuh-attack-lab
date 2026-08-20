# wazuh-attack-lab

**Empirical MITRE ATT&CK Detection Assessment — Wazuh 4.14 SIEM Testbed**

MSc Cyber Security Final Project | University of Hertfordshire | Filibbus Daniel Kajang | 2026

---

## Overview

This repository contains the reproducible artefacts from an empirical evaluation of Wazuh 4.14's detection performance against four MITRE ATT&CK techniques on a Windows 11 endpoint.

The project designed and operated an isolated four-node lab, executed real attack simulations using Kali Linux tools, and measured Mean Time To Detect (MTTD) for each technique under controlled conditions. **All four techniques were successfully detected by Wazuh out-of-the-box**, with MTTD ranging from sub-second to approximately two minutes.

---

## Lab Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Isolated Lab Network                      │
│                                                             │
│  ┌──────────────────┐        ┌──────────────────────────┐  │
│  │   Kali Linux     │──────▶│   Windows 11 (RAKU)      │  │
│  │   2025.4         │        │   Wazuh Agent 4.14.3     │  │
│  │   10.3.10.151    │        │   10.3.13.58             │  │
│  │   Attacker       │        │   Primary Target          │  │
│  └──────────────────┘        └──────────┬───────────────┘  │
│                                         │ alerts            │
│  ┌──────────────────┐                   ▼                   │
│  │  Windows Server  │        ┌──────────────────────────┐  │
│  │  2022            │        │   Ubuntu 24.04 LTS        │  │
│  │  10.3.15.78      │        │   Wazuh Manager 4.14.4   │  │
│  │  Secondary Target│        │   10.3.8.247             │  │
│  └──────────────────┘        └──────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

All VMs deployed on VMware Workstation Pro 17, Bridged networking mode.

---

## Techniques Tested

| # | MITRE TTP | Tactic | Technique | Tool | Rule ID | Level | MTTD | Detected |
|---|-----------|--------|-----------|------|---------|-------|------|----------|
| 1 | T1046 | Reconnaissance | Network Service Discovery | Nmap 7.95 | 533 | 3 | ~30s | ✅ Yes |
| 2 | T1110 | Credential Access | Brute Force: RDP | Hydra 9.6 | 60115 | 9 | ~2 min | ✅ Yes |
| 3 | T1565 | Impact | Data Manipulation: Mass File Creation | PowerShell | 554 | 3 | <1s | ✅ Yes |
| 4 | T1070 | Defense Evasion | Indicator Removal: Clear Event Logs | wevtutil | 63103 | 5 | <1s | ✅ Yes |

---

## Repository Structure

```
wazuh-attack-lab/
│
├── README.md                          # This file
│
├── scripts/
│   ├── kali_attack_simulation.sh      # T1046 (Nmap) + T1110 (Hydra) — Kali Linux
│   ├── windows_attack_simulation.ps1  # T1565 (FIM) + T1070 (log clear) — Windows
│   └── wazuh_monitor.sh               # Real-time alert monitor — Wazuh Manager
│
├── config/
│   ├── ossec_agent.conf               # Windows agent configuration (ossec.conf excerpt)
│   ├── ossec_active_response.conf     # Manager Active Response config (ossec.conf extension)
│   └── firewall-drop.cmd              # Windows Active Response script (agent-side)
│
└── docs/
    ├── results.md                     # MTTD results and analysis
    └── setup.md                       # Step-by-step lab setup guide
```

---

## Key Findings

**1. All four ATT&CK techniques were detected without rule tuning.**
Wazuh's default ruleset detected every technique, demonstrating out-of-the-box capability relevant to SME deployments.

**2. MTTD is driven by detection mechanism, not platform latency.**
- Sub-second MTTD for FIM (T1565) and log-clearing (T1070): the OS fires the event the instant the action occurs
- ~30 second MTTD for network scan (T1046): intentional debounce in Wazuh's scan detection rule
- ~2 minute MTTD for brute force (T1110): dominated by Windows account-lockout policy threshold, not Wazuh latency

**3. Centralised logging defeats indicator removal.**
When the attacker cleared Windows Event Logs (T1070), the alert had already been written to `/var/ossec/logs/alerts/alerts.json` on the remote manager — beyond the attacker's reach. This empirically demonstrates the value of centralised SIEM.

**4. Active Response — partial validation.**
The Wazuh Active Response framework (automated Windows Firewall IP block on Rule 60115) was fully configured and the framework confirmed alive. The live-fire trial showed the detection chain working end-to-end; however, the firewall-drop command on the Windows agent did not visibly execute. The attack was neutralised by native Windows account-lockout policy. Dispatch-side debugging is identified as the primary next step.

**5. Azure Arc procurement barrier documented.**
An attempted comparison with Microsoft Sentinel was blocked by Azure Arc error AZCM0042 — a consumer Azure AD tenant restriction that disproportionately affects students and SMEs. This is documented as a procurement-stage finding rather than an experimental failure.

---

## Prerequisites

### Wazuh Manager (Ubuntu 24.04 LTS)
- Wazuh 4.14.4 installed via official all-in-one script
- Default ruleset (no custom rules added)

### Windows 11 Agent (RAKU)
- Wazuh Agent 4.14.3 registered to manager
- Sysmon installed and running
- Windows Audit Policy: Account Logon and Logon/Logoff set to log Success + Failure
- `C:\Temp\SimulatedData` directory created (or let the PS script create it)

### Kali Linux Attacker
- Nmap: `sudo apt install nmap`
- Hydra: `sudo apt install hydra`
- rockyou.txt: `sudo gunzip /usr/share/wordlists/rockyou.txt.gz`

---

## Usage

### 1. Start the Wazuh alert monitor (on Ubuntu Manager)
```bash
bash scripts/wazuh_monitor.sh
```

### 2. Run Kali attack simulation (T1046 + T1110)
```bash
sudo bash scripts/kali_attack_simulation.sh
```

### 3. Run Windows attack simulation (T1565 + T1070)
```powershell
# Run as Administrator on Windows 11 agent
.\scripts\windows_attack_simulation.ps1
```

### 4. Observe alerts in the monitor terminal
Expected rule IDs: `533` (T1046), `60115` (T1110), `554` (T1565), `63103` (T1070)

---

## Active Response Setup

To configure automated IP blocking on brute-force detection:

1. Add `config/ossec_active_response.conf` to `/var/ossec/etc/ossec.conf` on the manager
2. Deploy `config/firewall-drop.cmd` to `C:\Program Files (x86)\ossec-agent\active-response\bin\` on the Windows agent (save as ASCII encoding)
3. Restart both manager and agent services

See `docs/setup.md` for the full step-by-step procedure.

---

## Ethical Notice

All offensive activity in this project was conducted against systems under the author's exclusive control in an isolated laboratory environment. No third-party systems were targeted. The use of penetration-testing tools (Nmap, Hydra) was carried out in compliance with the Computer Misuse Act 1990.

**These scripts must only be used against systems you own or have explicit written authorisation to test.**

---

## Author

**Filibbus Daniel Kajang**
MSc Cyber Security — University of Hertfordshire (2026)
[linkedin.com/in/filibbus-kajang-515457176](https://www.linkedin.com/in/filibbus-kajang-515457176)

---

## Acknowledgements

University of Hertfordshire | Module 7COM1039 | Supervisor feedback incorporated at Interim Project Review stage.
