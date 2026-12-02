#!/bin/bash
################################################################################
# SCRIPT: Web Server Management (Nginx/Apache)
# PURPOSE: Control web server operations (start, stop, restart, reload config)
#          and check service status
# USAGE: ./5_manage_nginx.sh {start|stop|restart|reload|status}
# EXAMPLES:
#   ./5_manage_nginx.sh start      # Start the web server
#   ./5_manage_nginx.sh stop       # Stop the web server
#   ./5_manage_nginx.sh restart    # Restart (stop + start)
#   ./5_manage_nginx.sh reload     # Reload config without stopping
#   ./5_manage_nginx.sh status     # Check if running
################################################################################

SERVICE="nginx"  # Change to "apache2" or "httpd" if using Apache

# Parse command-line argument (default to 'status' if none provided)
case "${1:-status}" in
    start)  # Start the service
        echo "Starting $SERVICE..."
        sudo systemctl start "$SERVICE"  # Use systemctl to start service
        echo "✓ $SERVICE started"
        ;;
    stop)  # Stop the service
        echo "Stopping $SERVICE..."
        sudo systemctl stop "$SERVICE"  # Graceful shutdown
        echo "✓ $SERVICE stopped"
        ;;
    restart)  # Full restart (stop + start)
        echo "Restarting $SERVICE..."
        sudo systemctl restart "$SERVICE"  # Stops old process, starts new one
        echo "✓ $SERVICE restarted"
        ;;
    reload)  # Reload config without stopping (zero-downtime update)
        echo "Reloading $SERVICE configuration..."
        sudo systemctl reload "$SERVICE"  # Applies config changes without restart
        echo "✓ $SERVICE configuration reloaded"
        ;;
    status)  # Check current service status
        echo "=== $SERVICE Status ==="
        systemctl status "$SERVICE" --no-pager | head -5  # Show first 5 lines of status
        ;;
    *)
        echo "Usage: $0 {start|stop|restart|reload|status}"
        exit 1
        ;;
esac
