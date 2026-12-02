#!/usr/bin/env python3
"""
################################################################################
SCRIPT: Process Monitoring
PURPOSE: Find and monitor specific processes to check if running
         and display their CPU/Memory resource usage
USAGE: python3 3_monitor_process.py <process_name>
EXAMPLES:
  python3 3_monitor_process.py nginx      # Check if nginx is running
  python3 3_monitor_process.py mysql      # Check if MySQL is running
  python3 3_monitor_process.py java       # Check if Java is running
OUTPUT: Shows if process is running and its CPU%, Memory% usage
NOTE: Process name is case-sensitive
################################################################################
"""

import sys
import os

print("\n=== Process Monitoring ===")
print("=" * 50)
print()

# Check if user provided process name argument
if len(sys.argv) < 2:
    print("Usage: python3 3_monitor_process.py <process_name>")
    print()
    print("Examples:")
    print("  python3 3_monitor_process.py nginx")
    print("  python3 3_monitor_process.py mysql")
    print("  python3 3_monitor_process.py java")
    print()
    sys.exit(1)

# Get process name from command line argument
process_name = sys.argv[1]

print(f"Searching for process: {process_name}")
print()

# Check if process exists using pgrep (returns 0 if found, non-zero if not)
# -f = search in full command line, > /dev/null = suppress output
result = os.system(f"pgrep -f {process_name} > /dev/null")

if result == 0:
    # Process is running - get its resource usage
    # ps aux = list all processes with details
    # grep {process_name} = filter for our process
    # grep -v grep = remove the grep command itself from results
    # awk '{{print $3, $4}}' = extract CPU% (column 3) and Memory% (column 4)
    output = os.popen(f"ps aux | grep {process_name} | grep -v grep | awk '{{print $3, $4}}'").read().strip()
    
    if output:
        values = output.split()
        cpu_percent = values[0]  # CPU usage percentage
        mem_percent = values[1]  # Memory usage percentage
        
        print(f"✓ Process '{process_name}' is RUNNING")
        print()
        print(f"  Resource Usage:")
        print(f"    CPU: {cpu_percent}%")
        print(f"    Memory: {mem_percent}%")
else:
    # Process is not running
    print(f"✗ Process '{process_name}' is NOT running")
    print()
    print(f"  Check spelling or verify process name")

print()
