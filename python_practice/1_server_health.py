#!/usr/bin/env python3
"""
################################################################################
SCRIPT: Server Health Check
PURPOSE: Monitor and display critical server metrics in real-time
         (CPU usage, Memory usage, Disk usage, System uptime)
USAGE: python3 1_server_health.py
EXAMPLE: python3 1_server_health.py
OUTPUT: Shows CPU%, Memory%, Disk%, and uptime information
NOTE: Uses system commands (top, free, df, uptime) - works on Linux/Mac
################################################################################
"""

import os
import subprocess

print("\n=== Server Health Check ===")
print("=" * 50)
print()

# 1. CPU Usage - Shows percentage of CPU being used by system
# Command: top -bn1 = run top once, grep Cpu(s) = find CPU line, awk = extract value
cpu = os.popen("top -bn1 | grep 'Cpu(s)' | awk '{print $2}'").read().strip()
print(f"CPU Usage: {cpu}")  # Example output: 25.3%

# 2. Memory Usage - Shows percentage of RAM being used
# Command: free = show memory info, awk = calculate used/total * 100
mem = os.popen("free | grep Mem | awk '{print ($3/$2)*100}'").read().strip()
print(f"Memory Usage: {mem}%")  # Example output: 45.2%

# 3. Disk Usage - Shows percentage of root filesystem (/) being used
# Command: df = disk free, tail -1 = last line, awk = get 5th column (percentage)
disk = os.popen("df / | tail -1 | awk '{print $5}'").read().strip()
print(f"Disk Usage: {disk}")  # Example output: 72%

# 4. Uptime - Shows how long system has been running without reboot
# Command: uptime = system uptime, grep/sed = extract "up X days" part
uptime = os.popen("uptime | grep -o 'up.*,' | sed 's/,//'").read().strip()
print(f"Uptime: {uptime}")  # Example output: "up 5 days 3:45"

print()
