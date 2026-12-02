# Simple DevOps Shell Scripts

Collection of simple, practical shell scripts for common DevOps tasks.

## Scripts Overview

### 1. **server_health.sh** - Server Health Check
Monitor CPU, memory, disk, and load average.
```bash
./1_server_health.sh
```

### 2. **backup.sh** - Backup Script
Create compressed backups of /etc and /home directories. Keeps only last 5 backups.
```bash
./2_backup.sh
```

### 3. **cleanup_logs.sh** - Log Cleanup
Remove logs older than 30 days and compress recent logs.
```bash
sudo ./3_cleanup_logs.sh
```

### 4. **docker_cleanup.sh** - Docker Cleanup
Remove stopped containers, dangling images, and unused volumes.
```bash
./4_docker_cleanup.sh
```

### 5. **manage_nginx.sh** - Nginx/Apache Management
Manage web server: start, stop, restart, reload, or check status.
```bash
./5_manage_nginx.sh start
./5_manage_nginx.sh stop
./5_manage_nginx.sh restart
./5_manage_nginx.sh reload
./5_manage_nginx.sh status
```

### 6. **monitor_system.sh** - System Monitoring
Display CPU, memory, disk, load, and top process.
```bash
./6_monitor_system.sh
```

### 7. **deploy_app.sh** - Application Deployment
Deploy or update application from git repository.
```bash
./7_deploy_app.sh <repo_url> <branch>
./7_deploy_app.sh https://github.com/user/repo.git main
```

### 8. **check_ssl.sh** - SSL Certificate Check
Check SSL certificate expiration date for a domain.
```bash
./8_check_ssl.sh example.com
```

### 9. **monitor_process.sh** - Process Monitoring
Monitor specific process CPU and memory usage.
```bash
./9_monitor_process.sh nginx
./9_monitor_process.sh mysql
```

## Quick Start

Make all scripts executable:
```bash
chmod +x *.sh
```

Run a script:
```bash
./1_server_health.sh
```

## Requirements

- Bash 4.0+
- Standard Linux/Unix tools (top, free, df, ps, etc.)
- Some scripts require sudo privileges
- Docker, Git, Nginx/Apache depending on the script

## Notes

- Edit `SERVICE`, `REPO_URL`, `DOMAIN` variables as needed
- Run as root/sudo where required (backup, logs, docker)
- These scripts are simple and can be customized for your environment
