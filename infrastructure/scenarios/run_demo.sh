#!/usr/bin/env bash
# =============================================================================
# NexusSOC — Live Attack Simulation & Detection Runner (6 Scenarios)
#
#   ./run_demo.sh             interactive — press Enter between scenarios
#   ./run_demo.sh --auto      hands-free  — fixed pause between scenarios
#   ./run_demo.sh --auto 5    hands-free with a 5s pause
# =============================================================================
set -u
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${DIR}/lib.sh"

AUTO=0; PAUSE=8
[[ "${1:-}" == "--auto" ]] && { AUTO=1; [[ -n "${2:-}" ]] && PAUSE="$2"; }

SCENARIOS=(
  "01_ssh_bruteforce.sh|SSH Brute Force|100001"
  "02_privilege_escalation.sh|Privilege Escalation (sudo)|100002"
  "03_suspicious_process.sh|Suspicious Recon Process|100003"
  "04_file_integrity.sh|Critical File Integrity Violation|100004"
  "05_web_flood.sh|Web Error Flood (Active Scan)|100005"
  "06_backdoor_user.sh|Backdoor User Creation|100006"
)
declare -a RESULTS

pause_between() {
  if (( AUTO )); then countdown "${PAUSE}" "next scenario in"
  else
    printf '\n%s   ⏸  Press [Enter] to launch the next scenario…%s ' "${C_YEL}" "${C_RST}"
    read -r _ </dev/tty || true
  fi
}

clear 2>/dev/null || true
cat <<BANNER_MSG

${C_CYN}${C_BOLD}╔══════════════════════════════════════════════════════════════════════╗
║   NexusSOC — AUTOMATED DETECTION & INCIDENT RESPONSE PIPELINE        ║
║   Wazuh SIEM  →  TheHive SOAR  →  Cortex Threat Intel  →  Grafana    ║
╚══════════════════════════════════════════════════════════════════════╝${C_RST}

 6 attack scenarios will be simulated against ${C_BOLD}${AGENT_NAME}${C_RST}:
   ${C_BLU}1.${C_RST} Attack execution on monitored Linux endpoint
   ${C_BLU}2.${C_RST} Detection via custom NexusSOC Wazuh rule (MITRE ATT&CK mapped)
   ${C_BLU}3.${C_RST} Automated incident case creation in TheHive
   ${C_BLU}4.${C_RST} Real-time SOC visibility in Grafana dashboard
BANNER_MSG

step "Environment Pre-flight Check"
active=$(docker exec "${MANAGER_CONTAINER}" /var/ossec/bin/agent_control -l 2>/dev/null | grep -c "${AGENT_NAME}.*Active")
if (( active >= 1 )); then ok "Agent ${AGENT_NAME} is Active and connected to Wazuh Manager"
else fail "Agent ${AGENT_NAME} is NOT active — run ./start.sh first."; fi
intd=$(docker exec "${MANAGER_CONTAINER}" /var/ossec/bin/wazuh-control status 2>/dev/null | grep -c "wazuh-integratord is running")
(( intd >= 1 )) && ok "TheHive integration (wazuh-integratord) active" || info "wazuh-integratord inactive — TheHive cases may not generate."
curl -s -o /dev/null -w '' http://localhost:3000/api/health 2>/dev/null && ok "Grafana reachable — http://localhost:3000" || info "Grafana unreachable."
curl -s -o /dev/null http://localhost:9000/api/status 2>/dev/null && ok "TheHive reachable — http://localhost:9000" || info "TheHive unreachable."

if (( ! AUTO )); then
  printf '\n%s   ⏸  Ready. Press [Enter] to start the simulation…%s ' "${C_YEL}" "${C_RST}"
  read -r _ </dev/tty || true
fi

i=0
for entry in "${SCENARIOS[@]}"; do
  script="${entry%%|*}"; rest="${entry#*|}"; name="${rest%%|*}"; rid="${rest##*|}"
  bash "${DIR}/${script}"; rc=$?
  if (( rc == 0 )); then RESULTS+=("${C_GRN}✓ PASS${C_RST}|${rid}|${name}")
  else RESULTS+=("${C_RED}✗ FAIL${C_RST}|${rid}|${name}"); fi
  (( ++i < ${#SCENARIOS[@]} )) && pause_between
done

sep="══════════════════════════════════════════════════════════════════════"
printf '\n%s%s%s\n' "${C_CYN}${C_BOLD}" "${sep}" "${C_RST}"
printf '%s  NexusSOC — SIMULATION SUMMARY%s\n' "${C_CYN}${C_BOLD}" "${C_RST}"
printf '%s%s%s\n' "${C_CYN}${C_BOLD}" "${sep}" "${C_RST}"
pass=0
for r in "${RESULTS[@]}"; do
  IFS='|' read -r st rid nm <<< "$r"
  printf '  %b  Rule %s  —  %s\n' "$st" "$rid" "$nm"
  [[ "$st" == *PASS* ]] && ((pass++))
done
printf '%s%s%s\n' "${C_DIM}" "${sep}" "${C_RST}"
printf '  %s%d/6 scenarios detected and escalated.%s\n' "${C_BOLD}" "$pass" "${C_RST}"
cat <<FOOTER_MSG

 Next Steps for Analysts:
   ${C_BLU}•${C_RST} Incident Cases   →  ${C_BOLD}http://localhost:9000${C_RST}  (wazuh@thehive.local / SocLab_TheHive2026!)
   ${C_BLU}•${C_RST} Threat Intel     →  Run Cortex analyzers (VirusTotal / AbuseIPDB) on Case Observables
   ${C_BLU}•${C_RST} Live Dashboard   →  ${C_BOLD}http://localhost:3000${C_RST}  (Folder: SOC)
FOOTER_MSG
(( pass == 6 ))
