#!/bin/bash
################################################################################
# SCRIPT: Process Monitoring and Resource Usage
# PURPOSE: Find specific process and show its CPU/memory consumption
# USAGE: ./9_monitor_process.sh <process_name>
# EXAMPLES:
#   ./9_monitor_process.sh nginx
#   ./9_monitor_process.sh mysql
#   ./9_monitor_process.sh java
# OUTPUT: Shows if process is running and its resource usage (%CPU, %MEM)
################################################################################

echo "=== Process Monitoring ==="
echo ""

# Validate that process name was provided
if [ -z "$1" ]; then
    echo "Usage: $0 <process_name>"
    echo ""
    echo "Example: $0 nginx"
    exit 1
fi

PROCESS="$1"  # Process name to search for

echo "Searching for process: $PROCESS"
echo ""

# Check if process exists using pgrep
if pgrep -f "$PROCESS" > /dev/null; then
    echo "✓ Process is running"
    echo ""
    echo "Process Details:"
    ps aux | grep "$PROCESS" | grep -v grep  # Show full process info
    echo ""
    echo "Resource Usage:"
    # Extract and display CPU and Memory usage percentages
    ps aux | grep "$PROCESS" | grep -v grep | awk '{printf "CPU: %s%%, Memory: %s%%\\n", $3, $4}'
else
    echo "✗ Process is NOT running - check spelling or verify process name"
    exit 1  # Return error code
fi
