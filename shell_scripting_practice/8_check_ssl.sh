#!/bin/bash
################################################################################
# SCRIPT: SSL Certificate Expiration Check
# PURPOSE: Monitor SSL/TLS certificates for domains and alert on expiration
# USAGE: ./8_check_ssl.sh <domain_name>
# EXAMPLES:
#   ./8_check_ssl.sh example.com
#   ./8_check_ssl.sh api.mysite.com
# OUTPUT: Certificate details, expiration date, days remaining, warning if expiring
################################################################################

DOMAIN="${1:-example.com}"  # Domain to check SSL certificate

echo "=== SSL Certificate Check for $DOMAIN ==="
echo ""

# Fetch and display certificate details from remote server
echo "Certificate Details:"
echo | openssl s_client -servername "$DOMAIN" -connect "$DOMAIN:443" 2>/dev/null | \
    openssl x509 -noout -dates -subject -issuer  # Shows valid dates, subject (domain), issuer (CA)

echo ""
echo "Expiration Date:"
# Extract the certificate expiration date (notAfter field)
EXPIRY_DATE=$(echo | openssl s_client -servername "$DOMAIN" -connect "$DOMAIN:443" 2>/dev/null | \
    openssl x509 -noout -dates | grep notAfter | cut -d= -f2)  # Parse expiration date
echo "$EXPIRY_DATE"

# Calculate days until expiration
# Convert dates to epoch timestamps and calculate difference
EXPIRY_EPOCH=$(date -d "$EXPIRY_DATE" +%s 2>/dev/null || date -j -f "%b %d %T %Y %Z" "$EXPIRY_DATE" +%s 2>/dev/null)
CURRENT_EPOCH=$(date +%s)  # Current time in seconds since epoch
DAYS_LEFT=$(( (EXPIRY_EPOCH - CURRENT_EPOCH) / 86400 ))  # Convert to days

echo ""
if [ "$DAYS_LEFT" -lt 0 ]; then
    echo "⚠️  Certificate EXPIRED - renew immediately!"  # Critical alert
elif [ "$DAYS_LEFT" -lt 30 ]; then
    echo "⚠️  Certificate expires in $DAYS_LEFT days - plan renewal soon"  # Warning
else
    echo "✓ Certificate valid for $DAYS_LEFT days"  # OK status
fi
