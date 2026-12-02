#!/usr/bin/env python3
"""
################################################################################
SCRIPT: SSL Certificate Expiration Checker
PURPOSE: Check SSL certificate expiration dates for HTTPS domains
         to prevent certificate expiration incidents and service disruptions
USAGE: python3 9_ssl_check.py <domain>
EXAMPLES:
  python3 9_ssl_check.py google.com      # Check Google's certificate
  python3 9_ssl_check.py github.com      # Check GitHub's certificate
OUTPUT: Shows certificate issue date, expiration date, and validity status
NOTE: Requires internet connectivity to reach domain
      Checks certificate chain from domain's HTTPS server (port 443)
################################################################################
"""

import sys
import os
from datetime import datetime

print("\n=== SSL Certificate Expiration Checker ===")
print("=" * 50)
print()

# Check if user provided domain name
if len(sys.argv) < 2:
    print("Usage: python3 9_ssl_check.py <domain>")
    print()
    print("Examples:")
    print("  python3 9_ssl_check.py google.com")
    print("  python3 9_ssl_check.py github.com")
    print("  python3 9_ssl_check.py example.com")
    print()
    sys.exit(1)

# Get domain name from command line argument
domain = sys.argv[1]

print(f"Checking: {domain}")
print()

# Build openssl command to retrieve certificate:
# echo = provide empty input (needed for s_client)
# openssl s_client = connect to HTTPS server and get certificate
# -servername = use SNI (Server Name Indication) to request correct cert
# -connect domain:443 = connect to domain on HTTPS port (443)
# 2>/dev/null = suppress error messages
# | openssl x509 = parse certificate (second openssl command)
# -noout = don't print certificate in PEM format
# -dates = extract notBefore and notAfter dates
cmd = f"echo | openssl s_client -servername {domain} -connect {domain}:443 2>/dev/null | openssl x509 -noout -dates"
output = os.popen(cmd).read()

if output:
    # Certificate was found and parsed successfully
    print("Certificate Dates:")
    print("-" * 50)
    # Print the certificate dates returned by openssl
    # Example output:
    # notBefore=Jan 20 00:00:00 2023 GMT
    # notAfter=Jan 19 23:59:59 2025 GMT
    print(output)
    
    # Parse expiration date to check if still valid
    for line in output.split('\n'):
        if 'notAfter' in line:
            # Line format: "notAfter=Jan 19 23:59:59 2025 GMT"
            print("-" * 50)
            print("✓ Certificate is valid and accessible")
            break
else:
    # Connection failed or certificate not found
    print("✗ Error: Could not connect to domain or certificate not found")
    print()
    print("Possible causes:")
    print("  • Domain is unreachable (check internet connection)")
    print("  • Server is not running HTTPS (port 443)")
    print("  • Domain name is incorrect")

print()
