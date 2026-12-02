#!/bin/bash
################################################################################
# SCRIPT: Server Health Check
# PURPOSE: Monitor and display critical server metrics in real-time
# USAGE: ./1_server_health.sh
# OUTPUT: Shows hostname, uptime, CPU usage, memory usage, disk usage, load avg
################################################################################

echo "=== Server Health Check ==="
# Display server basic information
echo "Hostname: $(hostname)"  # Server name/identifier
echo "Uptime: $(uptime | grep -o 'up.*,' | sed 's/,//')"  # How long server has been running
echo ""

# CPU Usage - Shows how much processing power is being used
echo "CPU Usage:"
top -bn1 | grep "Cpu(s)" | awk '{print "  " $2 " " $3 " " $4 " " $5}'  # Extract CPU line from top
echo ""

# Memory Usage - Shows RAM consumption (Used/Total)
echo "Memory Usage:"
free -h | grep Mem | awk '{print "  Used: " $3 " / Total: " $2}'  # Display in human-readable format (GB)
echo ""

# Disk Usage - Shows root filesystem (/) space consumption
echo "Disk Usage:"
df -h / | tail -1 | awk '{print "  " $5 " used of " $2}'  # Percentage used and total size
echo ""

# Load Average - Shows system workload (1min, 5min, 15min averages)
echo "Load Average: $(uptime | grep -o 'load average.*')"  # Lower numbers = less load
