# Kubernetes Deployment - Rolling Updates Demo

Real-world example: Update app version from nginx:1.19 to nginx:1.20 WITHOUT downtime!

## 📋 Overview

- **3 Replicas** of nginx running
- **Start with nginx:1.19-alpine**
- **Update to nginx:1.20-alpine** (zero downtime rolling update)
- **Self-healing** + Rolling Updates (why Deployment > ReplicaSet)
- **File:** `deployment-demo.yaml`

## 🚀 Deploy

```bash
kubectl apply -f deployment-demo.yaml
kubectl get deployment nginx-deployment
kubectl get pods -l app=nginx-deploy
kubectl get replicaset
```

## Expected Initial Output

```bash
# Deployment
kubectl get deployment
# NAME                READY   UP-TO-DATE   AVAILABLE   AGE
# nginx-deployment    3/3     3            3           10s

# ReplicaSet (created by Deployment)
kubectl get replicaset
# NAME                              DESIRED   CURRENT   READY   AGE
# nginx-deployment-5f7b8c9d2e       3         3         3       10s

# Pods
kubectl get pods -l app=nginx-deploy
# NAME                                  READY   STATUS    AGE
# nginx-deployment-5f7b8c9d2e-xxxxx    1/1     Running   10s
# nginx-deployment-5f7b8c9d2e-yyyyy    1/1     Running   10s
# nginx-deployment-5f7b8c9d2e-zzzzz    1/1     Running   10s
```

---

## 🧪 Testing: Rolling Update (Zero Downtime)

### **Test 1: Verify Initial Version**

```bash
# Check current image
kubectl get deployment nginx-deployment -o yaml | grep image

# Should show: nginx:1.19-alpine
```

### **Test 2: Watch Rolling Update in Real-Time (BEST TEST)**

**Terminal 1: Watch pods being updated**
```bash
kubectl get pods -l app=nginx-deploy --watch
```

**Terminal 2: Perform the update**
```bash
kubectl set image deployment/nginx-deployment nginx=nginx:1.20-alpine --record
```

**Terminal 1 Output (Real-time update):**
```
NAME                                  READY   STATUS        RESTARTS   AGE
nginx-deployment-5f7b8c9d2e-xxxxx    1/1     Running       0          1m
nginx-deployment-5f7b8c9d2e-yyyyy    1/1     Running       0          1m
nginx-deployment-5f7b8c9d2e-zzzzz    1/1     Running       0          1m

↓ Update starts (new ReplicaSet created)

nginx-deployment-7a9c1b2d3e-aaaaa    0/1     Pending       0          0s  ← NEW pod (v1.20)
nginx-deployment-7a9c1b2d3e-aaaaa    0/1     ContainerCreating  0    1s
nginx-deployment-7a9c1b2d3e-aaaaa    1/1     Running        0    3s

↓ Step 1 done: Old pod terminates

nginx-deployment-5f7b8c9d2e-xxxxx    1/1     Terminating    0    2m
nginx-deployment-5f7b8c9d2e-xxxxx    0/1     Terminating    0    2m
nginx-deployment-5f7b8c9d2e-xxxxx    0/1     Terminated     0    2m

↓ Step 2: Another new pod created

nginx-deployment-7a9c1b2d3e-bbbbb    0/1     Pending        0    0s  ← NEW pod (v1.20)
nginx-deployment-7a9c1b2d3e-bbbbb    1/1     Running        0    3s

↓ Another old pod terminates

nginx-deployment-5f7b8c9d2e-yyyyy    1/1     Terminating    0    2m
nginx-deployment-5f7b8c9d2e-yyyyy    0/1     Terminated     0    2m

↓ Step 3: Final new pod created

nginx-deployment-7a9c1b2d3e-ccccc    1/1     Running        0    3s

↓ Final old pod terminates

nginx-deployment-5f7b8c9d2e-zzzzz    0/1     Terminated     0    2m

RESULT: Service ALWAYS has 3 running pods! ✓ ZERO DOWNTIME! ✓
```

---

### **Test 3: Verify Update Completed**

```bash
# Check new image
kubectl get deployment nginx-deployment -o yaml | grep image
# Should show: nginx:1.20-alpine

# Check ReplicaSets
kubectl get replicaset
# NAME                              DESIRED   CURRENT
# nginx-deployment-5f7b8c9d2e       0         0    ← Old RS (v1.19) - no pods
# nginx-deployment-7a9c1b2d3e       3         3    ← New RS (v1.20) - has pods

# Check pods
kubectl get pods
# All pods show nginx-deployment-7a9c1b2d3e (new RS)
```

---

### **Test 4: Rollback (Undo Update)**

```bash
# Rollback to previous version
kubectl rollout undo deployment/nginx-deployment

# Watch pods rollback
kubectl get pods -l app=nginx-deploy --watch

# Verify back to v1.19
kubectl get deployment nginx-deployment -o yaml | grep image
# Should show: nginx:1.19-alpine
```

---

### **Test 5: View Rollout History**

```bash
# See all versions deployed
kubectl rollout history deployment/nginx-deployment

# Output:
# REVISION  CHANGE-CAUSE
# 1         <none>
# 2         kubectl set image deployment/nginx-deployment nginx=nginx:1.20-alpine --record=true

# Rollback to specific revision
kubectl rollout undo deployment/nginx-deployment --to-revision=1
```

---

### **Test 6: Service Availability During Update**

**Terminal 1: Continuously ping service**
```bash
while true; do curl -s http://nginx-deploy-service | head -1; sleep 1; done
```

**Terminal 2: Perform update**
```bash
kubectl set image deployment/nginx-deployment nginx=nginx:1.20-alpine --record
```

**Terminal 1 Output:**
```
<!DOCTYPE html>
<!DOCTYPE html>
<!DOCTYPE html>
<!DOCTYPE html>   ← NEVER breaks!
<!DOCTYPE html>
<!DOCTYPE html>   ← Service always responds!
```

**Comparison with ReplicaSet would show:**
```
ERROR: Connection refused
ERROR: Connection refused    ← Downtime during update!
ERROR: Connection refused
```

---

## 🔄 Complete Workflow Script

```bash
#!/bin/bash

echo "=== Deployment Rolling Update Demo ==="

echo -e "\n1. Deploy initial version (nginx:1.19)"
kubectl apply -f deployment-demo.yaml
sleep 3

echo -e "\n2. Check initial state"
kubectl get deployment nginx-deployment
kubectl get replicaset
kubectl get pods -l app=nginx-deploy

echo -e "\n3. Watch pods in real-time (press Ctrl+C after update)"
kubectl get pods -l app=nginx-deploy --watch &
WATCH_PID=$!

echo -e "\n4. Starting rolling update in 3 seconds..."
sleep 3
echo "Updating to nginx:1.20..."
kubectl set image deployment/nginx-deployment nginx=nginx:1.20-alpine --record

sleep 15
kill $WATCH_PID 2>/dev/null

echo -e "\n5. Verify update completed"
kubectl get deployment nginx-deployment
kubectl get replicaset
kubectl get pods -l app=nginx-deploy

echo -e "\n6. Check rollout history"
kubectl rollout history deployment/nginx-deployment

echo -e "\n7. Rollback to previous version"
read -p "Press enter to rollback..."
kubectl rollout undo deployment/nginx-deployment

echo -e "\n8. Verify rollback"
kubectl get pods -l app=nginx-deploy
kubectl get deployment nginx-deployment -o yaml | grep image

echo -e "\n✓ Rolling update demo complete!"
```

---

## ✅ Success Indicators

```bash
# Initial deployment
kubectl get deployment
# READY: 3/3, UP-TO-DATE: 3

# After update
kubectl get replicaset
# Old RS: DESIRED=0, CURRENT=0, READY=0
# New RS: DESIRED=3, CURRENT=3, READY=3

# Rollout history exists
kubectl rollout history deployment/nginx-deployment
# Shows multiple revisions

# Can rollback
kubectl rollout undo deployment/nginx-deployment
# Returns to previous version
```

---

## 🎯 Key Differences: Deployment vs ReplicaSet

### **ReplicaSet Update (FAILS - Why We DON'T Use It for Updates)**

```bash
# ReplicaSet running nginx:1.19 (3 pods)
Pod 1 (nginx:1.19) ✓
Pod 2 (nginx:1.19) ✓
Pod 3 (nginx:1.19) ✓

# You try to update image to nginx:1.20
kubectl set image replicaset/nginx-replicaset nginx=nginx:1.20

# What happens:
STEP 1: ReplicaSet template is updated to nginx:1.20
STEP 2: ✗ BUT OLD PODS STILL RUNNING WITH v1.19!

RESULT:
Pod 1 (nginx:1.19) ✓ (OLD IMAGE - NO UPDATE!)
Pod 2 (nginx:1.19) ✓ (OLD IMAGE - NO UPDATE!)
Pod 3 (nginx:1.19) ✓ (OLD IMAGE - NO UPDATE!)
↓
UPDATE HAS NO EFFECT! Service still running old version! ✗✗✗

TO FORCE UPDATE, YOU MUST MANUALLY DELETE ALL PODS:
kubectl delete pods -l app=nginx-rs

THEN:
Pod 1 (TERMINATED) ✗
Pod 2 (TERMINATED) ✗
Pod 3 (TERMINATED) ✗
↓
ALL PODS DOWN IMMEDIATELY! ✗✗✗ DOWNTIME 5-10 SECONDS! ✗✗✗

ReplicaSet recreates them with v1.20:
Pod 1 (nginx:1.20) ✓
Pod 2 (nginx:1.20) ✓
Pod 3 (nginx:1.20) ✓

PROBLEMS:
✗ ReplicaSet doesn't auto-recreate pods when template changes
✗ Manual pod deletion required to force update
✗ Deleting all pods at once = SERVICE DOWN 5-10 seconds
✗ Customers see: ERROR, timeout, connection refused!
✗ NOT suitable for production updates!
```

---

### **Deployment Update (AUTOMATIC - The Right Way)**

```bash
# Deployment running nginx:1.19 (3 pods)
Pod 1 (nginx:1.19) ✓
Pod 2 (nginx:1.19) ✓
Pod 3 (nginx:1.19) ✓
Service AVAILABLE ✓

# You update image to nginx:1.20
kubectl set image deployment/nginx-deployment nginx=nginx:1.20

# What happens (Deployment handles rolling update AUTOMATICALLY):

STEP 1: New ReplicaSet created with nginx:1.20, creates 1 new pod
Pod 1 (nginx:1.20) ✓ (NEW)
Pod 2 (nginx:1.19) ✓
Pod 3 (nginx:1.19) ✓
↓ Service has 3 running pods ✓ STILL AVAILABLE ✓

STEP 2: Old pod terminates, 1 more new pod created
Pod 1 (nginx:1.20) ✓
Pod 2 (nginx:1.20) ✓ (NEW)
Pod 3 (nginx:1.19) ✓
↓ Service has 3 running pods ✓ STILL AVAILABLE ✓

STEP 3: Last old pod terminates, final new pod created
Pod 1 (nginx:1.20) ✓
Pod 2 (nginx:1.20) ✓
Pod 3 (nginx:1.20) ✓ (NEW)
↓ Service has 3 running pods ✓ STILL AVAILABLE ✓

RESULT:
✓ Service ALWAYS available with 3 running pods
✓ NO DOWNTIME
✓ Smooth gradual update (one pod at a time)
✓ No manual work needed
✓ Customers see zero errors
✓ This is production-grade!
```

---

### **Side-by-Side Comparison During Update**

| Time | ReplicaSet | Deployment |
|------|-----------|-----------|
| T=0s | Pod1 (v1.19) ✓ Pod2 (v1.19) ✓ Pod3 (v1.19) ✓ | Pod1 (v1.19) ✓ Pod2 (v1.19) ✓ Pod3 (v1.19) ✓ |
| T=1s | OLD PODS STILL v1.19 (update failed!) | NewPod (v1.20) ✓ Pod2 (v1.19) ✓ Pod3 (v1.19) ✓ |
| T=2s | Manual delete needed! | Pod1 (v1.20) ✓ Pod2 (v1.19) ✓ Pod3 (v1.19) ✓ |
| T=3s | Pods deleting... **SERVICE DOWN!** ✗ | NewPod (v1.20) ✓ Pod2 (v1.19) ✓ Pod3 (v1.19) ✓ |
| T=4s | **SERVICE DOWN!** ✗ | Pod1 (v1.20) ✓ NewPod (v1.20) ✓ Pod3 (v1.19) ✓ |
| T=5s | **SERVICE DOWN!** ✗ | Pod1 (v1.20) ✓ Pod2 (v1.20) ✓ Pod3 (v1.19) ✓ |
| T=6s | Pods starting... | NewPod (v1.20) ✓ Pod2 (v1.20) ✓ Pod3 (v1.19) ✓ |
| T=7s | Pods up! ✓ | Pod1 (v1.20) ✓ Pod2 (v1.20) ✓ NewPod (v1.20) ✓ |
| T=10s | Pod1 (v1.20) ✓ Pod2 (v1.20) ✓ Pod3 (v1.20) ✓ ✓ SERVICE UP | Pod1 (v1.20) ✓ Pod2 (v1.20) ✓ Pod3 (v1.20) ✓ ✓ SERVICE UP |

**ReplicaSet:** 5-10 seconds of downtime (if you manually delete pods) 😞  
**Deployment:** Zero seconds of downtime 🎉

---

### **Why Deployment is Essential**

1. **Auto-Updates Running Pods** - When you update image, Deployment automatically recreates pods (ReplicaSet requires manual deletion!)
2. **Zero-Downtime Rolling Updates** - Service always available during updates (pods replaced one-at-a-time)
3. **Automatic Rolling Strategy** - No manual work needed (Deployment handles it)
4. **Revision History** - Track all deployed versions
5. **Rollback Capability** - Quick rollback to previous version if issues
6. **Production-Grade** - Used by 99% of production Kubernetes clusters
7. **Self-Healing** - Inherits ReplicaSet's automatic pod recovery

**The Critical Answer: Why Deployment is MANDATORY**

```
ReplicaSet Limitations:
✗ kubectl set image replicaset/... updates template but old pods don't auto-recreate!
✗ Manual pod deletion required: kubectl delete pods -l app=...
✗ When you delete all pods at once = SERVICE DOWN 5-10 seconds
✗ Not suitable for production updates

Deployment Advantages:
✓ kubectl set image deployment/... automatically handles everything
✓ Updates template AND recreates pods gradually (one at a time)
✓ Service ALWAYS available = zero downtime
✓ No manual work needed
✓ Production-ready

CONCLUSION:
Deployment = ReplicaSet (pod management + self-healing)
            + Intelligent rolling updates (auto-recreate pods one-at-a-time)
            + Zero-downtime updates (why production uses Deployment!)
```

This is why you see Deployment everywhere in production and almost never see ReplicaSet used directly!

---

## 📊 Deployment Strategy Configuration

In deployment-demo.yaml:
```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxSurge: 1        # Max extra pods during update (1 extra = 4 pods total)
    maxUnavailable: 0  # Never reduce below replicas (zero downtime)
```

**Other strategies:**
```yaml
# Quick update (accepts some downtime)
rollingUpdate:
  maxSurge: 1
  maxUnavailable: 1

# Recreate (all at once - DOWNTIME)
strategy:
  type: Recreate
```

---

## 🔑 Key Concepts

| Concept | Value |
|---------|-------|
| **Initial Version** | nginx:1.19-alpine |
| **Update To** | nginx:1.20-alpine |
| **Replicas** | 3 |
| **Update Strategy** | RollingUpdate |
| **Downtime** | Zero (maxUnavailable: 0) |
| **Rollback** | Yes (revision history) |

---

## 🧹 Cleanup

```bash
kubectl delete -f deployment-demo.yaml
```

---

## 🎓 Learning Outcomes

After this demo:

1. ✅ **Understand why ReplicaSet fails for updates** (template changes but pods don't auto-recreate)
2. ✅ **Understand why Deployment is essential** (automatic rolling updates + zero downtime)
3. ✅ See rolling updates in action (zero downtime vs downtime comparison)
4. ✅ Learn revision history management
5. ✅ Practice rollback procedures
6. ✅ Understand production-grade deployment strategies

---

## 🚀 Why Deployments Matter

- ✓ **Zero downtime updates** - Critical for production
- ✓ **Rollback capability** - Safe version management
- ✓ **Version history** - Track what changed
- ✓ **Gradual rollout** - Control update speed
- ✓ **99.99% availability** - Never break service

---

**This is the #1 reason why Deployments are used in production!** 🚀
