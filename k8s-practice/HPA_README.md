# Kubernetes HPA (HorizontalPodAutoscaler) Demo

## Overview

**HPA** automatically scales the number of pod replicas based on metrics:
- CPU usage
- Memory usage
- Custom metrics (requests/sec, latency)

Scales: 1 → 5 replicas (or any min/max)
Perfect for: Web servers, APIs under variable load

## Architecture

```
Metrics Server (collects CPU/Memory)
        ↓
HPA (evaluates metrics)
        ↓
Decision: Scale up/down?
        ↓
Deployment (adjusts replicas)
```

## Deploy

```bash
# Verify metrics-server is running (required for HPA)
kubectl get deployment metrics-server -n kube-system

# If not ready, restart it
kubectl rollout restart deployment metrics-server -n kube-system

# Deploy HPA demos
kubectl apply -f hpa-cpu-demo.yaml
kubectl apply -f hpa-memory-demo.yaml

# Verify
kubectl get hpa -n k8s-practice
kubectl get deployment -n k8s-practice | grep hpa
```

## Test Scenarios

### Test 1: Deploy HPA (CPU-based)
```bash
kubectl apply -f hpa-cpu-demo.yaml

# Verify HPA created
kubectl get hpa hpa-cpu-scaler -n k8s-practice
# Output:
# NAME              REFERENCE           TARGETS       MINPODS  MAXPODS  REPLICAS  AGE
# hpa-cpu-scaler    Deployment/hpa-...  <unknown>/50%  2        5        2         10s

# TARGETS: <unknown> = metrics not ready yet (wait 1-2 min)
# REPLICAS: 2 (current, matching minReplicas)
```

### Test 2: Wait for Metrics Collection
```bash
# Metrics take 1-2 minutes to become available
# Poll until metrics show

for i in {1..60}; do
  kubectl get hpa hpa-cpu-scaler -n k8s-practice
  sleep 2
done

# Once metrics ready, output shows CPU percentage:
# TARGETS: 10%/50%  (current 10%, target 50%)
```

### Test 3: View HPA Details
```bash
# Detailed HPA information
kubectl describe hpa hpa-cpu-scaler -n k8s-practice
# Output shows:
# - Metrics: resource cpu
# - Target: 50% average utilization
# - Current: 10%
# - Min/Max Replicas: 2-5
# - Conditions: ScalingActive, ScalingLimited
# - Events: Scaling history
```

### Test 4: Scale Up by Increasing Load
```bash
# Generate CPU load on the deployment
# Create a load-generating pod
kubectl run -it --image=busybox load-generator -n k8s-practice -- /bin/sh

# Inside pod, run:
while true; do wget -q -O- http://hpa-cpu-service:80; done

# This sends continuous requests to the service
# Watch replicas increase

# In another terminal:
kubectl get hpa hpa-cpu-scaler -n k8s-practice -w
# REPLICAS should increase from 2 → 3 → 4 → 5

# Takes a few minutes due to stabilization window
```

### Test 5: View Scaled Deployment
```bash
# Check deployment replicas
kubectl get deployment hpa-cpu-app -n k8s-practice
# Output:
# NAME        READY   UP-TO-DATE  AVAILABLE  REPLICAS
# hpa-cpu-app  5/5     5           5          5
# (scaled up to max 5)

# View individual pods
kubectl get pods -n k8s-practice -l app=hpa-cpu-app
# Shows: 5 pods running
```

### Test 6: Scale Down by Reducing Load
```bash
# Stop the load-generator
# (Ctrl+C in the while loop)

# Wait for scale-down (5-10 minutes due to stabilization window)
kubectl get hpa hpa-cpu-scaler -n k8s-practice -w
# REPLICAS should decrease from 5 → 4 → 3 → 2

# scaleDown stabilizationWindowSeconds: 300 (5 min)
# Prevents rapid scaling up/down
```

### Test 7: Memory-based HPA
```bash
# Deploy memory-based HPA
kubectl apply -f hpa-memory-demo.yaml

# Check memory HPA
kubectl get hpa hpa-memory-scaler -n k8s-practice
# Scales when memory usage > 70%
```

### Test 8: HPA Events and Status
```bash
# Check HPA events
kubectl describe hpa hpa-cpu-scaler -n k8s-practice | tail -20
# Shows: Scaling history and reasons

# Example events:
# - "scaled up from 2 to 3 pods"
# - "scaled up from 3 to 4 pods"

# View HPA YAML for current metrics
kubectl get hpa hpa-cpu-scaler -n k8s-practice -o yaml | grep -A 20 "status:"
```

## Key Concepts

| Concept | Purpose | Example |
|---------|---------|---------|
| **minReplicas** | Minimum pods | 2 |
| **maxReplicas** | Maximum pods | 5 |
| **targetAverageUtilization** | CPU/Memory % threshold | 50% = scale up if > 50% |
| **stabilizationWindowSeconds** | Delay before scaling | 300 = wait 5 min after last scale |

## HPA Metric Types

```yaml
# Type 1: Resource (CPU/Memory) - Most common
metrics:
- type: Resource
  resource:
    name: cpu
    target:
      type: Utilization
      averageUtilization: 50  # %

# Type 2: Custom Metrics (requires custom metrics API)
metrics:
- type: Pods
  pods:
    metric:
      name: http_requests_per_second
    target:
      type: AverageValue
      averageValue: "100"

# Type 3: External Metrics
metrics:
- type: External
  external:
    metric:
      name: queue_depth
    target:
      type: Value
      value: "1000"
```

## Scaling Behavior

```yaml
behavior:
  scaleUp:
    stabilizationWindowSeconds: 0    # Scale up immediately
    policies:
    - type: Percent
      value: 100                      # Double replicas max
      periodSeconds: 15
  
  scaleDown:
    stabilizationWindowSeconds: 300   # Wait 5 min before scale down
    policies:
    - type: Percent
      value: 50                       # Reduce by 50% max
      periodSeconds: 15
```

## Real-World Use Cases

### 1. Web Server under Variable Traffic
```yaml
Deployment: web-app
HPA:
  minReplicas: 2
  maxReplicas: 10
  targetCPU: 70%
```
→ Auto-scales during peak hours, saves costs during quiet hours

### 2. API Server with Request-based Scaling
```yaml
HPA:
  metrics:
  - custom metric: requests_per_second
  targetValue: 1000 req/sec
```
→ Maintains consistent response time

### 3. Batch Processing
```yaml
HPA for Job workers
  targetMemory: 80%
```
→ Scales workers based on queue depth

## Troubleshooting

| Issue | Solution |
|-------|----------|
| HPA shows `<unknown>` metrics | Wait 1-2 min for metrics-server, or restart it |
| HPA not scaling | Check: metrics available, targetAverageUtilization setting |
| Scales too aggressively | Increase stabilizationWindowSeconds |
| Not reaching max replicas | Check: resource requests defined, pod scheduling issues |

## Prerequisites

```bash
# Metrics Server MUST be running
kubectl get deployment metrics-server -n kube-system
# If not ready:
kubectl rollout restart deployment metrics-server -n kube-system

# Pods MUST have resource requests defined
# (HPA uses requests to calculate utilization %)
resources:
  requests:
    cpu: 100m
    memory: 64Mi
```

## Cleanup

```bash
kubectl delete hpa --all -n k8s-practice
kubectl delete deployment hpa-cpu-app -n k8s-practice
kubectl delete deployment hpa-memory-app -n k8s-practice
kubectl delete pod load-generator -n k8s-practice
```

## Quick Reference

```bash
# Create HPA from command
kubectl autoscale deployment web-app \
  --min=2 --max=10 \
  --cpu-percent=70 -n k8s-practice

# View HPA
kubectl get hpa -n k8s-practice

# Watch scaling in action
kubectl get hpa -w -n k8s-practice

# Describe HPA
kubectl describe hpa hpa-cpu-scaler -n k8s-practice

# View HPA metrics
kubectl top pods -n k8s-practice | head -10

# Delete HPA (stops autoscaling)
kubectl delete hpa hpa-cpu-scaler -n k8s-practice
```

## Files Used

- `hpa-cpu-demo.yaml` - HPA based on CPU usage (50% target)
- `hpa-memory-demo.yaml` - HPA based on memory usage (70% target)
