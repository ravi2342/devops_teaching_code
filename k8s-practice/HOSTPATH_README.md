# Kubernetes hostPath Volume Demo

## Overview

**hostPath** volumes mount files/directories from the host node's filesystem into a pod.

Perfect for:
- Testing (accessing node's files)
- DaemonSets (accessing node-local config)
- Shared storage across pods on same node
- **WARNING: Security risk** - pod can access entire node filesystem

Key feature: **Data persists on node** even if pod is deleted (if same node reschedules pod)

## Architecture

```
Node Filesystem
├── /tmp/k8s-hostpath
│   └── Mounted into pod
│
Pod Volume
└── /host-data ← Points to host's /tmp/k8s-hostpath
```

## Deploy

```bash
# Create host directory first (optional, DirectoryOrCreate handles it)
mkdir -p /tmp/k8s-hostpath

# Deploy
kubectl apply -f hostpath-demo.yaml

# Verify
kubectl get pods -n k8s-practice | grep hostpath
```

## Test Scenarios

### Test 1: Basic hostPath - Write from pod, verify on host
```bash
# Deploy
kubectl apply -f hostpath-demo.yaml

# Pod writes to hostPath
kubectl logs hostpath-basic -n k8s-practice
# Output: File created in /host-data

# Verify file exists on host node
docker exec kind-control-plane cat /tmp/k8s-hostpath/pod-created.txt
# Output:
# Created by pod: hostpath-basic
# Timestamp: ...

# Data persists on host even after pod deletion
```

### Test 2: Verify file creation on host
```bash
# Check hostPath directory (on Kind, access via docker)
docker exec kind-control-plane ls -la /tmp/k8s-hostpath/
# Shows: pod-created.txt (created by pod)

# Pod can read/write to host filesystem
kubectl exec hostpath-basic -n k8s-practice -- \
  cat /host-data/pod-created.txt
# Output: Confirms pod can access host files
```

### Test 3: Different hostPath types
```bash
# Deploy pod with multiple hostPath types
kubectl apply -f hostpath-demo.yaml

# Check deployment
kubectl get pod hostpath-types -n k8s-practice
# Status: Running

# Logs show different mount types working
kubectl logs hostpath-types -n k8s-practice
# Output:
# - DirectoryOrCreate: Created and mounted
# - FileOrCreate: File created if didn't exist
# - Directory: Must exist (fails if directory doesn't exist)
```

### Test 4: Deployment with hostPath
```bash
# Deploy app with hostPath
kubectl apply -f hostpath-demo.yaml

# Check deployment
kubectl get deployment hostpath-app -n k8s-practice
# Shows: 1 replica

# Pod accesses host /tmp
kubectl logs -n k8s-practice -l app=hostpath-app
# Output: Listing host's /tmp directory

# Verify data on host
docker exec kind-control-plane ls -la /tmp/k8s-app-data/
# Shows: Pod created this directory via DirectoryOrCreate
```

### Test 5: Multiple pods on same node share hostPath
```bash
# Scale deployment to create multiple pods on same node
kubectl scale deployment hostpath-app --replicas=2 -n k8s-practice

# Both pods on control-plane (Kind single node)
kubectl get pods -n k8s-practice -l app=hostpath-app \
  -o wide
# Shows: Both pods on kind-control-plane
# Both can access same /tmp/k8s-app-data directory

# Write from pod 1
kubectl exec -n k8s-practice -l app=hostpath-app \
  --container=app -- \
  echo "From Pod 1" > /app-data/shared.txt

# Pod 2 can read it (same hostPath, same node)
kubectl exec -n k8s-practice -l app=hostpath-app \
  --container=app -i -- \
  cat /app-data/shared.txt
# Output: From Pod 1
```

### Test 6: Read-only hostPath mount
```bash
# Deploy pod with read-only hostPath
kubectl apply -f hostpath-demo.yaml

# Pod tries to write to read-only mount
kubectl logs hostpath-readonly -n k8s-practice
# Output:
# Write failed (expected - read-only) ← Success! Read-only enforced
# Pod cannot modify host files

# Verify: Only reading is allowed
kubectl exec hostpath-readonly -n k8s-practice -- \
  cat /host-config/data.txt
# Succeeds (read allowed)

kubectl exec hostpath-readonly -n k8s-practice -- \
  echo "test" > /host-config/test.txt
# Fails: "Read-only file system"
```

### Test 7: Pod reschedules to same node, data persists
```bash
# Create initial data
kubectl exec hostpath-basic -n k8s-practice -- \
  echo "Important data" > /host-data/important.txt

# Verify on host
docker exec kind-control-plane cat /tmp/k8s-hostpath/important.txt
# Output: Important data

# Delete pod (Kind cluster is single node, pod will reschedule here)
kubectl delete pod hostpath-basic -n k8s-practice

# New pod starts
kubectl get pod hostpath-basic -n k8s-practice
# Status: Running (new pod created)

# Check if data still accessible
kubectl exec hostpath-basic -n k8s-practice -- \
  cat /host-data/important.txt
# Output: Important data ← PERSISTED!

# hostPath data survives pod deletion (unlike emptyDir)
```

### Test 8: Pod on different node cannot access same hostPath
```bash
# In multi-node cluster (not applicable to single-node Kind)
# This demonstrates why hostPath is node-specific:

# Pod 1 on Node A writes to /tmp/k8s-data
# Pod 2 on Node B tries to mount /tmp/k8s-data
# They get DIFFERENT directories (each node's /tmp is separate)

# This is why hostPath requires nodeAffinity/nodeSelector
# to ensure pod lands on correct node with correct data

# See: hostpath-specific-node deployment in YAML
```

## Key Concepts

| Concept | Behavior | Example |
|---------|----------|---------|
| **Scope** | Per-node (node filesystem) | Each node has own /tmp |
| **Persistence** | Survives pod deletion | Data stays on node |
| **Access** | Direct host filesystem | Can access anything on node |
| **Security** | High risk | Pod can read secrets, configs |
| **Type** | Directory/File/etc | DirectoryOrCreate, FileOrCreate |

## hostPath Types

```yaml
# Type 1: Directory (must exist)
hostPath:
  path: /tmp
  type: Directory

# Type 2: DirectoryOrCreate (create if missing)
hostPath:
  path: /tmp/k8s-data
  type: DirectoryOrCreate

# Type 3: File (must exist)
hostPath:
  path: /etc/config.txt
  type: File

# Type 4: FileOrCreate (create if missing)
hostPath:
  path: /tmp/config.txt
  type: FileOrCreate

# Type 5: Socket (Unix socket)
hostPath:
  path: /var/run/docker.sock
  type: Socket

# Type 6: CharDevice (character device)
hostPath:
  path: /dev/random
  type: CharDevice

# Type 7: BlockDevice (block device)
hostPath:
  path: /dev/sda
  type: BlockDevice
```

## Security Concerns ⚠️

hostPath allows pod to:
- ✅ Access node's entire filesystem
- ✅ Read secrets/configs on node
- ✅ Modify node's files
- ✅ Potentially break node

**Use only:**
- Dev/testing environments
- Trusted workloads
- System pods (DaemonSets, kubelet)

**Don't use in:**
- Multi-tenant clusters
- Untrusted pods
- Production (prefer PersistentVolume)

## Real-World Use Cases

### 1. DaemonSet collecting node logs
```yaml
containers:
- name: log-forwarder
  volumeMounts:
  - name: varlog
    mountPath: /var/log/host
    readOnly: true

volumes:
- name: varlog
  hostPath:
    path: /var/log
    type: Directory
```

### 2. Docker socket access (for operators)
```yaml
# Kubernetes Operator managing Docker containers
volumes:
- name: docker
  hostPath:
    path: /var/run/docker.sock
    type: Socket
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Pod pending - "directory doesn't exist" | Use `type: DirectoryOrCreate` or create dir manually |
| Different pods see different data | They're on different nodes - use nodeSelector |
| Data disappeared after pod restart | Recreated on different node; use PVC for cross-node persistence |
| Pod can modify read-only mount | Mount with `readOnly: true` in volumeMount |
| Security audit finding | Audit hostPath usage - consider PersistentVolume instead |

## hostPath vs emptyDir vs PersistentVolume

```
Storage Type    | Lifetime          | Scope        | Security | Use Case
────────────────────────────────────────────────────────────────────────
emptyDir        | Pod lifetime      | Single pod   | Safe     | Temp/cache
hostPath        | Node lifetime     | Single node  | Risky    | DaemonSet/logs
PersistentVol   | Cluster lifetime  | Cluster-wide | Safe     | Databases/data
```

## Cleanup

```bash
kubectl delete pod hostpath-basic -n k8s-practice
kubectl delete pod hostpath-types -n k8s-practice
kubectl delete pod hostpath-readonly -n k8s-practice
kubectl delete deployment hostpath-app -n k8s-practice
kubectl delete deployment hostpath-specific-node -n k8s-practice

# Optional: Clean up host directory
docker exec kind-control-plane rm -rf /tmp/k8s-hostpath
docker exec kind-control-plane rm -rf /tmp/k8s-app-data
docker exec kind-control-plane rm -rf /tmp/k8s-node-logs
```

## Quick Reference

```bash
# Deploy hostPath examples
kubectl apply -f hostpath-demo.yaml

# Check hostPath volumes in pod
kubectl describe pod hostpath-basic -n k8s-practice | grep -A 5 "Volumes:"

# Access host filesystem via Docker (Kind)
docker exec kind-control-plane ls -la /tmp/k8s-hostpath/

# Verify pod can access host directory
kubectl exec hostpath-basic -n k8s-practice -- ls -la /host-data/

# Write to hostPath from pod
kubectl exec hostpath-basic -n k8s-practice -- \
  echo "test" > /host-data/test.txt

# Verify on host
docker exec kind-control-plane cat /tmp/k8s-hostpath/test.txt

# View logs
kubectl logs hostpath-basic -n k8s-practice

# Delete deployment
kubectl delete deployment hostpath-app -n k8s-practice
```

## Files Used

- `hostpath-demo.yaml` - All hostPath examples (5 manifests)
