# Kubernetes Job Demo

## Overview

**Jobs** run a container to completion, then stop. Unlike Deployments (which run continuously), Jobs are designed for batch processing, one-time tasks, or periodic work.

Key features:
- Run task to completion
- Automatic retry on failure
- Parallel execution support
- Clean up after TTL (time-to-live)

## Architecture

```
Job (Batch Processing)
├── Completions: 3 (run 3 times successfully)
├── Parallelism: 2 (run 2 pods simultaneously)
├── Backoff Limit: 3 (retry up to 3 times)
└── TTL: 86400 (cleanup after 24 hours)

Pod Lifecycle:
Success → Job Completes
Failure → Automatic Retry → (up to backoffLimit)
Timeout → Pod terminates
```

## Deploy

```bash
kubectl apply -f job-demo.yaml
kubectl apply -f job-backoff-demo.yaml

# Verify
kubectl get jobs -n k8s-practice
kubectl get pods -n k8s-practice | grep job
```

## Test Scenarios

### Test 1: Deploy Basic Job
```bash
kubectl apply -f job-demo.yaml

# Watch job progress
kubectl get job hello-job -n k8s-practice -w
# Output: Completions increase as pods finish (0/3 → 1/3 → 2/3 → 3/3)

# Wait for completion
sleep 30
kubectl get job hello-job -n k8s-practice
```

### Test 2: View Job Pods
```bash
# Get all pods for the job
kubectl get pods -n k8s-practice | grep hello-job
# Output: 3 pods (hello-job-xyz) with status Completed

# View pod logs
kubectl logs hello-job-[tab] -n k8s-practice
# Output: "Job running at [date]" → "Job completed"
```

### Test 3: Verify Parallelism
```bash
# Apply job again with parallelism=2
kubectl delete job hello-job -n k8s-practice

# Reapply and check pod creation
kubectl apply -f job-demo.yaml

# Immediately check pods (within first few seconds)
kubectl get pods -n k8s-practice | grep hello-job
# Should see 2 pods running simultaneously initially
# Then as they complete, new pods created to reach completions=3
```

### Test 4: View Job Details
```bash
kubectl describe job hello-job -n k8s-practice
# Output shows:
# - Completions: 3
# - Parallelism: 2
# - Pod Template: specs of pods created
# - Events: job progression
```

### Test 5: Job with Backoff (Retry Behavior)
```bash
# Deploy retry job
kubectl apply -f job-backoff-demo.yaml

# Watch job attempt retries
kubectl get job retry-job -n k8s-practice -w
# Output: Pods fail, job retries (shows failures increasing)

# Check events to see backoff strategy
kubectl describe job retry-job -n k8s-practice
# Shows: "Backoff 10s", "Backoff 20s", "Backoff 40s"
# Exponential backoff: 10s → 20s → 40s → (up to 5 min)

# View pod status
kubectl get pods -n k8s-practice | grep retry-job
# Some pods show: Failed, CrashLoopBackOff
```

### Test 6: Job Status and Completion
```bash
# Check job completion
kubectl get job -n k8s-practice -o wide
# Columns: COMPLETIONS (shows 3/3 when done), DURATION

# More detailed status
kubectl get job hello-job -n k8s-practice -o yaml | grep -A 5 "status:"
# Shows: succeeded: 3, active: 0, failed: 0
```

### Test 7: TTL (Cleanup) Verification
```bash
# TTL set to 86400 seconds (24 hours)
# Check job age
kubectl get job hello-job -n k8s-practice -o custom-columns=AGE:.metadata.managedFields[0].time

# Job will be automatically deleted after TTL expires
# (In production, saves cleanup effort)

# Manual cleanup (don't wait 24 hours)
kubectl delete job hello-job -n k8s-practice
```

### Test 8: Job Failure Scenario
```bash
# Check failed job
kubectl describe job retry-job -n k8s-practice

# View failure details
kubectl get pods -n k8s-practice | grep retry-job

# Check pod logs for error
kubectl logs retry-job-xyz -n k8s-practice
# Shows: "exit 1" or error message

# Verify job doesn't exceed backoffLimit
kubectl get job retry-job -n k8s-practice -o yaml | grep backoffLimit
# Output: backoffLimit: 3 (stops retrying after 3 attempts)
```

## Key Concepts

| Concept | Purpose | Example |
|---------|---------|---------|
| **completions** | Number of successful pods needed | completions: 3 (need 3 success) |
| **parallelism** | Max pods running simultaneously | parallelism: 2 (2 at a time) |
| **backoffLimit** | Max retry attempts before failure | backoffLimit: 3 (retry 3 times) |
| **activeDeadlineSeconds** | Max job runtime in seconds | activeDeadlineSeconds: 300 (5 min) |
| **ttlSecondsAfterFinished** | Auto-delete after completion | ttlSecondsAfterFinished: 86400 |

## Job Patterns

### Pattern 1: Run Once (Batch Process)
```yaml
completions: 1
parallelism: 1
backoffLimit: 3
```
Use for: One-time data migration, config generation

### Pattern 2: Parallel Processing
```yaml
completions: 10
parallelism: 5
backoffLimit: 3
```
Use for: Process 10 items with 5 workers

### Pattern 3: Work Queue
```yaml
completions: 1
parallelism: 5
backoffLimit: 3
```
Use for: Multiple pods consuming from queue until queue empty

## Real-World Use Cases

### 1. Database Migration
```yaml
Job: migrate-db-20241030
- completions: 1
- backoffLimit: 3
- activeDeadlineSeconds: 1800 (30 min timeout)
```

### 2. Batch Report Generation
```yaml
Job: generate-monthly-reports
- completions: 12 (one per month/region)
- parallelism: 4 (4 reports in parallel)
- ttlSecondsAfterFinished: 86400 (delete after 1 day)
```

### 3: Distributed Data Processing
```yaml
Job: process-log-files
- completions: 100 (100 log files)
- parallelism: 10 (process 10 files concurrently)
- backoffLimit: 5
```

## Job vs Deployment

| Feature | Job | Deployment |
|---------|-----|-----------|
| **Purpose** | Run to completion | Run continuously |
| **Restart** | On failure (if backoffLimit not exceeded) | Always running |
| **Typical Use** | Batch processing | Web services |
| **Success Criteria** | Task completion | Pod readiness |
| **Cleanup** | Auto via TTL | Manual or never |

## Cleanup

```bash
# Delete specific job
kubectl delete job hello-job -n k8s-practice

# Delete all jobs in namespace
kubectl delete jobs --all -n k8s-practice

# View deleted jobs
kubectl get jobs -n k8s-practice
```

## Quick Reference

```bash
# Create Job
kubectl create job my-job --image=nginx -- sleep 30

# Create CronJob (scheduled)
kubectl create cronjob my-cron --schedule="*/5 * * * *" --image=nginx -- sleep 30

# Watch job progress
kubectl get job -w -n k8s-practice

# View job logs (all pods)
kubectl logs -l job-name=hello-job -n k8s-practice

# Delete job and pods
kubectl delete job hello-job --cascade=foreground -n k8s-practice
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Job stuck at 0 completions | Check: Pod logs, resource limits, image availability |
| Job exceeds backoffLimit | Increase backoffLimit or check pod logs for root cause |
| Pod CrashLoopBackOff | Inspect pod logs: `kubectl logs <pod-name>` |
| Job never completes | Check activeDeadlineSeconds and job logs |
| Pods not running in parallel | Verify parallelism setting is > 1 |

## Files Used

- `job-demo.yaml` - Basic job with completions=3, parallelism=2
- `job-backoff-demo.yaml` - Job with retry and backoff behavior
