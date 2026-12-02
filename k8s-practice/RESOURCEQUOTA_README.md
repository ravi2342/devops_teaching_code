# Kubernetes Resource Quota and LimitRange Demo

## Overview

**Resource Quotas** limit total resource usage in a namespace.
**LimitRanges** set default/min/max per pod or container.

Together they:
- Prevent resource hogging
- Enforce fair sharing
- Cost control
- Prevent cluster exhaustion

Perfect for: Multi-tenant clusters, cost management, SLAs.

## Architecture

```
Namespace Resource Limits:
│
├── LimitRange (per pod/container defaults)
│   ├── Default requests if not specified
│   ├── Min/max allowed per pod
│   └── Enforced per pod
│
└── ResourceQuota (total namespace limit)
    ├── Total CPU available
    ├── Total memory available
    └── Object count limits
```

## Deploy

```bash
kubectl apply -f resourcequota-compute-demo.yaml
kubectl apply -f resourcequota-storage-demo.yaml
kubectl apply -f resourcequota-object-demo.yaml
kubectl apply -f limitrange-demo.yaml

# Verify
kubectl get resourcequota -n k8s-practice
kubectl get limitrange -n k8s-practice
```

## Test Scenarios

### Test 1: View ResourceQuotas
```bash
kubectl apply -f resourcequota-compute-demo.yaml

# Check quota applied
kubectl get resourcequota -n k8s-practice
# Output:
# NAME          AGE
# compute-quota 10s

# Detailed quota info
kubectl describe resourcequota compute-quota -n k8s-practice
# Output shows:
# - Hard limits (configured)
# - Used (current consumption)
# - Requests CPU: 0/2 (using 0 of 2)
# - Limits CPU: 0/4 (using 0 of 4)
# - Pods: 0/10
```

### Test 2: Deploy Pod Within Quota
```bash
# Deploy app that respects quota
kubectl apply -f limitrange-demo.yaml

# Check quota consumption
kubectl describe resourcequota compute-quota -n k8s-practice | grep -A 15 "Resource"
# Output shows increased usage:
# - Requests CPU: 256m/2 (256 millicore from 2000m available)
# - Requests memory: 128Mi/1Gi

# Pod is created successfully (within limits)
kubectl get pod quota-compliant-app-xyz -n k8s-practice
```

### Test 3: Exceed Quota (Should Fail)
```bash
# Try to deploy many pods exceeding quota
cat << 'EOF' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: over-quota
  namespace: k8s-practice
spec:
  replicas: 5  # 5 × 256m = 1280m (still fits in 2000m)
  selector:
    matchLabels:
      app: over-quota
  template:
    metadata:
      labels:
        app: over-quota
    spec:
      containers:
      - name: app
        image: nginx:alpine
        resources:
          requests:
            cpu: 500m       # 5 × 500m = 2500m (EXCEEDS 2000m quota!)
            memory: 256Mi
          limits:
            cpu: 1000m
            memory: 512Mi
EOF

# Pod creation should fail
kubectl get deployment over-quota -n k8s-practice
# Output: Pods fail to schedule (quota exceeded)

# Check events
kubectl describe deployment over-quota -n k8s-practice | tail -10
# Shows: "exceeded quota on requests.cpu"
```

### Test 4: View LimitRange
```bash
kubectl apply -f limitrange-demo.yaml

# Check limits
kubectl get limitrange -n k8s-practice
# Output: pod-limits

# Detailed LimitRange
kubectl describe limitrange pod-limits -n k8s-practice
# Output shows:
# - Container limits:
#   - max CPU: 500m
#   - min CPU: 50m
#   - default: 200m
#   - defaultRequest: 100m
# - Pod limits:
#   - max: 1Gi memory, 1000m CPU
#   - min: 64Mi memory, 100m CPU
```

### Test 5: Container Without Requests (LimitRange Applies)
```bash
# Create pod without specifying requests
cat << 'EOF' | kubectl apply -f -
apiVersion: v1
kind: Pod
metadata:
  name: no-requests
  namespace: k8s-practice
spec:
  containers:
  - name: app
    image: nginx:alpine
    # NO resources section
EOF

# LimitRange applies defaults
kubectl get pod no-requests -n k8s-practice -o yaml | grep -A 5 "resources:"
# Output shows defaults applied:
# - requests:
#     cpu: 100m
#     memory: 64Mi
#   limits:
#     cpu: 200m
#     memory: 128Mi
```

### Test 6: Quota Usage Tracking
```bash
# Check current quota consumption
kubectl get resourcequota compute-quota -n k8s-practice \
  -o custom-columns=NAME:.metadata.name,\
CPU-USED:.status.used.requests\.cpu,\
CPU-HARD:.status.hard.requests\.cpu,\
MEM-USED:.status.used.requests\.memory,\
MEM-HARD:.status.hard.requests\.memory

# Output shows:
# NAME            CPU-USED  CPU-HARD  MEM-USED  MEM-HARD
# compute-quota   256m      2         128Mi     1Gi

# Math: 256m out of 2000m CPU used, 128Mi out of 1024Mi memory
```

### Test 7: Storage Quota
```bash
# Deploy storage quota
kubectl apply -f resourcequota-storage-demo.yaml

# Check storage limits
kubectl describe resourcequota storage-quota -n k8s-practice
# Output shows:
# - persistentvolumeclaims: 0/5 (0 PVCs of 5 allowed)
# - requests.storage: 0/10Gi (0 of 10Gi storage available)

# Try to create PVC exceeding limit
kubectl apply -f pv-pvc-demo.yaml

# Check PVC counts
kubectl get pvc -n k8s-practice
# Shows: PVC created (within storage quota)

# Describe quota again
kubectl describe resourcequota storage-quota -n k8s-practice
# Shows updated consumption
```

### Test 8: Object Count Quota
```bash
# Deploy object count quota
kubectl apply -f resourcequota-object-demo.yaml

# Check object limits
kubectl describe resourcequota object-quota -n k8s-practice
# Output shows:
# - pods: 0/20
# - deployments.apps: 0/10
# - services: 0/10
# - configmaps: 0/20
# - secrets: 0/20

# Create resources and watch count increase
kubectl create configmap my-config -n k8s-practice
kubectl create secret generic my-secret -n k8s-practice

# Check updated quota
kubectl describe resourcequota object-quota -n k8s-practice
# Shows: configmaps increased, secrets increased
```

## Key Concepts

| Concept | Scope | Purpose | Example |
|---------|-------|---------|---------|
| **ResourceQuota** | Namespace | Total resource limit | requests.cpu: 2, requests.memory: 1Gi |
| **LimitRange** | Namespace | Per pod/container defaults | default: 200m CPU |
| **requests** | Container | Guaranteed minimum | Scheduler uses for placement |
| **limits** | Container | Maximum allowed | Pods killed if exceed |

## LimitRange Types

```yaml
# Type 1: Container level (per container)
- type: Container
  default:           # Applied if not specified
    memory: 128Mi
    cpu: 200m
  defaultRequest:    # Applied if not specified
    memory: 64Mi
    cpu: 100m
  min:               # Minimum allowed
    memory: 32Mi
    cpu: 50m
  max:               # Maximum allowed
    memory: 512Mi
    cpu: 500m

# Type 2: Pod level (sum of all containers)
- type: Pod
  min:
    memory: 64Mi
    cpu: 100m
  max:
    memory: 1Gi
    cpu: 1000m
```

## ResourceQuota Scope

```yaml
# Quota limits (hard):
pods: 20                    # Max 20 pods in namespace
deployments.apps: 10        # Max 10 deployments
services: 10                # Max 10 services
configmaps: 20              # Max 20 configmaps
secrets: 20                 # Max 20 secrets
requests.cpu: 2             # Total CPU requests
requests.memory: 1Gi        # Total memory requests
limits.cpu: 4               # Total CPU limits
limits.memory: 2Gi          # Total memory limits
requests.storage: 10Gi      # Total PVC storage
persistentvolumeclaims: 5   # Max 5 PVCs
```

## Real-World Quota Strategy

### Multi-tenant Cluster

```yaml
# Tenant A namespace
ResourceQuota:
  requests.cpu: 5
  requests.memory: 5Gi
  pods: 50
  deployments: 20

# Tenant B namespace
ResourceQuota:
  requests.cpu: 10
  requests.memory: 10Gi
  pods: 100
  deployments: 40
```

### Development vs Production

```yaml
# Dev namespace: Loose
ResourceQuota:
  requests.cpu: 2
  requests.memory: 2Gi
  pods: 10

# Prod namespace: Strict
ResourceQuota:
  requests.cpu: 20
  requests.memory: 20Gi
  pods: 100
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Pod stuck Pending (quota exceeded) | Check: `kubectl describe quota`, delete some pods |
| Pod without requests/limits | LimitRange should apply defaults |
| Quota shows negative consumption | Bug (rare); try kubectl delete quota and reapply |
| Cannot create more objects | Check object count quotas (pods, services, etc.) |

## Quota vs Limits Hierarchy

```
Cluster
└── Node Limits (total node resources)
    └── Namespace Quota (total namespace gets)
        └── LimitRange (per pod defaults)
            └── Pod (actual pod consumption)
```

## Cleanup

```bash
kubectl delete resourcequota --all -n k8s-practice
kubectl delete limitrange --all -n k8s-practice
kubectl delete deployment quota-compliant-app -n k8s-practice
kubectl delete pod no-requests -n k8s-practice
```

## Quick Reference

```bash
# Create ResourceQuota
kubectl create quota compute \
  --hard=requests.cpu=1,requests.memory=1Gi \
  --hard=pods=10 -n k8s-practice

# View ResourceQuota
kubectl get resourcequota -n k8s-practice

# Describe ResourceQuota (shows used vs hard)
kubectl describe quota compute-quota -n k8s-practice

# Create LimitRange
kubectl create limitrange mem-limit \
  --max=512Mi --min=64Mi \
  -n k8s-practice

# View LimitRange
kubectl get limitrange -n k8s-practice

# Check resource consumption
kubectl get resourcequota -n k8s-practice \
  -o json | jq '.items[].status'

# Delete quota (increases available resources)
kubectl delete quota compute-quota -n k8s-practice
```

## Files Used

- `resourcequota-compute-demo.yaml` - CPU/Memory quota limits
- `resourcequota-storage-demo.yaml` - Storage and PVC quota limits
- `resourcequota-object-demo.yaml` - Object count quota limits
- `limitrange-demo.yaml` - LimitRange with container and pod defaults
