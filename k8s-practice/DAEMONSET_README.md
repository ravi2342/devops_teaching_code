# Kubernetes DaemonSet Demo

## Overview

**DaemonSets** ensure a pod runs on every node in the cluster. Perfect for:
- Monitoring agents (Prometheus, Datadog)
- Log collectors (Fluentd, Logstash)
- Network plugins (CNI)
- Security agents
- System services

Each node gets exactly 1 pod (or 0 if tolerations don't match).

## Architecture

```
DaemonSet (One Pod Per Node)
│
├── Node 1: Pod running
├── Node 2: Pod running
├── Node 3: Pod running
│   (automatically added if node joins)
│
└── Control Plane: Optionally skipped (via tolerations)
```

## Deploy

```bash
kubectl apply -f daemonset-basic-demo.yaml
kubectl apply -f daemonset-selector-demo.yaml

# Verify
kubectl get daemonset -n k8s-practice
kubectl get pods -n k8s-practice -o wide | grep -E "node-monitor|worker-logger"
```

## Test Scenarios

### Test 1: Deploy DaemonSet
```bash
kubectl apply -f daemonset-basic-demo.yaml

# Verify DaemonSet created
kubectl get daemonset node-monitor -n k8s-practice
# Output:
# NAME          DESIRED   CURRENT   READY   NODE SELECTOR
# node-monitor  1         1         1       <none>

# DESIRED: Number of nodes (1 in Kind cluster)
# CURRENT: Running pods (1 running)
```

### Test 2: View DaemonSet Pods Distribution
```bash
# Get all pods with node assignments
kubectl get pods -n k8s-practice -l app=node-monitor -o wide
# Output shows: Each pod has NODE assigned

# In Kind cluster with 1 node:
# - 1 pod on control-plane node

# Verify pod-to-node mapping
kubectl get pods -n k8s-practice -l app=node-monitor \
  -o custom-columns=POD:.metadata.name,NODE:.spec.nodeName
```

### Test 3: DaemonSet with NodeSelector
```bash
# Deploy selector-based DaemonSet
kubectl apply -f daemonset-selector-demo.yaml

# This DaemonSet only runs on worker nodes
# (nodeSelector: node-role.kubernetes.io/worker)

# Check if it runs (in Kind, no worker nodes by default)
kubectl get daemonset worker-logger -n k8s-practice
# Output: DESIRED=0 (no worker nodes available)

# DESIRED: 0 (no nodes match selector)
# CURRENT: 0 (no pods running)
```

### Test 4: View DaemonSet Details
```bash
# Describe DaemonSet
kubectl describe daemonset node-monitor -n k8s-practice
# Shows:
# - Selector: app=node-monitor
# - Tolerations: Matches control-plane taint
# - Update Strategy: RollingUpdate
# - Node Selector: (none for basic)
# - Pod Template: Container specs

# Events: Shows pod creation/deletion on nodes
```

### Test 5: Add a Node and Watch Pod Creation
```bash
# In production cluster with multiple nodes:
# kubectl get nodes
# Output: node1, node2, node3
# DaemonSet automatically creates pod on each

# In Kind, create multi-node cluster first:
# kind create cluster --config - << EOF
# kind: Cluster
# apiVersion: kind.x-k8s.io/v1alpha4
# nodes:
# - role: control-plane
# - role: worker
# - role: worker
# EOF

# Then watch DaemonSet pods auto-create on new nodes
```

### Test 6: DaemonSet with Affinity
```bash
# View affinity rules
kubectl get daemonset node-monitor -n k8s-practice -o yaml \
  | grep -A 10 "affinity:"
# Shows: preferredDuringSchedulingIgnoredDuringExecution
# Prefers not to run on control-plane (weight: 100)
```

### Test 7: Check Pod Logs (Monitoring Agent)
```bash
# Get logs from DaemonSet pod
POD=$(kubectl get pods -n k8s-practice -l app=node-monitor \
  -o jsonpath='{.items[0].metadata.name}')

# View logs
kubectl logs $POD -n k8s-practice
# Output: Shows monitoring/health check output

# View pod metrics
kubectl top pod $POD -n k8s-practice
# Shows: CPU and Memory usage
```

### Test 8: Update DaemonSet (Rolling Update)
```bash
# Change image in DaemonSet
kubectl set image daemonset/node-monitor \
  monitor=nginx:1.20-alpine \
  -n k8s-practice

# Watch rolling update
kubectl get daemonset node-monitor -n k8s-practice -w
# Output: Shows update progress
# DESIRED=1, UPDATED=1, READY=1

# Old pod is replaced with new image
kubectl get pods -n k8s-practice -l app=node-monitor -o yaml \
  | grep "image:"
```

## Key Concepts

| Concept | Purpose | Example |
|---------|---------|---------|
| **DESIRED** | Pods needed (1 per matching node) | 3 (3 nodes) |
| **CURRENT** | Actually running | 3 |
| **READY** | Passing readiness checks | 3 |
| **nodeSelector** | Run only on nodes with labels | node-role.kubernetes.io/worker |
| **tolerations** | Allow running on tainted nodes | node-role.kubernetes.io/control-plane |
| **updateStrategy** | How to update pods | RollingUpdate or OnDelete |

## Update Strategies

```yaml
# RollingUpdate (default): Gradually replace pods
updateStrategy:
  type: RollingUpdate
  rollingUpdate:
    maxUnavailable: 1  # Max pods down at once

# OnDelete: Only update when pod manually deleted
updateStrategy:
  type: OnDelete
```

## Real-World Use Cases

### 1. Monitoring Agent (Prometheus Node Exporter)
```yaml
DaemonSet: node-exporter
- Image: prom/node-exporter
- nodeSelector: (none - run on all)
- tolerations: Allow control-plane
- ports: [9100] (Prometheus scrapes here)
```

### 2. Log Collector (Fluentd)
```yaml
DaemonSet: fluentd-logger
- Image: fluent/fluentd
- volumeMounts: /var/log (collect node logs)
- output: Send to centralized logging (ELK, Datadog)
```

### 3. Security Agent (Falco)
```yaml
DaemonSet: falco
- Image: falcosecurity/falco
- securityContext: privileged (needs deep kernel access)
- Detects: Anomalies, security threats on all nodes
```

### 4. Network Plugin (Calico)
```yaml
DaemonSet: calico-node
- Image: calico/node
- Network: Manages CNI on each node
- Installed: By cluster during setup
```

## DaemonSet vs Deployment

| Feature | DaemonSet | Deployment |
|---------|-----------|-----------|
| **Pods** | 1 per matching node | Exact number specified |
| **Update** | Rolling by default | Rolling/Blue-Green |
| **Use Case** | Node-level services | Stateless apps |
| **Example** | Log collector | Web server |

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Pods not running on all nodes | Check: nodeSelector labels, taints/tolerations |
| DaemonSet stuck updating | Check pod logs for errors, increase timeouts |
| Too many pod replicas | Check if running on control-plane (normal) |
| DaemonSet pods OOMKilled | Increase memory limits |

## Cleanup

```bash
kubectl delete daemonset node-monitor -n k8s-practice
kubectl delete daemonset worker-logger -n k8s-practice
```

## Quick Reference

```bash
# Create DaemonSet
kubectl create daemonset my-daemon \
  --image=nginx

# View DaemonSet
kubectl get daemonset -n k8s-practice

# Describe
kubectl describe daemonset node-monitor -n k8s-practice

# Scale (not applicable - scales with nodes)
# But can update image:
kubectl set image daemonset/node-monitor \
  container-name=nginx:latest -n k8s-practice

# View pod distribution
kubectl get pods -n k8s-practice -l app=node-monitor -o wide

# Delete DaemonSet
kubectl delete daemonset node-monitor -n k8s-practice
```

## Files Used

- `daemonset-basic-demo.yaml` - Basic DaemonSet with tolerations for control-plane
- `daemonset-selector-demo.yaml` - DaemonSet with nodeSelector for worker nodes
