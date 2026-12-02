# Kubernetes PodDisruptionBudget (PDB) Demo

## Overview

**PodDisruptionBudgets** maintain minimum availability during disruptions:
- Node maintenance
- Cluster upgrades
- Pod evictions

Guarantees: At least N pods always available, or max M pods disrupted.

Perfect for: Mission-critical applications, production deployments.

## Architecture

```
Disruption Event (node maintenance)
        ↓
Check PDB for deployment
        ↓
Decision: Safe to evict this pod?
├── YES: Evict pod
└── NO: Skip pod (protect availability)
```

## Deploy

```bash
kubectl apply -f pdb-min-available-demo.yaml
kubectl apply -f pdb-max-unavailable-demo.yaml
kubectl apply -f pdb-percentage-demo.yaml
kubectl apply -f pdb-critical-demo.yaml

# Verify
kubectl get pdb -n k8s-practice
kubectl get deployment -n k8s-practice | grep pdb
```

## Test Scenarios

### Test 1: Deploy PDB (minAvailable)
```bash
kubectl apply -f pdb-min-available-demo.yaml

# Verify deployment and PDB
kubectl get deployment pdb-demo-app -n k8s-practice
# Output: 3 replicas running

kubectl get pdb pdb-min-available -n k8s-practice
# Output:
# NAME               MIN AVAILABLE  MAX UNAVAILABLE  ALLOWED DISRUPTIONS
# pdb-min-available  1              N/A              2
# (at least 1 pod must stay available, max 2 can be disrupted)
```

### Test 2: View PDB Details
```bash
# Detailed PDB info
kubectl describe pdb pdb-min-available -n k8s-practice
# Shows:
# - minAvailable: 1
# - Selector: app=pdb-demo-app
# - Disruptions allowed: 2 (out of 3)
# - Current pod count: 3
```

### Test 3: Check PDB Status
```bash
# Check how many disruptions allowed
kubectl get pdb pdb-min-available -n k8s-practice \
  -o custom-columns=NAME:.metadata.name,\
MINAVAIL:.spec.minAvailable,\
ALLOWED:.status.disruptionsAllowed

# ALLOWED DISRUPTIONS: 2
# This means: Up to 2 pods can be disrupted, 1 must stay
```

### Test 4: maxUnavailable PDB
```bash
# Deploy maxUnavailable type
kubectl apply -f pdb-max-unavailable-demo.yaml

# View both types
kubectl get pdb -n k8s-practice
# Shows:
# - min-available: minAvailable=1, allowed disruptions=2
# - max-unavailable: maxUnavailable=1, allowed disruptions=1

# maxUnavailable=1 means: Max 1 pod can be down at once
# Equivalent to minAvailable=2 (out of 3)
```

### Test 5: Percentage-based PDB
```bash
# Deploy percentage PDB (25% of 4 replicas = 1 pod)
kubectl apply -f pdb-percentage-demo.yaml

# Check percentage calculation
kubectl get pdb pdb-percentage -n k8s-practice
# Output:
# MINAVAILABLE  MAXUNAVAILABLE
# N/A           1 (25% of 4 replicas)

# ALLOWED DISRUPTIONS: 1
# (only 1 out of 4 can be disrupted)
```

### Test 6: Critical App PDB
```bash
# Deploy critical app (5 replicas, minAvailable=3)
kubectl apply -f pdb-critical-demo.yaml

# Check critical PDB
kubectl get pdb critical-app-pdb -n k8s-practice
# Output:
# MINAVAILABLE  ALLOWED DISRUPTIONS
# 3             2
# (At least 3 of 5 must be available, only 2 can be disrupted)

# This is strict: 60% availability required
```

### Test 7: Manual Pod Eviction Respects PDB
```bash
# Try to evict pods one by one
kubectl get pods -n k8s-practice -l app=pdb-demo-app
# Shows: 3 pods (pdb-demo-app-xyz)

# Delete pod 1 (allowed - stays within PDB)
kubectl delete pod pdb-demo-app-xyz -n k8s-practice
# Pod is deleted, new one created to maintain replicas

# New pod is created by ReplicaSet to maintain count
# PDB allows this because disruptions allowed = 2

# Delete multiple pods quickly
for i in {1..3}; do
  kubectl delete pod pdb-demo-app-$i -n k8s-practice &
done
wait

# After 2 are deleted, 3rd may be delayed/blocked (PDB enforcement)
```

### Test 8: Drain Node (Respects PDB)
```bash
# In production, node drain respects PDB:
kubectl drain <node-name> --ignore-daemonsets

# Kubernetes will:
# 1. Check each pod's PDB
# 2. Only evict if disruptions allowed > 0
# 3. Decrease disruptions allowed count
# 4. Wait for pod to reschedule on other nodes

# Example output:
# node/<node> cordoned
# evicting pod...
# pod evicted
# pod evicted  (respects PDB constraints)
# ...node drained successfully

# Pods were evicted according to PDB rules
# minAvailable constraints maintained throughout
```

## Key Concepts

| Concept | Purpose | Example |
|---------|---------|---------|
| **minAvailable** | Minimum pods that must stay up | minAvailable: 1 (of 3) |
| **maxUnavailable** | Maximum pods that can go down | maxUnavailable: 1 |
| **disruptionsAllowed** | Current available disruptions | Shows 2 disruptions allowed |
| **evictionPolicy** | How pods are evicted | Respects PDB constraints |

## minAvailable vs maxUnavailable

```yaml
# Both mean the same thing, different perspectives:

# Perspective 1: Minimum up
minAvailable: 2     # At least 2 pods up (out of 3)

# Perspective 2: Maximum down
maxUnavailable: 1   # At most 1 pod down (out of 3)

# Both guarantee same availability level
# Choose based on what makes sense for your app
```

## Disruption Events

Events that respect PDB:
- ✅ `kubectl drain node` (controlled eviction)
- ✅ Node maintenance
- ✅ Cluster upgrade
- ✅ Horizontal Pod Autoscaler scaling down
- ✅ Pod eviction by API

Events that DO NOT respect PDB:
- ❌ Direct pod deletion
- ❌ Force pod deletion
- ❌ Pod resource exhaustion (memory, CPU limits)
- ❌ Node power failure

## Real-World PDB Strategy

```yaml
# Development: Loose constraints
pdb-dev:
  maxUnavailable: "50%"  # Can tolerate 50% downtime

# Staging: Stricter constraints
pdb-staging:
  minAvailable: 1        # At least 1 replica

# Production: Strict constraints
pdb-prod:
  minAvailable: 3        # At least 3 of 5 replicas (60% up)
  # With 5 replicas: max 2 can be disrupted at once
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Pod deletion seems slow | PDB might be preventing fast eviction |
| Cannot drain node | Check PDBs preventing pod eviction |
| PDB blocking disruptions | Temporarily increase maxUnavailable or reduce minAvailable |
| Not enough replicas | PDB requires minimum pods: increase replicas or reduce PDB constraints |

## PDB with Deployments

```bash
# Check PDB impact on deployment scaling down
kubectl scale deployment pdb-demo-app --replicas=1 -n k8s-practice

# Kubernetes:
# 1. Plans to scale down from 3 to 1
# 2. Checks PDB (minAvailable=1)
# 3. Only disrupts when allowed
# 4. Gradually evicts 2 pods (respecting minAvailable)
# 5. Deployment ends with 1 pod
```

## Cleanup

```bash
kubectl delete pdb --all -n k8s-practice
kubectl delete deployment pdb-demo-app -n k8s-practice
kubectl delete deployment pdb-max-unavailable-app -n k8s-practice
kubectl delete deployment pdb-percentage-app -n k8s-practice
kubectl delete deployment critical-app -n k8s-practice
```

## Quick Reference

```bash
# Create PDB
kubectl create pdb my-pdb \
  --min-available=1 \
  --selector=app=web-app \
  -n k8s-practice

# View PDBs
kubectl get pdb -n k8s-practice

# Describe PDB
kubectl describe pdb my-pdb -n k8s-practice

# Check disruptions allowed
kubectl get pdb -o custom-columns=NAME:.metadata.name,\
MINAVAIL:.spec.minAvailable,\
ALLOWED:.status.disruptionsAllowed \
-n k8s-practice

# Delete PDB
kubectl delete pdb my-pdb -n k8s-practice

# Test drain (respects PDB)
kubectl drain <node-name> --ignore-daemonsets --dry-run=client
```

## Files Used

- `pdb-min-available-demo.yaml` - Deployment with minAvailable=1
- `pdb-max-unavailable-demo.yaml` - Deployment with maxUnavailable=1
- `pdb-percentage-demo.yaml` - Deployment with maxUnavailable="25%"
- `pdb-critical-demo.yaml` - Critical app with minAvailable=3 (out of 5)
