#!/usr/bin/env python3
"""
################################################################################
SCRIPT: Systemd Service Management
PURPOSE: Control and monitor systemd services (nginx, mysql, docker, etc.)
         using start, stop, restart, status commands
USAGE: python3 8_service_management.py <service_name> <action>
EXAMPLES:
  python3 8_service_management.py nginx start    # Start nginx web server
  python3 8_service_management.py mysql restart  # Restart MySQL database
  python3 8_service_management.py docker stop    # Stop Docker daemon
OUTPUT: Executes service command and shows status/results
NOTE: start/stop/restart require sudo (passwordless sudo recommended)
      Valid actions: start, stop, restart, status
################################################################################
"""

import sys
import os

print("\n=== Systemd Service Management ===")
print("=" * 50)
print()

# Check if user provided service name and action
if len(sys.argv) < 3:
    print("Usage: python3 8_service_management.py <service_name> <action>")
    print()
    print("Actions: start, stop, restart, status")
    print()
    print("Examples:")
    print("  python3 8_service_management.py nginx start")
    print("  python3 8_service_management.py mysql restart")
    print("  python3 8_service_management.py docker status")
    print()
    sys.exit(1)

# Get parameters from command line
service = sys.argv[1]  # Service name (nginx, mysql, docker, etc.)
action = sys.argv[2]  # Action to perform

# Define available actions and their corresponding systemctl commands
# This dictionary maps user actions to systemctl commands
actions = {
    # start/stop/restart use sudo (requires root privileges)
    "start": f"sudo systemctl start {service}",
    "stop": f"sudo systemctl stop {service}",
    "restart": f"sudo systemctl restart {service}",
    # status does not require sudo (read-only command)
    "status": f"systemctl status {service} --no-pager | head -5"
}

# Check if action is valid
if action not in actions:
    print(f"Error: Unknown action '{action}'")
    print()
    print("Valid actions: start, stop, restart, status")
    print()
    sys.exit(1)

# Execute the systemctl command
print(f"{action.upper()} {service}...")
print("-" * 50)
os.system(actions[action])

print()
