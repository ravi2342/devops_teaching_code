# Kubernetes Affinity Demo

## Overview

**Affinity** controls pod scheduling on nodes:
- **Pod Affinity**: Keep pods together (co-locate)
- **Pod Anti-Affinity**: Spread pods apart (high availability)
- **Node Affinity**: Schedule on specific nodes

Perfect for: Performance optimization, high availability, cost efficiency.

## Architecture

```
Pod Scheduling Decision Tree:
│
├── Pod Anti-Affinity
│   └── "Don't put me on same node as other frontend pods"
│       → Spreads across nodes for HA
│
├── Pod Affinity
│   └── "Put me on same node as backend pods"
│       → Co-locates for performance
│
└── Node Affinity
    └── "Put me only on GPU nodes"
        → Targets specific hardware
```

## Deploy

```bash
kubectl apply -f affinity-pod-anti-demo.yaml
kubectl apply -f affinity-pod-co-demo.yaml
kubectl apply -f affinity-node-demo.yaml

# Verify
kubectl get pods -n k8s-practice -o wide | grep -E "spread-pods|grouped-pods|node-affinity"
```

## Test Scenarios

### Test 1: Pod Anti-Affinity (Spread Pods)
```bash
kubectl apply -f affinity-pod-anti-demo.yaml

# Check pod placement
kubectl get pods -n k8s-practice -l app=spread-pods -o wide
# Output (multi-node cluster):
# NAME              NODE      READY
# spread-pods-1     node-1    1/1
# spread-pods-2     node-2    1/1
# spread-pods-3     node-3    1/1

# All pods on different nodes (anti-affinity working)

# In Kind single-node cluster:
# All pods on same node (no other nodes available)
# This is OK - preference is "preferred", not "required"
```

### Test 2: Pod Affinity (Co-locate Pods)
```bash
kubectl apply -f affinity-pod-co-demo.yaml

# Check pod placement
kubectl get pods -n k8s-practice -l app=grouped-pods -o wide
# Should be on same node(s) as spread-pods (if possible)

# Verify co-location
kubectl get pods -n k8s-practice -o wide | grep -E "spread-pods|grouped-pods"
# grouped-pods pods try to schedule on same node as spread-pods
```

### Test 3: Node Affinity (Required)
```bash
kubectl apply -f affinity-node-demo.yaml

# Check pod placement
kubectl get pods -n k8s-practice -l app=node-affinity-pods -o wide
# REQUIRED: Must have kubernetes.io/os=linux (always true on Linux)
# PREFERRED: Prefer not on control-plane

# Verify requirement met
kubectl describe pod node-affinity-pods-xyz -n k8s-practice | grep -A 10 "Affinity:"
```

### Test 4: View Affinity Rules
```bash
# Pod anti-affinity rules
kubectl get pod spread-pods-xyz -n k8s-practice -o yaml | grep -A 15 "affinity:"
# Shows:
# - podAntiAffinity
# - preferredDuringSchedulingIgnoredDuringExecution
# - topologyKey: kubernetes.io/hostname

# Pod affinity rules
kubectl get pod grouped-pods-xyz -n k8s-practice -o yaml | grep -A 15 "affinity:"
# Shows:
# - podAffinity
# - labelSelector matching spread-pods
```

### Test 5: Affinity Type: Preferred vs Required
```bash
# Our demo uses "preferred" (soft):
# - Tries to apply affinity rule
# - Schedules even if rule violated (if no other choice)

# "Required" (hard):
# - MUST apply affinity rule
# - Pod fails to schedule if rule can't be met

# Test case: 3 pods trying to be on different nodes
# Single-node cluster: All 3 fit on one node
# - Preferred: OK, all scheduled
# - Required: Pods would be Pending
```

### Test 6: Node Labels and Node Affinity
```bash
# View node labels
kubectl get nodes --show-labels | grep -i os
# Output: kubernetes.io/os=linux (standard label)

# View nodes
kubectl get nodes -o wide
# Our deployment requires linux (always true)

# Create custom node label (for testing)
kubectl label nodes <node-name> disk-type=ssd

# Then use in nodeAffinity:
# nodeSelector:
#   disk-type: ssd
```

### Test 7: Pod Scheduling Events
```bash
# View scheduling decisions
kubectl describe deployment spread-pods -n k8s-practice
# Events section shows:
# - "created pod replica set"
# - Scheduling process

# More detailed: pod events
kubectl describe pod spread-pods-xyz -n k8s-practice | grep -A 20 "Events:"
# Shows: Pod created, Scheduled, Started
```

### Test 8: Multi-Node Affinity Test
```bash
# This test requires multi-node cluster
# To test with Kind:
# kind create cluster --config - << EOF
# kind: Cluster
# apiVersion: kind.x-k8s.io/v1alpha4
# nodes:
# - role: control-plane
# - role: worker
# - role: worker
# EOF

# Then re-deploy affinity demos
# And verify pod distribution across nodes
```

## Key Concepts

| Concept | Purpose | Type |
|---------|---------|------|
| **podAntiAffinity** | Spread pods apart | Soft/Hard |
| **podAffinity** | Co-locate pods | Soft/Hard |
| **nodeAffinity** | Schedule on specific nodes | Soft/Hard |
| **topologyKey** | Spread basis | kubernetes.io/hostname |
| **preferredDuring...** | Soft preference (try but OK if violated) | - |
| **requiredDuring...** | Hard requirement (must be met) | - |

## Affinity Types Explained

```yaml
# Type 1: Pod Anti-Affinity (Soft)
podAntiAffinity:
  preferredDuringSchedulingIgnoredDuringExecution:
  - weight: 100
    podAffinityTerm:
      labelSelector:
        matchLabels:
          app: frontend
      topologyKey: kubernetes.io/hostname
# Result: Try to put this pod on different node than frontend pods
# (but schedule anyway if needed)

# Type 2: Pod Affinity (Hard)
podAffinity:
  requiredDuringSchedulingIgnoredDuringExecution:
  - labelSelector:
      matchLabels:
        app: cache
    topologyKey: kubernetes.io/hostname
# Result: MUST be on same node as cache pods
# (Pod won't schedule if cache not found)

# Type 3: Node Affinity
nodeAffinity:
  requiredDuringSchedulingIgnoredDuringExecution:
    nodeSelectorTerms:
    - matchExpressions:
      - key: kubernetes.io/os
        operator: In
        values:
        - linux
# Result: MUST run on Linux nodes (always true)
```

## Real-World Use Cases

### 1. Web Server Anti-Affinity (High Availability)
```yaml
Deployment: web-app (3 replicas)
Anti-Affinity: Spread across different nodes
Result: If 1 node fails, still have 2/3 replicas
```

### 2. Cache Co-location (Performance)
```yaml
Deployment: api-server (3 replicas)
Affinity: Run on same nodes as cache pods
Result: API can access cache locally (low latency)
```

### 3. GPU Node Affinity
```yaml
Deployment: ml-service (GPU-intensive)
Node Affinity: gpu-type=nvidia
Result: Scheduled only on nodes with GPU
```

### 4. Cost Optimization
```yaml
Deployment: dev-app
Node Affinity: node-type=spot (cheaper nodes)
Anti-Affinity: Spread for HA
Result: Runs on cheaper spot instances but still HA
```

## Weight-based Scheduling

```yaml
# Weight 0-100: Higher = stronger preference
preferredDuringSchedulingIgnoredDuringExecution:
- weight: 100  # Strong preference (100%)
  preference: ...
- weight: 50   # Weak preference (50%)
  preference: ...
- weight: 10   # Very weak preference (10%)
  preference: ...
```
Scheduler prefers nodes satisfying higher-weight preferences.

## Topology Keys

```yaml
# By hostname (different physical machines)
topologyKey: kubernetes.io/hostname

# By zone (different availability zones)
topologyKey: topology.kubernetes.io/zone

# By region (different regions)
topologyKey: topology.kubernetes.io/region

# Custom labels
topologyKey: custom-label: storage-tier
```

## Affinity vs NodeSelector

| Feature | NodeSelector | Affinity |
|---------|--------------|----------|
| **Simplicity** | Simple key=value | Complex (but flexible) |
| **Logic** | AND only | AND/OR/NOT |
| **Hard/Soft** | Only hard | Both hard & soft |
| **Topology** | No topology support | topologyKey support |
| **Use** | Simple cases | Complex scheduling |

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Pods Pending forever | Check: Node labels, affinity requirements too strict |
| All pods on one node | Expected with preferred + single node cluster |
| Affinity not working | Check: Labels correct, topologyKey exists |
| Anti-affinity violated | Using "preferred" = OK to violate; use "required" if strict |

## Cleanup

```bash
kubectl delete deployment spread-pods -n k8s-practice
kubectl delete deployment grouped-pods -n k8s-practice
kubectl delete deployment node-affinity-pods -n k8s-practice
```

## Quick Reference

```bash
# View pod placement
kubectl get pods -n k8s-practice -o wide | grep affinity

# View affinity rules
kubectl get pod <pod-name> -n k8s-practice -o yaml | grep -A 20 affinity

# Check node labels
kubectl get nodes --show-labels

# Label node
kubectl label nodes <node-name> key=value

# Remove label
kubectl label nodes <node-name> key-
```

## Files Used

- `affinity-pod-anti-demo.yaml` - Pod anti-affinity (spread)
- `affinity-pod-co-demo.yaml` - Pod affinity (co-locate)
- `affinity-node-demo.yaml` - Node affinity (specific nodes)
