# Kubernetes Probes - Pod Health Checks Demo

Probes are health checks that Kubernetes uses to monitor pod status.
Three types: Startup, Readiness, and Liveness probes.

## 📋 Overview

- **Startup Probe:** Has the app finished starting up?
- **Readiness Probe:** Can the pod accept traffic?
- **Liveness Probe:** Is the pod still alive?
- **Detection Method:** HTTP GET, TCP Socket, or exec command
- **File:** `probes-demo.yaml` (includes Pod and Deployment examples)

---

## 🎯 Three Probe Types

| Probe | Purpose | Action | Use Case |
|-------|---------|--------|----------|
| **Startup** | App finished initializing | Fails = pod killed | Slow-starting apps (Java, .NET) |
| **Readiness** | Pod ready to receive traffic | Fails = removed from service | DB initialization complete |
| **Liveness** | App still running | Fails = pod restarted | Detect deadlock, hung process |

---

## 📊 Probe Timeline

```
Pod Starts
    │
    ▼
┌─────────────────────────────────────┐
│ STARTUP PROBE (initialDelaySeconds: 0)│
│ Checks: App finished starting        │
│ Success = Continue to readiness      │
│ Failure = Pod killed and recreated   │
└──────────────────┬──────────────────┘
                   │ (after startup succeeds)
                   ▼
┌─────────────────────────────────────┐
│ READINESS PROBE (initialDelaySeconds: 5)│
│ Checks: Pod ready for traffic        │
│ Success = Pod added to service       │
│ Failure = Pod removed from service   │
└──────────────────┬──────────────────┘
                   │ (continuous checking)
                   ▼
┌─────────────────────────────────────┐
│ LIVENESS PROBE (initialDelaySeconds: 10)│
│ Checks: Pod still healthy            │
│ Success = Keep running               │
│ Failure = Pod restarted              │
└─────────────────────────────────────┘
```

---

## 🚀 Deploy

```bash
# Deploy Pod with all three probes
kubectl apply -f probes-demo.yaml -n k8s-practice

# Verify Pod created
kubectl get pods -n k8s-practice | grep probe-demo
# NAME           READY   STATUS    RESTARTS   AGE
# probe-demo-pod 1/1     Running   0          10s

# Verify Deployment created with 3 replicas
kubectl get deployment -n k8s-practice
# NAME                 READY   UP-TO-DATE   AVAILABLE   AGE
# probes-deployment    3/3     3            3           10s

# Check probe events
kubectl describe pod probe-demo-pod -n k8s-practice
```

---

## Expected Output

```bash
kubectl describe pod probe-demo-pod -n k8s-practice

# Events section shows probe activity:
# LAST SEEN   TYPE     REASON      MESSAGE
# 2s          Normal   Scheduled   Successfully assigned
# 2s          Normal   Pulled      Container image "nginx:alpine" pulled
# 2s          Normal   Created     Created container nginx
# 2s          Normal   Started     Started container nginx
# 0s          Normal   Probe       Liveness probe succeeded
# 0s          Normal   Probe       Readiness probe succeeded
```

---

## 🧪 Testing Probes

### **Test 1: Watch Startup Probe**

```bash
# Create pod and watch startup probe
kubectl get pods -n k8s-practice --watch

# In another terminal, describe pod to see events
kubectl describe pod probe-demo-pod -n k8s-practice

# Look for startup probe events:
# "Startup probe succeeded"
```

---

### **Test 2: Check Readiness Status**

```bash
# Pod is READY: 1/1 when readiness probe succeeds
kubectl get pods -n k8s-practice | grep probe-demo-pod
# Shows: READY 1/1

# Get pod details
kubectl get pod probe-demo-pod -n k8s-practice -o jsonpath='{.status.conditions[*]}'
# Shows: Initialized=True, Ready=True, Scheduled=True

# Check readiness probe details
kubectl get pod probe-demo-pod -n k8s-practice -o yaml | grep -A20 "readinessProbe:"
```

---

### **Test 3: Monitor Liveness Probe**

```bash
# Check liveness probe status over time
watch -n 2 kubectl get pod probe-demo-pod -n k8s-practice

# Watch for RESTARTS count to change (only if liveness fails)
# In this demo: should stay at 0 restarts (healthy)
```

---

### **Test 4: Check Probe Logs**

```bash
# View logs from probes (request logs from nginx)
kubectl logs probe-demo-pod -n k8s-practice

# Should show HTTP GET requests from probes:
# 127.0.0.1 - - [date] "GET / HTTP/1.1" 200 0 "..."
```

---

### **Test 5: Simulate Failure - HTTP Endpoint Down**

```bash
# Exec into pod
kubectl exec -it probe-demo-pod -n k8s-practice -- sh

# Inside pod, stop nginx (simulate failure)
kill $(pidof nginx) &

# Watch what happens
# Exit container and check pod status
exit

# Watch pod status
watch -n 2 kubectl get pods -n k8s-practice | grep probe-demo-pod

# You should see:
# - Pod status goes to CrashLoopBackOff (probes fail)
# - RESTARTS count increases (pod keeps restarting)
# - Eventually BackOff delay increases (exponential backoff)
```

---

### **Test 6: Check Service Endpoints**

```bash
# Deployment with readiness probe
# When readiness probe fails, pod is removed from service endpoints

# Watch service endpoints
kubectl get endpoints probes-demo-service -n k8s-practice

# When pod is ready (readiness probe passes):
# Shows: 3 endpoints (all pods)

# Simulate readiness failure and watch endpoints change
# (In production: app would fail health check)

# Expected behavior:
# Ready pods = shown in endpoints
# Failed readiness = removed from endpoints
```

---

### **Test 7: Compare Probe Configurations**

```bash
# View different probe configurations
kubectl get deployment probes-deployment -n k8s-practice -o yaml | \
  grep -A15 "startupProbe:"

kubectl get deployment probes-deployment -n k8s-practice -o yaml | \
  grep -A15 "readinessProbe:"

kubectl get deployment probes-deployment -n k8s-practice -o yaml | \
  grep -A15 "livenessProbe:"

# Observe different timing:
# - Startup: Fast checks (periodSeconds: 2)
# - Readiness: Medium checks (periodSeconds: 10)
# - Liveness: Slow checks (periodSeconds: 15)
```

---

## 🔑 Key Concepts

| Config | Explanation |
|--------|-------------|
| **initialDelaySeconds** | Wait before first probe check |
| **periodSeconds** | How often to check |
| **timeoutSeconds** | Max time to wait for response |
| **failureThreshold** | Failures before taking action |
| **successThreshold** | Successes before marking healthy |

---

## 📊 Probe Configuration Examples

### **Startup Probe (Fast, Many Checks)**

```yaml
startupProbe:
  httpGet:
    path: /health
    port: 8080
  periodSeconds: 2         # Check every 2 seconds
  failureThreshold: 30     # Max 60 seconds (30 * 2) to start
```

**Use For:** Apps that take time to start (databases, Java apps)  
**Effect:** If startup fails after 60 seconds, pod is killed

---

### **Readiness Probe (Medium, Regular Checks)**

```yaml
readinessProbe:
  httpGet:
    path: /api/health
    port: 8080
  initialDelaySeconds: 5
  periodSeconds: 10        # Check every 10 seconds
  failureThreshold: 3      # Remove after 3 failures
```

**Use For:** Checking if pod can serve requests  
**Effect:** Pod removed from service if checks fail

---

### **Liveness Probe (Slow, Regular Checks)**

```yaml
livenessProbe:
  httpGet:
    path: /
    port: 80
  initialDelaySeconds: 10
  periodSeconds: 15        # Check every 15 seconds
  failureThreshold: 3      # Restart after 3 failures
```

**Use For:** Detecting unhealthy/deadlocked apps  
**Effect:** Pod restarted if checks fail

---

## 🔍 Probe Detection Methods

### **Method 1: HTTP GET (Most Common)**

```yaml
httpGet:
  path: /health
  port: 8080
  httpHeaders:
  - name: User-Agent
    value: Kubernetes-Probe
  scheme: HTTP  # Or HTTPS
```

---

### **Method 2: TCP Socket**

```yaml
tcpSocket:
  port: 3306  # Check if port is open
```

**Use For:** Databases, services that don't have HTTP endpoints

---

### **Method 3: Exec Command**

```yaml
exec:
  command:
  - /bin/sh
  - -c
  - test -f /tmp/healthy  # Check if file exists
```

**Use For:** Custom health checks, any command that exits 0 = healthy

---

## 💡 Real-World Examples

### **Slow-Starting Java App**

```yaml
startupProbe:
  httpGet:
    path: /actuator/health
    port: 8080
  failureThreshold: 30     # 60 seconds to start
  periodSeconds: 2

readinessProbe:
  httpGet:
    path: /actuator/health/ready
    port: 8080
  initialDelaySeconds: 10

livenessProbe:
  httpGet:
    path: /actuator/health/live
    port: 8080
  initialDelaySeconds: 20
```

---

### **Database Pod**

```yaml
startupProbe:
  exec:
    command: ["mysql", "-u", "root", "-e", "SELECT 1"]
  failureThreshold: 30

readinessProbe:
  exec:
    command: ["mysql", "-u", "root", "-e", "SELECT 1"]

livenessProbe:
  exec:
    command: ["mysqladmin", "ping", "-u", "root"]
  periodSeconds: 10
```

---

### **Web Server**

```yaml
readinessProbe:
  httpGet:
    path: /
    port: 80
  initialDelaySeconds: 5

livenessProbe:
  httpGet:
    path: /
    port: 80
  initialDelaySeconds: 10
  periodSeconds: 30
```

---

## ⚠️ Common Mistakes

### **❌ Don't:**
- Too short timeouts (container takes time to respond)
- Too frequent checks (waste resources)
- Wrong probe types (readiness checks for liveness)
- No probes (can't detect unhealthy pods)
- Same path for all probes (different requirements)

### **✅ Do:**
- Use startup probe for slow-starting apps
- Separate readiness and liveness endpoints
- Set reasonable thresholds
- Monitor probe failures in production
- Test probes locally before deploying

---

## 🧹 Cleanup

```bash
kubectl delete -f probes-demo.yaml -n k8s-practice
```

---

## 🎓 Learning Outcomes

After this demo:

1. ✅ Understand three probe types and purposes
2. ✅ Know startup probe for slow-starting apps
3. ✅ Know readiness probe for traffic decisions
4. ✅ Know liveness probe for restart decisions
5. ✅ Configure probes correctly for your app
6. ✅ Monitor probe behavior
7. ✅ Troubleshoot probe failures

---

## 📝 Quick Reference

```bash
# Deploy probes
kubectl apply -f probes-demo.yaml -n k8s-practice

# View pod status
kubectl get pods -n k8s-practice | grep probe

# Check probe details
kubectl describe pod probe-demo-pod -n k8s-practice | grep -A5 "probe"

# View probe events
kubectl describe pod probe-demo-pod -n k8s-practice | grep -A20 "Events:"

# Check pod readiness
kubectl get pod probe-demo-pod -n k8s-practice -o jsonpath='{.status.conditions[*]}'

# Check restart count
kubectl get pod probe-demo-pod -n k8s-practice -o jsonpath='{.status.containerStatuses[0].restartCount}'

# View logs
kubectl logs probe-demo-pod -n k8s-practice
```

---

## 🚀 Advanced: Custom Health Check Endpoint

```yaml
# Example: App health endpoint
GET /health
{
  "status": "UP",
  "database": "connected",
  "cache": "ready",
  "dependencies": "OK"
}

# Readiness check: All components ready
GET /health/ready
{
  "status": "UP"
}

# Liveness check: App is responsive
GET /health/live
{
  "status": "UP"
}
```

---

**✓ Probes help Kubernetes automatically manage pod health and reliability!**
