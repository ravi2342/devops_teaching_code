# Kubernetes CronJob Demo

## Overview

**CronJobs** run Jobs on a schedule, like Linux cron. Perfect for recurring tasks:
- Backups
- Reports
- Cleanup jobs
- Health checks

Uses standard cron syntax: `minute hour day month weekday`

## Architecture

```
CronJob (Scheduler)
│
├── Schedule: "*/1 * * * *" (every minute)
├── successfulJobsHistoryLimit: 1 (keep last successful)
├── failedJobsHistoryLimit: 1 (keep last failed)
│
└── Creates Job at scheduled time
    └── Creates Pod
        └── Runs container to completion
            └── Job ends (succeeds or fails)
```

## Deploy

```bash
kubectl apply -f cronjob-demo.yaml

# Verify
kubectl get cronjob -n k8s-practice
kubectl get jobs -n k8s-practice | grep hello-cronjob
```

## Test Scenarios

### Test 1: Deploy CronJob
```bash
kubectl apply -f cronjob-demo.yaml

# Verify CronJob created
kubectl get cronjob hello-cronjob -n k8s-practice
# Output: 
# NAME             SCHEDULE      SUSPEND   ACTIVE   LAST SCHEDULE
# hello-cronjob    */1 * * * *   False     0        <none>

# Note: LAST SCHEDULE will be empty until first execution
```

### Test 2: Watch CronJob Execution
```bash
# Watch for job creation (runs every 1 minute)
kubectl get jobs -n k8s-practice -w
# Wait ~60 seconds for first job creation

# After 1-2 minutes, you should see:
# NAME                       COMPLETIONS   DURATION
# hello-cronjob-28128        1/1           3s
# hello-cronjob-28129        1/1           3s
# (new job every minute)
```

### Test 3: CronJob Details
```bash
# View CronJob spec
kubectl describe cronjob hello-cronjob -n k8s-practice
# Output shows:
# - Schedule: */1 * * * *
# - Timezone: (default: system timezone)
# - Suspend: false
# - successfulJobsHistoryLimit: 1
# - failedJobsHistoryLimit: 1
# - Job Template: Pod spec that runs
```

### Test 4: View Generated Jobs
```bash
# List jobs created by CronJob
kubectl get jobs -n k8s-practice -l cronjob-name=hello-cronjob
# Shows: Multiple jobs (hello-cronjob-TIMESTAMP)

# Each job is independently managed
# Delete one job: CronJob creates another at next schedule time
kubectl delete job hello-cronjob-xyz -n k8s-practice

# New job will be created at next scheduled time
```

### Test 5: View Job Pod Logs
```bash
# Find a completed job
kubectl get jobs -n k8s-practice | grep hello-cronjob

# Get pod from that job
kubectl get pods -n k8s-practice | grep hello-cronjob-xyz

# View logs
kubectl logs hello-cronjob-xyz-abc -n k8s-practice
# Output: "CronJob running at [date]"

# View logs from last few jobs
kubectl logs -l cronjob-name=hello-cronjob -n k8s-practice --tail=10
```

### Test 6: CronJob History Management
```bash
# Wait 5+ minutes (5 jobs should be created)
sleep 300
kubectl get jobs -n k8s-practice | grep hello-cronjob

# Due to successfulJobsHistoryLimit: 1
# Only 1 successful job is kept
# Older jobs are deleted automatically

# Verify history limits
kubectl describe cronjob hello-cronjob -n k8s-practice | grep -A 2 "History Limits:"
```

### Test 7: Suspend CronJob (Pause Execution)
```bash
# Suspend CronJob (stop scheduling new jobs)
kubectl patch cronjob hello-cronjob -n k8s-practice \
  -p '{"spec":{"suspend":true}}'

# Verify suspended
kubectl get cronjob hello-cronjob -n k8s-practice
# Output: SUSPEND column shows True

# No new jobs will be created
sleep 120
kubectl get jobs -n k8s-practice | grep hello-cronjob
# Job count stays same (no new jobs)

# Resume execution
kubectl patch cronjob hello-cronjob -n k8s-practice \
  -p '{"spec":{"suspend":false}}'

# CronJob resumes scheduling
```

### Test 8: Check CronJob Status
```bash
# Get CronJob YAML to see status
kubectl get cronjob hello-cronjob -n k8s-practice -o yaml | grep -A 5 "status:"
# Shows:
# - active: 0 (no jobs currently running)
# - lastScheduleTime: (when last job was created)
# - lastSuccessfulTime: (when last job succeeded)

# Or use describe (more readable)
kubectl describe cronjob hello-cronjob -n k8s-practice | tail -20
```

## Cron Schedule Syntax

```
┌─────────────────── minute (0-59)
│ ┌───────────────── hour (0-23)
│ │ ┌─────────────── day of month (1-31)
│ │ │ ┌───────────── month (1-12)
│ │ │ │ ┌─────────── day of week (0-6, 0=Sunday)
│ │ │ │ │
* * * * *

Examples:
"0 0 * * *"     → Every day at midnight
"0 2 * * *"     → Every day at 2:00 AM
"0 */6 * * *"   → Every 6 hours
"*/5 * * * *"   → Every 5 minutes
"0 0 1 * *"     → First day of month at midnight
"0 0 * * 1"     → Every Monday at midnight
"30 2 15 * *"   → 2:30 AM on 15th of month
```

## Key Concepts

| Concept | Purpose | Example |
|---------|---------|---------|
| **schedule** | Cron expression | "0 0 * * *" (daily) |
| **timezone** | Schedule timezone | "America/New_York" |
| **suspend** | Pause/resume scheduling | true = paused |
| **successfulJobsHistoryLimit** | Keep N successful jobs | 1 (keep latest) |
| **failedJobsHistoryLimit** | Keep N failed jobs | 1 (keep latest) |
| **concurrencyPolicy** | How to handle concurrent jobs | Allow, Forbid, Replace |

## Concurrency Policies

```yaml
concurrencyPolicy: Allow      # Multiple jobs can run simultaneously (default)
concurrencyPolicy: Forbid     # Skip job if previous still running
concurrencyPolicy: Replace    # Kill previous job, start new one
```

## Real-World Use Cases

### 1. Daily Backup
```yaml
schedule: "0 2 * * *"  # 2:00 AM daily
successfulJobsHistoryLimit: 7  # Keep 7 days
command: backup-database
```

### 2. Hourly Health Check
```yaml
schedule: "0 * * * *"  # Every hour
timeout: 5m
command: check-service-health
```

### 3. Monthly Report
```yaml
schedule: "0 6 1 * *"  # 6:00 AM on 1st of month
command: generate-monthly-report
concurrencyPolicy: Forbid  # Don't run if previous still processing
```

### 4. Cleanup Old Logs (Every Sunday)
```yaml
schedule: "0 0 * * 0"  # Sunday midnight
command: cleanup-logs
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| CronJob not executing | Check: Schedule syntax, timezone, suspend status |
| Job runs too long | Set activeDeadlineSeconds in job template |
| Too many jobs keeping | Reduce successfulJobsHistoryLimit |
| Jobs overlapping | Change concurrencyPolicy to Forbid or Replace |
| Wrong timezone | Specify timezone field in CronJob spec |

## Job vs CronJob

| Feature | Job | CronJob |
|---------|-----|---------|
| **When to use** | One-time tasks | Recurring scheduled tasks |
| **Frequency** | Manual trigger | Automatic per schedule |
| **History** | Manual cleanup | Auto-managed via limits |
| **Example** | Data migration | Daily backup |

## Cleanup

```bash
# Delete CronJob (also deletes associated jobs)
kubectl delete cronjob hello-cronjob -n k8s-practice

# View deleted
kubectl get cronjob -n k8s-practice
```

## Quick Reference

```bash
# Create CronJob from command
kubectl create cronjob backup \
  --image=postgres \
  --schedule="0 2 * * *" \
  -- pg_dump mydb > backup.sql

# Edit CronJob schedule
kubectl edit cronjob hello-cronjob -n k8s-practice

# Suspend CronJob
kubectl patch cronjob hello-cronjob -n k8s-practice \
  -p '{"spec":{"suspend":true}}'

# Check next scheduled execution time
kubectl get cronjob hello-cronjob -n k8s-practice -o jsonpath='{.status.lastScheduleTime}'

# View last job created
kubectl get jobs -n k8s-practice | sort -k6 -r | head -1
```

## Files Used

- `cronjob-demo.yaml` - Basic CronJob running every minute
