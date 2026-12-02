# Kubernetes emptyDir Volume Demo

## Overview

**emptyDir** volumes are ephemeral storage created when a pod starts and deleted when the pod stops.

Perfect for:
- Sharing data between containers in same pod
- Temporary cache/scratch space
- Log aggregation between containers
- Sidecar patterns (main app + helper container)

Key feature: **Data is lost when pod is deleted** (not persistent)

## Architecture

```
Pod
├── Container 1: Writer
│   └── Write to /shared
├── Container 2: Reader
│   └── Read from /shared
└── Volume: emptyDir (/shared)
    └── Exists only while pod is running
```

## Deploy

```bash
kubectl apply -f emptydir-demo.yaml

# Verify
kubectl get pods -n k8s-practice | grep emptydir
kubectl get pods -n k8s-practice -l app=emptydir-demo
```

## Test Scenarios

### Test 1: Basic emptyDir - Two containers sharing data
```bash
# Deploy
kubectl apply -f emptydir-demo.yaml

# Watch writer and reader containers
kubectl logs emptydir-basic -n k8s-practice -c writer
# Output: "Writing data to shared volume..."

kubectl logs emptydir-basic -n k8s-practice -c reader
# Output:
# Reading from shared volume
# Hello from Writer Container
# Timestamp: ...
# Pod Name: emptydir-basic
```

### Test 2: Verify pod shares same volume
```bash
# Check pod has 2 containers
kubectl describe pod emptydir-basic -n k8s-practice | grep -A 5 "Containers:"
# Shows: writer, reader (both mounted to /shared-data)

# Both containers see same data
kubectl exec emptydir-basic -n k8s-practice -c reader -- cat /shared-data/message.txt
# Shows: Message written by writer container
```

### Test 3: emptyDir with size limit
```bash
# Deploy pod with limited emptyDir
kubectl apply -f emptydir-demo.yaml

# Check size limit
kubectl get pod emptydir-limited -n k8s-practice -o yaml | grep -A 2 "emptyDir:"
# Shows: sizeLimit: 100Mi

# Pod running
kubectl get pod emptydir-limited -n k8s-practice
# Status: Running
```

### Test 4: Init container writes, main container reads
```bash
# Deploy init + main container
kubectl apply -f emptydir-demo.yaml

# Check logs
kubectl logs emptydir-init-main -n k8s-practice -c main-app
# Output:
# Main: Reading prepared config...
# server_name=production
# debug=false
# Main: Config loaded successfully

# Init container prepared files in emptyDir
# Main container received them immediately
```

### Test 5: Deployment with log sidecar
```bash
# Deploy app with log collector sidecar
kubectl apply -f emptydir-demo.yaml

# Check deployment
kubectl get deployment emptydir-app -n k8s-practice
# Shows: 2 replicas

# Check pods
kubectl get pods -n k8s-practice -l app=emptydir-app
# Shows: 2 pods (each with 2 containers: app + log-collector)

# Watch logs from log-collector sidecar
kubectl logs -n k8s-practice -l app=emptydir-app -c log-collector -f
# Shows: Recent logs from nginx (via shared emptyDir volume)
```

### Test 6: Data persists across container restarts (not pod restart)
```bash
# Write data from container 1
kubectl exec emptydir-basic -n k8s-practice -c writer -- \
  echo "New data" > /shared-data/new.txt

# Container 2 can immediately read it
kubectl exec emptydir-basic -n k8s-practice -c reader -- \
  cat /shared-data/new.txt
# Output: New data

# Container can crash/restart, data still there
kubectl exec emptydir-basic -n k8s-practice -c writer -- \
  ls -la /shared-data/
# Shows: original data still exists
```

### Test 7: Data LOST when pod is deleted
```bash
# Get current data
kubectl exec emptydir-basic -n k8s-practice -c reader -- \
  cat /shared-data/message.txt
# Output: Message content

# Delete pod
kubectl delete pod emptydir-basic -n k8s-practice

# Pod deleted, emptyDir volume is destroyed
# If deployment replaces it, new pod has empty emptyDir
# Old data is completely gone

# Verify with new pod
kubectl get pods -n k8s-practice -l app=emptydir-app
# Shows: New pods created (data gone)
```

### Test 8: Multiple containers concurrent access
```bash
# Deploy with multiple containers writing simultaneously
kubectl apply -f emptydir-demo.yaml

# Scale up deployment
kubectl scale deployment emptydir-app --replicas=3 -n k8s-practice

# Each pod has its own emptyDir (NOT shared between pods)
# But within pod: app + log-collector both see same emptyDir

kubectl get pods -n k8s-practice -l app=emptydir-app
# Shows: 3 pods

# Each pod has independent emptyDir
# Pod 1 emptyDir ≠ Pod 2 emptyDir ≠ Pod 3 emptyDir
```

## Key Concepts

| Concept | Behavior | Example |
|---------|----------|---------|
| **Lifetime** | Pod startup → pod deletion | Data lost when pod stops |
| **Scope** | Per-pod (not shared between pods) | Each pod has own emptyDir |
| **Use case** | Temp storage, sidecar sharing | Logs, cache, scratch |
| **Storage location** | Node's disk | /var/lib/kubelet/pods/... |
| **sizeLimit** | Max capacity (optional) | 100Mi limit enforced |

## emptyDir Types

```yaml
# Type 1: Simple emptyDir
volumes:
- name: cache
  emptyDir: {}

# Type 2: With size limit
volumes:
- name: cache
  emptyDir:
    sizeLimit: 100Mi

# Type 3: Medium RAM (tmpfs - faster but uses node memory)
volumes:
- name: cache
  emptyDir:
    medium: Memory    # Stored in RAM, not disk
    sizeLimit: 100Mi
```

## Real-World Sidecar Pattern

```yaml
# Main app + log forwarder
containers:
- name: app
  image: myapp:latest
  volumeMounts:
  - name: logs
    mountPath: /var/log/app

- name: log-forwarder
  image: filebeat:latest
  volumeMounts:
  - name: logs
    mountPath: /var/log/app  # Same volume!
  # Reads logs from /var/log/app and ships to ELK/Splunk

volumes:
- name: logs
  emptyDir: {}
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Container A can't see files from Container B | Verify both containers mount same volume name |
| Data disappeared after pod restart | emptyDir is ephemeral - use PVC for persistence |
| Pod evicted due to disk pressure | Reduce sizeLimit or switch to PersistentVolume |

## Cleanup

```bash
kubectl delete pod emptydir-basic -n k8s-practice
kubectl delete pod emptydir-limited -n k8s-practice
kubectl delete pod emptydir-init-main -n k8s-practice
kubectl delete deployment emptydir-app -n k8s-practice
```

## Quick Reference

```bash
# Deploy emptyDir examples
kubectl apply -f emptydir-demo.yaml

# Check pod volumes
kubectl describe pod emptydir-basic -n k8s-practice | grep -A 5 "Volumes:"

# Check container mounts
kubectl describe pod emptydir-basic -n k8s-practice | grep -A 5 "Mounts:"

# Exec into container to access emptyDir
kubectl exec emptydir-basic -n k8s-practice -c writer -- ls -la /shared-data/

# View logs from specific container
kubectl logs emptydir-basic -n k8s-practice -c reader

# Follow logs
kubectl logs emptydir-basic -n k8s-practice -c reader -f

# Delete deployment (removes all pods + emptyDir volumes)
kubectl delete deployment emptydir-app -n k8s-practice
```

## Files Used

- `emptydir-demo.yaml` - All emptyDir examples (4 manifests)
