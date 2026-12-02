# Kubernetes Taints and Tolerations Demo

## Overview

**Taints** mark nodes to repel certain pods (unless tolerated).
**Tolerations** allow pods to run on tainted nodes.

Perfect for:
- Dedicated node pools (GPU nodes, high-memory nodes)
- Maintenance windows
- Cost isolation (spot instances)
- Security zones

## Architecture

```
Node Taints & Pod Tolerations:
│
├── Node without taint: All pods allowed
│
├── Node with taint (gpu=true:NoSchedule)
│   ├── Pod without toleration: Cannot run
│   └── Pod with matching toleration: Can run
│
└── Node with taint (maintenance=true:NoExecute)
    └── Existing pods evicted if no toleration
```

## Deploy

```bash
kubectl apply -f taints-tolerations-regular-demo.yaml
kubectl apply -f taints-tolerations-gpu-demo.yaml
kubectl apply -f taints-tolerations-special-demo.yaml

# Verify
kubectl get pods -n k8s-practice -o wide | grep -E "regular|gpu|special"
```

## Test Scenarios

### Test 1: Deploy Pods (No Taint Yet)
```bash
kubectl apply -f taints-tolerations-regular-demo.yaml
kubectl apply -f taints-tolerations-gpu-demo.yaml

# Both deployments should schedule normally (no taints on nodes)
kubectl get pods -n k8s-practice | grep -E "regular-pods|gpu-pods"
# Output: Both running (2 replicas each)
```

### Test 2: Add Taint to Node
```bash
# List nodes
kubectl get nodes
# Output: bug-report-portal-control-plane (or similar)

# Add taint: gpu=true:NoSchedule
kubectl taint nodes <node-name> gpu=true:NoSchedule
# Output: node/bug-report-portal-control-plane tainted

# Verify taint added
kubectl describe node <node-name> | grep -A 5 "Taints:"
# Shows: gpu=true:NoSchedule
```

### Test 3: Regular Pods Cannot Run on Tainted Node
```bash
# Delete and re-create regular-pods
kubectl delete deployment regular-pods -n k8s-practice
kubectl apply -f taints-tolerations-regular-demo.yaml

# Check pod status
kubectl get pods -n k8s-practice | grep regular-pods
# Output: Pending (cannot run on tainted node)

# View pod events
kubectl describe deployment regular-pods -n k8s-practice | tail -15
# Shows: "node had taints that the pod didn't tolerate"
```

### Test 4: GPU Pods Tolerate and Run
```bash
# GPU pods have toleration for gpu=true:NoSchedule
kubectl get pods -n k8s-practice | grep gpu-pods
# Output: Running (toleration allows running on tainted node)

# Verify toleration
kubectl get deployment gpu-pods -n k8s-practice -o yaml | grep -A 5 "tolerations:"
# Shows: 
# - key: gpu
#   value: "true"
#   effect: NoSchedule
```

### Test 5: Remove Taint
```bash
# Remove taint with minus sign at end
kubectl taint nodes <node-name> gpu=true:NoSchedule-
# Output: node/... untainted

# Verify taint removed
kubectl describe node <node-name> | grep -A 5 "Taints:"
# Shows: None (taints removed)

# Regular pods should now schedule
kubectl get pods -n k8s-practice | grep regular-pods
# Output: Running (after a few seconds)
```

### Test 6: Multiple Tolerations
```bash
# Deploy special-pods (tolerates multiple taints)
kubectl apply -f taints-tolerations-special-demo.yaml

# Add multiple taints
kubectl taint nodes <node-name> special=true:NoSchedule
kubectl taint nodes <node-name> general=true:NoSchedule

# Special pods should still run (tolerate both)
kubectl get pods -n k8s-practice | grep special-pods
# Output: Running (tolerates multiple taints)

# View tolerations
kubectl get deployment special-pods -n k8s-practice -o yaml | grep -A 15 "tolerations:"
```

### Test 7: NoExecute Effect (Eviction)
```bash
# Add NoExecute taint (evicts existing pods without toleration)
kubectl taint nodes <node-name> maintenance=true:NoExecute

# Pods without toleration are evicted
kubectl get pods -n k8s-practice | grep regular-pods
# Output: Terminating → Pending (evicted, cannot reschedule)

# GPU pods not evicted (they tolerate)
kubectl get pods -n k8s-practice | grep gpu-pods
# Output: Running (toleration prevents eviction)

# Grace period: tolerationSeconds
# default: immediate eviction
# if set: grace period before eviction
```

### Test 8: Toleration Operators
```bash
# View different toleration operators in special-pods
kubectl get deployment special-pods -n k8s-practice -o yaml | grep -A 20 "tolerations:"

# Operators:
# 1. Equal: exact match (key, operator, value must all match)
#    - key: special, operator: Equal, value: "true"
#
# 2. Exists: any value for key (operator: Exists, no value needed)
#    - key: general, operator: Exists
#
# 3. wildcard: any taint
#    - key: any, operator: Exists
```

## Taint Effects

| Effect | Meaning | Behavior |
|--------|---------|----------|
| **NoSchedule** | Don't schedule new pods | Existing pods unaffected |
| **NoExecute** | Don't schedule + evict existing | Pods immediately evicted (unless tolerated) |
| **PreferNoSchedule** | Prefer not to schedule (best effort) | Soft preference |

## Common Taints

```bash
# GPU Node (specialized hardware)
kubectl taint nodes gpu-node gpu=true:NoSchedule

# High-memory node (for memory-intensive apps)
kubectl taint nodes highmem-node memory=high:NoSchedule

# Spot instance (cheaper, can be evicted)
kubectl taint nodes spot-node spot=true:NoExecute

# Maintenance window (temporarily unavailable)
kubectl taint nodes node-1 maintenance=true:NoExecute \
  --overwrite  # Update existing taint

# Dedicated nodes (for specific tenants)
kubectl taint nodes tenant-a-node tenant=a:NoSchedule
```

## Real-World Use Cases

### 1. GPU Node Pool
```bash
# Taint GPU nodes
kubectl taint nodes gpu-node-1 gpu=true:NoSchedule

# ML service tolerates it
tolerations:
- key: gpu
  operator: Equal
  value: "true"
  effect: NoSchedule
```

### 2. Spot Instance Nodes
```bash
# Taint spot nodes (can be evicted)
kubectl taint nodes spot-node spot=true:NoExecute \
  tolerationSeconds: 300  # 5 min grace

# Worker pods tolerate and evict gracefully
tolerations:
- key: spot
  operator: Equal
  value: "true"
  effect: NoExecute
  tolerationSeconds: 300
```

### 3. Maintenance Window
```bash
# Temporarily taint node for maintenance
kubectl taint nodes node-1 maintenance=true:NoExecute

# Critical pods tolerate (must stay up)
# Non-critical pods evicted and reschedule elsewhere
```

### 4. Multi-tenant Isolation
```bash
# Team A gets dedicated node
kubectl taint nodes team-a-node tenant=a:NoSchedule

# Team A pods tolerate
tolerations:
- key: tenant
  operator: Equal
  value: "a"
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Pod Pending with taint error | Add toleration matching taint, or remove taint |
| Pod evicted unexpectedly | Check node taints with NoExecute effect |
| Cannot add toleration to running pod | Redeploy pod (cannot modify running pod specs) |
| Pods not evicted with NoExecute | Increase tolerationSeconds or remove taint |

## Taint vs NodeSelector

| Feature | Taint/Toleration | NodeSelector |
|---------|-----------------|--------------|
| **Purpose** | Repel pods (node-driven) | Attract pods (pod-driven) |
| **Direction** | Node says "don't run here unless..." | Pod says "run me here" |
| **Flexibility** | More control (multiple effects) | Simpler |
| **Typical Use** | Restrict access to nodes | Select specific nodes |

## Cleanup

```bash
# Remove all taints from node
kubectl taint nodes <node-name> gpu=true:NoSchedule- \
  special=true:NoSchedule- \
  maintenance=true:NoExecute-

# Or remove specific node taints
kubectl taint nodes <node-name> --list  # View taints
kubectl taint nodes <node-name> <key>-  # Remove by key

# Delete deployments
kubectl delete deployment regular-pods -n k8s-practice
kubectl delete deployment gpu-pods -n k8s-practice
kubectl delete deployment special-pods -n k8s-practice
```

## Quick Reference

```bash
# Add taint
kubectl taint nodes <node> <key>=<value>:<effect>

# Examples:
kubectl taint nodes node-1 gpu=true:NoSchedule
kubectl taint nodes node-1 spot=true:NoExecute
kubectl taint nodes node-1 maintenance=true:NoSchedule

# List taints
kubectl describe node <node> | grep Taints

# Remove taint (add minus at end)
kubectl taint nodes <node> <key>:<effect>-

# Remove all taints for key
kubectl taint nodes <node> <key>-

# Update taint
kubectl taint nodes <node> <key>=<value>:<effect> --overwrite

# View node taints
kubectl get nodes -o custom-columns=NAME:.metadata.name,TAINTS:.spec.taints
```

## Files Used

- `taints-tolerations-regular-demo.yaml` - Pods without tolerations
- `taints-tolerations-gpu-demo.yaml` - Pods with single toleration
- `taints-tolerations-special-demo.yaml` - Pods with multiple tolerations
