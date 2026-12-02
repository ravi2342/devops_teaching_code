# Simple DevOps Python Scripts

Collection of simple, easy-to-understand Python scripts for DevOps tasks.

## Scripts Overview

### 1. **server_health.py** - Server Health Check
Monitor CPU, memory, disk, and uptime.
```bash
python3 1_server_health.py
```

### 2. **backup.py** - Backup Creation
Create compressed backups of /etc and /home.
```bash
python3 2_backup.py
```

### 3. **monitor_process.py** - Process Monitoring
Check if process is running and show resource usage.
```bash
python3 3_monitor_process.py nginx
python3 3_monitor_process.py mysql
```

### 4. **log_analyzer.py** - Log File Analysis
Analyze log files for errors and warnings.
```bash
python3 4_log_analyzer.py /var/log/syslog
```

### 5. **docker_cleanup.py** - Docker Cleanup
Remove unused Docker containers, images, and volumes.
```bash
python3 5_docker_cleanup.py
```

### 6. **cleanup_logs.py** - Log Cleanup
Delete old logs and compress recent ones.
```bash
sudo python3 6_cleanup_logs.py
```

### 7. **git_deployment.py** - Git Deployment
Clone or update application from git repository.
```bash
python3 7_git_deployment.py https://github.com/user/app.git main
```

### 8. **service_management.py** - Service Management
Control services (start, stop, restart, status).
```bash
python3 8_service_management.py nginx status
python3 8_service_management.py nginx restart
```

### 9. **ssl_check.py** - SSL Certificate Check
Check SSL certificate expiration date.
```bash
python3 9_ssl_check.py example.com
```

## Quick Start

Run a script:
```bash
python3 1_server_health.py
```

Make scripts executable:
```bash
chmod +x *.py
./1_server_health.py
```

## Requirements

- Python 3.6+
- Standard library only (no external packages needed)
- Some scripts require sudo privileges
- Linux/Unix environment

## Notes

- All scripts are simple and under 20 lines
- Easy to understand and modify
- Perfect for learning and interviews
- No complex dependencies
