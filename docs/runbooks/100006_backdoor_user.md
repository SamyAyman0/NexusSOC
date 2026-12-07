# Runbook — Rule 100006: Unauthorized Local Account Creation (Backdoor User)

- **Rule ID:** `100006` (Level 12 — High/Critical)
- **MITRE ATT&CK:** `T1136.001` — Persistence: Create Account (Local Account)
- **Log Source:** `/var/log/auth.log` (`useradd`)

## 1. Triage & Verification
1. Inspect the generated TheHive case and Wazuh alert payload (`data.dstuser`, `data.uid`, `data.shell`).
2. Verify whether an approved change ticket exists for creating the user account.
3. Check `/etc/passwd`, `/etc/shadow`, and `/etc/sudoers` for unauthorized privilege grants or UID `0` assignments.

## 2. Containment & Eradication
1. Lock and remove the unauthorized user account immediately (`usermod -L <user> && userdel -r <user>`).
2. Audit active SSH keys (`~/.ssh/authorized_keys`), cron jobs (`crontab -l`), and active sessions (`who`, `lastlog`).

## 3. Recovery & Lessons Learned
- Enforce centralized identity management and restrict `useradd`/`adduser` execution via strict `sudo` policies.
