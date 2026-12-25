# NexusSOC — Integrated Detection & Incident Response Platform

**NexusSOC** is a containerized Security Operations Center (SOC) architecture designed for real-time threat detection, automated incident escalation, and threat intelligence enrichment.

## Architecture & Stack
- **SIEM & EDR:** Wazuh v4.7.4 (Manager, Indexer, Dashboard, and Linux Endpoints)
- **SOAR / Case Management:** TheHive 5 (Automated incident creation via custom Wazuh integration)
- **Threat Intelligence & Enrichment:** Cortex 3 (VirusTotal & AbuseIPDB analyzers)
- **Visualization:** Grafana (Real-time SOC metrics & MITRE ATT&CK coverage)
- **Infrastructure:** Docker & Docker Compose

## Custom Detection Rules & MITRE ATT&CK Coverage

| Rule ID | Attack Scenario | Severity | MITRE ATT&CK |
| :--- | :--- | :---: | :--- |
| `100001` | SSH Brute Force Attack | 10 | `T1110` — Brute Force |
| `100002` | Privilege Escalation (`sudo`) | 10 | `T1548.003` — Sudo & Sudo Caching |
| `100003` | Suspicious Recon Tool Execution (`nmap` / `nc`) | 9 | `T1046` — Network Service Discovery |
| `100004` | Critical System File Integrity Violation (`/etc/passwd`, `/etc/sudoers`) | 15 | `T1098` — Account Manipulation |
| `100005` | Web Vulnerability Scanning / HTTP 4xx Flood | 8 | `T1595` — Active Scanning |
| `100006` | Unauthorized Local Backdoor User Creation | 12 | `T1136.001` — Local Account Creation |

## Quick Start
1. Copy `.env.example` to `.env` and set your `VIRUSTOTAL_API_KEY` and `ABUSEIPDB_API_KEY`.
2. Deploy the stack: `./start.sh`
3. Run the 6-scenario live attack demo: `cd infrastructure/scenarios && ./run_demo.sh --auto 5`

## Service Endpoints
- **Wazuh Dashboard:** `https://localhost:443`
- **TheHive SOAR:** `http://localhost:9000`
- **Cortex Analyzers:** `http://localhost:9001`
- **Grafana SOC Overview:** `http://localhost:3000`




## License

© 2026 Samy Ayman. All Rights Reserved.

This project is publicly visible for **viewing and evaluation purposes only**. Unauthorized copying, modification, redistribution, or reuse of any part of this repository is prohibited without explicit written permission.

