# Kubernetes Init Containers Demo

## Overview

**Init Containers** run before the main application container and must complete successfully. Perfect for:
- Downloading configuration files
- Waiting for dependencies (databases, APIs)
- Setup/initialization tasks
- Data preparation
- Secret rotation

Init containers have full access to pod volumes and can modify shared data before app starts.

## Architecture

```
Pod Startup Sequence:
1. Init Container 1: download-content
   ├── Download config
   └── Write to shared volume
   
2. Init Container 2: validate-content
   ├── Check downloaded files
   └── Validate format
   
3. Main Application Container: app
   ├── Uses prepared files from volume
   └── Starts normally
   
If any init container fails → Pod fails (no app container runs)
```

## Deploy

```bash
kubectl apply -f init-containers-basic-demo.yaml
kubectl apply -f init-containers-config-demo.yaml

# Verify
kubectl get pods -n k8s-practice -l app=init-demo
kubectl get pods -n k8s-practice -l app=init-config-demo
```

## Test Scenarios

### Test 1: Deploy Basic Init Container Pod
```bash
kubectl apply -f init-containers-basic-demo.yaml

# Pod will show "Init:0/2" while init containers run
kubectl get pods -n k8s-practice -l app=init-demo
# Output:
# NAME                   READY   STATUS            RESTARTS
# init-containers-demo   0/1     Init:0/2          0

# Wait for init containers to complete
sleep 10
kubectl get pods -n k8s-practice -l app=init-demo
# Output:
# NAME                   READY   STATUS    RESTARTS
# init-containers-demo   1/1     Running   0
```

### Test 2: View Init Container Logs
```bash
# Init container 1 logs
kubectl logs init-containers-demo -n k8s-practice \
  -c download-content
# Output: "Init Step 1: Downloading content..."
# Plus: directory listing of /init-data/
# Plus: file content

# Init container 2 logs
kubectl logs init-containers-demo -n k8s-practice \
  -c validate-content
# Output: "Init Step 2: Validating content..."
# Plus: "✓ Content validation successful"
# Plus: validated file content
```

### Test 3: View Main Container Status
```bash
# Once init containers succeed, main app starts
kubectl get pods -n k8s-practice -l app=init-demo -o wide
# Shows: Running status (main container now active)

# View app container logs
kubectl logs init-containers-demo -n k8s-practice -c app
# (nginx doesn't produce output to logs by default)

# Verify nginx is running
kubectl exec init-containers-demo -n k8s-practice -- nginx -v
# Output: nginx version number
```

### Test 4: Init Container with ConfigMap
```bash
# Deploy pod with init container that processes ConfigMap
kubectl apply -f init-containers-config-demo.yaml

# Watch pod initialization
kubectl get pods -n k8s-practice -l app=init-config-demo -w
# Shows: Init:0/1 → Init:1/1 → Running

# View init container output
kubectl logs init-with-config-demo -n k8s-practice -c setup-config
# Output: Configuration initialization messages
```

### Test 5: Check Pod Events (Init Progress)
```bash
# View pod events showing init progress
kubectl describe pod init-containers-demo -n k8s-practice | grep -A 20 "Events:"
# Output shows:
# - Created
# - Initialized (init containers ran)
# - Started (main container started)

# Each event has timestamp showing sequence
```

### Test 6: Verify Shared Volume Between Init and App
```bash
# Init containers write to volume
# App container reads from same volume

# Check volume content in app container
kubectl exec init-containers-demo -n k8s-practice -- \
  ls -la /usr/share/nginx/html/
# Output: index.html created by init container

# View content
kubectl exec init-containers-demo -n k8s-practice -- \
  cat /usr/share/nginx/html/index.html
# Output: HTML content created by init container
```

### Test 7: Init Container Failure Scenario
```bash
# Modify init-containers-basic-demo.yaml to make validate-content fail
# (simulating validation error)

# If init container fails:
kubectl get pods -n k8s-practice -l app=init-demo
# Output: Init:1/2 (stuck - 1 of 2 completed, 1 failing)

# Pod remains in Init state (never reaches app container)
# App container never starts

# View logs to see error
kubectl logs init-containers-demo -n k8s-practice \
  -c validate-content
# Output: "✗ Content validation failed"
```

### Test 8: Init Container Sequence
```bash
# View order of init container execution
kubectl describe pod init-containers-demo -n k8s-practice

# Init containers run sequentially (one at a time):
# 1. download-content (must complete)
# 2. validate-content (starts only after #1 succeeds)
# 3. Main app container (starts only after all init containers succeed)

# Verify with timestamps
kubectl get pod init-containers-demo -n k8s-practice -o yaml \
  | grep -A 5 "initContainers:"
```

## Key Concepts

| Concept | Purpose | Example |
|---------|---------|---------|
| **initContainers** | Run before main container | download-content, validate |
| **Sequential** | One init at a time | container1 → container2 → app |
| **Failure** | Pod fails if any init fails | Pod stays Init status |
| **sharedVolume** | Data passed to app | emptyDir mounted on both |
| **restartPolicy** | Controls pod restart | Never (typical for init) |

## Init Container Use Cases

### 1. Wait for External Service
```yaml
initContainers:
- name: wait-for-db
  image: busybox
  command: ['sh', '-c', 'until nslookup mysql.default; do sleep 1; done']
```

### 2. Download Configuration
```yaml
initContainers:
- name: download-config
  image: busybox
  command: ['wget', '-O', '/etc/config/app.conf', 'http://config-server/app.conf']
  volumeMounts:
  - name: config
    mountPath: /etc/config
```

### 3. Database Migration
```yaml
initContainers:
- name: db-migrate
  image: postgres
  command: ['sh', '-c', 'psql $DB_URL -f /migrations/init.sql']
  env:
  - name: DB_URL
    valueFrom:
      secretKeyRef:
        name: db-credentials
        key: url
```

### 4. Copy Files from Git
```yaml
initContainers:
- name: clone-repo
  image: alpine/git
  command: ['git', 'clone', 'https://github.com/myorg/config.git', '/app-config']
  volumeMounts:
  - name: app-config
    mountPath: /app-config
```

## Init vs Regular Containers

| Feature | Init Container | Regular Container |
|---------|----------------|------------------|
| **When runs** | Before app | Alongside app |
| **Purpose** | Setup/prep | Main application |
| **Failure** | Pod fails (no app starts) | Pod restarts container only |
| **Count** | 0+ init containers | 1+ required |
| **Typical use** | Configuration, waiting | Web server, API |

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Pod stuck in Init state | Check init container logs for errors |
| Init container never completes | Check: resource limits, network connectivity, timeouts |
| Files not available in app | Verify: volumeMounts match between init and app |
| Init takes too long | Increase initialDelaySeconds or add timeout |

## Pod Initialization States

```
Pending → Init:0/2 → Init:1/2 → Init:2/2 → Running

Init:0/2  = Waiting to start first init container
Init:1/2  = First init done, second running
Init:2/2  = All init containers done, main container starting
Running   = Main app container running
```

## Cleanup

```bash
kubectl delete pod init-containers-demo -n k8s-practice
kubectl delete pod init-with-config-demo -n k8s-practice
```

## Quick Reference

```bash
# View pod with init containers
kubectl get pods -n k8s-practice -l app=init-demo

# Check init container logs
kubectl logs <pod-name> -c <init-container-name> -n k8s-practice

# View all container names
kubectl get pod <pod-name> -n k8s-practice -o jsonpath='{.spec.initContainers[*].name}'

# View pod status and events
kubectl describe pod <pod-name> -n k8s-practice

# Check if pod initialized
kubectl get pod <pod-name> -n k8s-practice -o jsonpath='{.status.initContainerStatuses[*].state}'
```

## Files Used

- `init-containers-basic-demo.yaml` - 2 init containers (download + validate)
- `init-containers-config-demo.yaml` - Init container that processes ConfigMap
