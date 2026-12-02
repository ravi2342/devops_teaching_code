#!/bin/bash
################################################################################
# SCRIPT: Real-time System Monitoring
# PURPOSE: Display current system performance metrics (CPU, memory, disk, load)
#          and identify resource-hungry processes
# USAGE: ./6_monitor_system.sh
# OUTPUT: Shows CPU%, memory%, disk%, load avg, total processes, top CPU process
################################################################################

echo "=== System Monitoring ==="
echo ""

# CPU usage percentage (how much processing power is being used)
echo "CPU:"
top -bn1 | grep "Cpu(s)" | sed 's/.*, *\([0-9.]*\)%* id.*/Idle: \1%/'  # Shows idle %

# RAM usage (volatile memory used by running processes)
echo ""
echo "Memory:"
free -h | grep Mem | awk '{printf "Used: %s / Total: %s (%.0f%% usage)\\n", $3, $2, ($3/$2)*100}'  # Calculate percentage

# Storage usage on root filesystem (/)
echo ""
echo "Disk:"
df -h / | tail -1 | awk '{printf "Used: %s / Total: %s (%s usage)\\n", $3, $2, $5}'  # Shows percentage used

# System load average (1-min, 5-min, 15-min) - ideal value = number of CPU cores
echo ""
echo "Load Average:"
uptime | grep -o 'load average.*'  # Shows 1, 5, 15 minute averages

# Count all currently running processes
echo ""
echo "Total Processes: $(ps aux | wc -l)"  # Number of running processes

# Find and display the process using most CPU
echo ""
echo "Top CPU Process:"
ps aux --sort=-%cpu | head -2 | tail -1 | awk '{printf "%s - %s%%\\n", $NF, $3}'  # Process name and CPU %
