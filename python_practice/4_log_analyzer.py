#!/usr/bin/env python3
"""
################################################################################
SCRIPT: Log File Analyzer
PURPOSE: Analyze log files to count and categorize log entries
         (errors, warnings, info) and identify issues
USAGE: python3 4_log_analyzer.py <log_file>
EXAMPLES:
  python3 4_log_analyzer.py /var/log/syslog      # System log
  python3 4_log_analyzer.py /var/log/nginx/access.log  # Nginx log
OUTPUT: Shows count of ERROR, WARNING, and INFO entries with statistics
NOTE: Searches for keywords (ERROR, WARNING, INFO) in log lines
################################################################################
"""

import sys
from collections import defaultdict  # For counting different log types

print("\n=== Log File Analyzer ===")
print("=" * 50)
print()

# Check if user provided log file path
if len(sys.argv) < 2:
    print("Usage: python3 4_log_analyzer.py <log_file>")
    print()
    print("Examples:")
    print("  python3 4_log_analyzer.py /var/log/syslog")
    print("  python3 4_log_analyzer.py /var/log/nginx/access.log")
    print()
    sys.exit(1)

# Get log file path from command line argument
log_file = sys.argv[1]

print(f"Analyzing: {log_file}")
print()

# Try to open and read log file
try:
    with open(log_file, 'r') as f:
        lines = f.readlines()  # Read all lines into a list
except FileNotFoundError:
    print(f"Error: File '{log_file}' not found")
    print()
    sys.exit(1)
except Exception as e:
    print(f"Error reading file: {e}")
    print()
    sys.exit(1)

print(f"Total lines: {len(lines)}")
print()

# Count different types of log entries
# defaultdict(int) = dictionary that returns 0 for missing keys
counts = defaultdict(int)

# Process each line in log file
for line in lines:
    # Convert line to lowercase for case-insensitive search
    if 'ERROR' in line or 'error' in line:
        counts['ERROR'] += 1  # Increment error count
    elif 'WARNING' in line or 'warning' in line:
        counts['WARNING'] += 1  # Increment warning count
    elif 'INFO' in line or 'info' in line:
        counts['INFO'] += 1  # Increment info count
    else:
        counts['OTHER'] += 1  # Count lines that don't match any type

# Display analysis results
print("Log Summary:")
print("-" * 50)

# Sort by count (highest first)
for log_type, count in sorted(counts.items(), key=lambda x: x[1], reverse=True):
    if count > 0:  # Only show types that have entries
        percentage = (count / len(lines)) * 100
        print(f"  {log_type:<12}: {count:>6} ({percentage:>5.1f}%)")

print()
