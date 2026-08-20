#!/usr/bin/env bash
# =============================================================================
# Wazuh Real-Time Alert Monitor
# Filters alerts.json for the four technique-specific rule IDs used in the lab
# Run on: Ubuntu Wazuh Manager
# =============================================================================

echo "[*] Monitoring Wazuh alerts for Rules: 533 | 554 | 60115 | 63103"
echo "[*] Press Ctrl+C to stop."
echo ""

sudo tail -f /var/ossec/logs/alerts/alerts.json \
  | grep --color=always --line-buffered \
      -E '"id":"(533|60115|554|63103)"'
