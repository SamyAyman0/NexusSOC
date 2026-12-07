#!/usr/bin/env bash
# Scenario 6 — Local Backdoor User Creation (Wazuh rule 100006)
set -u
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

banner "6/6" "Backdoor User Creation (Persistence)" "100006" "T1136.001 — Create Account: Local Account"

step "Context"
info "An attacker with root/sudo access creates a hidden local user for persistence."
info "NexusSOC custom rule 100006 detects useradd events in /var/log/auth.log."

step "Arming verification"
arm_verification

step "Executing attack: creating unauthorized local user 'backdoor_admin'"
cmd "useradd -m -s /bin/bash backdoor_admin"
docker exec "${AGENT_CONTAINER}" bash -c '
  userdel -r backdoor_admin 2>/dev/null || true
  useradd -m -s /bin/bash backdoor_admin
' 2>/dev/null
printf '   %s→ Local user backdoor_admin created on %s%s\n' "${C_DIM}" "${AGENT_CONTAINER}" "${C_RST}"

step "Waiting for Wazuh correlation"
countdown 8 "logcollector → manager → analysisd"

step "Verification"
verify_wazuh_alert 100006 "${BASE_ALERTS}"; A=$?
verify_thehive_case 100006 "${BASE_INTLOG}"; C=$?

# Cleanup test backdoor user after detection
docker exec "${AGENT_CONTAINER}" userdel -r backdoor_admin 2>/dev/null || true
exit $A
