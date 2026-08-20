# Lab Setup Guide

Step-by-step instructions to replicate the four-node Wazuh SIEM testbed.

---

## 1. Network Architecture

Deploy all VMs on VMware Workstation Pro using **Bridged** networking mode. This gives each VM a real IP on your physical LAN, avoiding NAT translation issues with agent–manager communication.

| Node | OS | Role |
|------|-----|------|
| Ubuntu Server | Ubuntu 24.04 LTS | Wazuh Manager 4.14.4 |
| RAKU | Windows 11 Enterprise | Wazuh Agent 4.14.3 + target |
| Kali | Kali Linux 2025.4 | Attacker |
| WinServer | Windows Server 2022 | Secondary target (optional) |

---

## 2. Install Wazuh Manager (Ubuntu)

```bash
# Download and run the official all-in-one installer
curl -sO https://packages.wazuh.com/4.14/wazuh-install.sh
sudo bash wazuh-install.sh -a
```

Note the admin password from the installer output. Dashboard accessible at `https://<manager-ip>`.

---

## 3. Configure Windows Agent (RAKU)

**a) Download and install Wazuh Agent 4.14.3** from https://packages.wazuh.com

**b) Register the agent:**
```bash
# On the manager
sudo /var/ossec/bin/manage_agents  # Add agent, get key
```

```powershell
# On Windows (as Administrator)
& "C:\Program Files (x86)\ossec-agent\agent-auth.exe" -m <MANAGER_IP>
```

**c) Apply agent configuration** — add contents of `config/ossec_agent.conf` to:
`C:\Program Files (x86)\ossec-agent\ossec.conf`

**d) Configure Windows Audit Policy:**
```
Group Policy > Windows Settings > Security Settings > Advanced Audit Policy
> Account Logon: Success + Failure
> Logon/Logoff: Success + Failure
```

**e) Install Sysmon:**
```powershell
.\Sysmon64.exe -accepteula -i sysmonconfig.xml
```

**f) Start the agent:**
```powershell
Start-Service WazuhSvc
```

---

## 4. Install Kali Tools

```bash
sudo apt update
sudo apt install nmap hydra -y
sudo gunzip /usr/share/wordlists/rockyou.txt.gz
```

---

## 5. Configure Active Response (Optional)

**a) Manager side** — add `config/ossec_active_response.conf` to `/var/ossec/etc/ossec.conf`:
```bash
sudo nano /var/ossec/etc/ossec.conf
# Paste the XML before </ossec_config>
sudo systemctl restart wazuh-manager
```

**b) Agent side** — deploy `config/firewall-drop.cmd`:
```powershell
# Save as ASCII encoding (critical — BOM causes silent rejection)
Set-Content -Path "C:\Program Files (x86)\ossec-agent\active-response\bin\firewall-drop.cmd" `
            -Value (Get-Content firewall-drop.cmd) `
            -Encoding ASCII
Restart-Service WazuhSvc
```

---

## 6. Run the Lab

```bash
# Terminal 1: Monitor on Ubuntu Manager
bash scripts/wazuh_monitor.sh

# Terminal 2: Kali attacks
sudo bash scripts/kali_attack_simulation.sh

# Terminal 3: Windows attacks (run as Administrator on RAKU)
.\scripts\windows_attack_simulation.ps1
```

Watch Terminal 1 for alerts with Rule IDs: **533, 554, 60115, 63103**
