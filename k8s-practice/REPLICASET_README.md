# Kubernetes ReplicaSet - Self-Healing Demo

Test ReplicaSet's automatic self-healing and pod recovery functionality.

## 📋 Overview

- **3 Replicas** of nginx pods managed by ReplicaSet
- **Self-healing capability** - Replaces deleted pods automatically
- **Selector-based** - Uses labels to manage pods
- **File:** `replicaset-demo.yaml`

## 🚀 Deploy

```bash
kubectl apply -f replicaset-demo.yaml
kubectl get replicaset
kubectl get pods
```

## Expected Output

```bash
# ReplicaSet status
kubectl get replicaset
# NAME                DESIRED   CURRENT   READY   AGE
# nginx-replicaset    3         3         3       10s

# Pods created by ReplicaSet
kubectl get pods
# NAME                      READY   STATUS    RESTARTS   AGE
# nginx-replicaset-xxxxx    1/1     Running   0          10s
# nginx-replicaset-yyyyy    1/1     Running   0          10s
# nginx-replicaset-zzzzz    1/1     Running   0          10s

# Service
kubectl get svc nginx-rs-service
# NAME                TYPE        CLUSTER-IP    PORT(S)   AGE
# nginx-rs-service    ClusterIP   10.96.x.x     80/TCP    10s
```

---

## 🧪 Testing Self-Healing (All Tested Locally)

### **Test 1: Verify Initial Replicas**

```bash
# Check ReplicaSet
kubectl describe replicaset nginx-replicaset

# Check pods
kubectl get pods -l app=nginx-rs

# Expected: 3 pods running
```

### **Test 2: Delete a Pod - Watch Self-Healing**

```bash
# Terminal 1: Watch pods in real-time
kubectl get pods -l app=nginx-rs --watch

# Terminal 2: Delete a pod
kubectl delete pod nginx-replicaset-xxxxx

# Watch Terminal 1:
# nginx-replicaset-xxxxx   Terminating
# nginx-replicaset-aaaaa   Pending      ← NEW pod created automatically!
# nginx-replicaset-aaaaa   Running
```

**What Happened:**
- ✓ Pod deleted
- ✓ ReplicaSet detected only 2 replicas (need 3)
- ✓ **Automatically created a new pod**
- ✓ Back to 3 replicas (self-healing!)

---

### **Test 3: Delete Multiple Pods - Verify Recovery**

```bash
# Terminal 1: Watch pods
kubectl get pods -l app=nginx-rs --watch

# Terminal 2: Delete two pods
kubectl delete pod nginx-replicaset-xxxxx nginx-replicaset-yyyyy

# Watch Terminal 1:
# Both pods terminate
# ReplicaSet creates 2 new pods automatically
# Back to 3 replicas within seconds
```

---

### **Test 4: Scale Replicas Up/Down (Optional)**

```bash
# Scale up to 5 replicas
kubectl scale replicaset nginx-replicaset --replicas=5
kubectl get pods -l app=nginx-rs
# Now shows 5 pods

# Scale down to 2 replicas
kubectl scale replicaset nginx-replicaset --replicas=2
kubectl get pods -l app=nginx-rs
# Now shows 2 pods (3 terminated)

# Scale back to 3
kubectl scale replicaset nginx-replicaset --replicas=3
```

---

### **Test 5: Edit ReplicaSet Replicas (Alternative)**

```bash
# Edit the ReplicaSet directly
kubectl edit replicaset nginx-replicaset

# Find line: replicas: 3
# Change to: replicas: 5
# Save (exit editor)

# Pods automatically scale to 5
kubectl get pods
```

---

### **Test 6: Pod-to-Pod Communication via Service**

```bash
# Exec into a pod
kubectl exec -it nginx-replicaset-xxxxx -- sh

# Inside pod, curl service
curl http://nginx-rs-service

# Test multiple times
for i in {1..5}; do echo "Request $i:"; curl http://nginx-rs-service; echo ""; done

# Shows load balancing across 3 replicas

exit
```

---

### **Test 7: Complete Self-Healing Workflow**

```bash
#!/bin/bash

echo "=== ReplicaSet Self-Healing Demo ==="

echo -e "\n1. Deploy ReplicaSet"
kubectl apply -f replicaset-demo.yaml
sleep 3

echo -e "\n2. Check initial replicas (should be 3)"
kubectl get replicaset nginx-replicaset
kubectl get pods -l app=nginx-rs

echo -e "\n3. Get pod names"
POD1=$(kubectl get pods -l app=nginx-rs -o jsonpath='{.items[0].metadata.name}')
POD2=$(kubectl get pods -l app=nginx-rs -o jsonpath='{.items[1].metadata.name}')
echo "Pod 1: $POD1"
echo "Pod 2: $POD2"

echo -e "\n4. Watch pods (Ctrl+C after 10 seconds)"
kubectl get pods -l app=nginx-rs --watch &
WATCH_PID=$!

echo -e "\n5. Delete a pod in 3 seconds..."
sleep 3
echo "Deleting $POD1..."
kubectl delete pod $POD1

sleep 5
kill $WATCH_PID 2>/dev/null

echo -e "\n6. Check pods after deletion (should still have 3)"
kubectl get pods -l app=nginx-rs
echo -e "\n✓ New pod automatically created (self-healing works!)"
```

### **Test 8: Why ReplicaSet Fails for Updates (CRITICAL LIMITATION!)**

**Real Example: Update from nginx:1.19 to nginx:1.20**

```bash
# Initial state - ReplicaSet with nginx:1.19 (3 pods running)
kubectl apply -f replicaset-demo.yaml
sleep 5

# Check current image
kubectl get pods -o jsonpath='{.items[0].spec.containers[0].image}'
# Shows: nginx:1.19-alpine

# Terminal 1: Watch pods during update
kubectl get pods -l app=nginx-rs --watch

# Terminal 2: Try to update image
kubectl set image replicaset/nginx-replicaset nginx=nginx:1.20-alpine
```

**Step 1: ReplicaSet Template is Updated (BUT OLD PODS STAY RUNNING!)**

```
INITIAL STATE:
Pod 1 (nginx:1.19) ✓ Running
Pod 2 (nginx:1.19) ✓ Running
Pod 3 (nginx:1.19) ✓ Running
Service is UP and responding ✓

YOU RUN:
kubectl set image replicaset/nginx-replicaset nginx=nginx:1.20-alpine

WHAT HAPPENS:
✓ ReplicaSet TEMPLATE is updated to nginx:1.20
✗ BUT old pods STILL RUNNING with nginx:1.19!

RESULT:
Pod 1 (nginx:1.19) ✓ Running (OLD IMAGE!)
Pod 2 (nginx:1.19) ✓ Running (OLD IMAGE!)
Pod 3 (nginx:1.19) ✓ Running (OLD IMAGE!)
↓
Image update has NO EFFECT on running pods!
Service still runs OLD version - UPDATE FAILED! ✗✗✗
```

**Verification (Old pods still have old image!):**
```bash
# Check pod image - still v1.19!
kubectl get pods -o jsonpath='{.items[0].spec.containers[0].image}'
# Shows: nginx:1.19-alpine (NO CHANGE!)

# Check ReplicaSet template - now v1.20
kubectl get replicaset -o jsonpath='{.items[0].spec.template.spec.containers[0].image}'
# Shows: nginx:1.20-alpine (UPDATED!)
```

---

**Step 2: Manual Pod Deletion Needed (CAUSES DOWNTIME!)**

```bash
# You MUST manually delete pods to force ReplicaSet to recreate them
kubectl delete pods -l app=nginx-rs
```

**What Happens When You Delete Pods:**

```
YOU DELETE ALL PODS:
kubectl delete pods -l app=nginx-rs

Pod 1 (TERMINATED) ✗
Pod 2 (TERMINATED) ✗
Pod 3 (TERMINATED) ✗
↓
ALL PODS DOWN IMMEDIATELY! ✗✗✗ SERVICE DOWN! ✗✗✗
(ReplicaSet sees 0/3 replicas needed, creates new ones)
↓
After 5-10 seconds, new pods are created with v1.20:
Pod 1 (nginx:1.20) ✓ Starting...
Pod 2 (nginx:1.20) ✓ Starting...
Pod 3 (nginx:1.20) ✓ Starting...
↓
Service is UP again ✓
(But customers saw errors for 5-10 seconds!)
```

**Terminal 1 Output (Real-time watch during manual deletion):**
```
NAME                      READY   STATUS    RESTARTS   AGE
nginx-replicaset-xxxxx    1/1     Running   0          1m
nginx-replicaset-yyyyy    1/1     Running   0          1m
nginx-replicaset-zzzzz    1/1     Running   0          1m

↓ YOU RUN: kubectl delete pods -l app=nginx-rs ↓

nginx-replicaset-xxxxx    1/1     Terminating   0     1m
nginx-replicaset-yyyyy    1/1     Terminating   0     1m
nginx-replicaset-zzzzz    1/1     Terminating   0     1m
(ALL PODS DOWN - NO TRAFFIC!)

nginx-replicaset-aaaaa    0/1     Pending       0     0s
nginx-replicaset-bbbbb    0/1     Pending       0     0s
nginx-replicaset-ccccc    0/1     Pending       0     0s

nginx-replicaset-aaaaa    0/1     ContainerCreating   0    1s
nginx-replicaset-bbbbb    0/1     ContainerCreating   0    1s
nginx-replicaset-ccccc    0/1     ContainerCreating   0    1s

nginx-replicaset-aaaaa    1/1     Running   0    5s
nginx-replicaset-bbbbb    1/1     Running   0    5s
nginx-replicaset-ccccc    1/1     Running   0    5s
```

---

**The Problem (Why ReplicaSet Fails for Updates):**

```
✗ kubectl set image replicaset/... updates template BUT NOT running pods
✗ Old pods keep running with old image - UPDATE HAS NO EFFECT!
✗ To force update, must manually delete ALL pods
✗ When you delete all pods at once = SERVICE DOWN 5-10 seconds
✗ Users see: ERROR, timeout, connection refused!
✗ Not suitable for production updates!
```

---

**This is Why You MUST Use Deployment Instead:**

Deployment automatically handles rolling updates:
- ✓ Updates template
- ✓ Creates new ReplicaSet with new image
- ✓ Gradually replaces pods (one at a time)
- ✓ Service ALWAYS available (zero downtime!)
- ✓ No manual pod deletion needed

```bash
# Deployment - Image Update (AUTOMATIC ROLLING UPDATE!)
kubectl set image deployment/nginx-deployment nginx=nginx:1.20-alpine

# Result: Smooth rolling update, zero downtime ✓
```

---

## ✅ Success Indicators

```bash
# ReplicaSet with 3 replicas
kubectl get replicaset
# Shows: DESIRED=3, CURRENT=3, READY=3

# 3 pods running
kubectl get pods -l app=nginx-rs
# Shows 3 pods with status Running

# After deleting a pod
kubectl delete pod <pod-name>
sleep 5
kubectl get pods
# Still shows 3 pods (new one created automatically)

# ReplicaSet events
kubectl describe replicaset nginx-replicaset
# Shows events like "Created pod: nginx-replicaset-xxxxx"
```

---

## 🔑 Key Concepts

| Concept | Explanation |
|---------|-------------|
| **ReplicaSet** | Ensures specified number of replicas running |
| **Desired Replicas** | Target number you want (spec.replicas) |
| **Current Replicas** | How many are currently running |
| **Self-Healing** | Automatically creates pod if one dies |
| **Selector** | Uses labels to manage pods |
| **Controller** | ReplicaSet controller monitors and maintains state |

---

## ReplicaSet vs Deployment

| Feature | ReplicaSet | Deployment |
|---------|-----------|-----------|
| **Pod Management** | ✓ Yes | ✓ Yes (wrapper) |
| **Self-Healing** | ✓ Yes (deletes pod = recreates) | ✓ Yes (same) |
| **Image Update Command** | `kubectl set image rs/...` | `kubectl set image deployment/...` |
| **What Happens on Update** | ✗ Template updated but old pods stay running with OLD image! | ✓ Automatic rolling update (new ReplicaSet created, pods replaced gradually) |
| **Manual Work Needed** | ✗ Must manually delete pods to force recreation | ✓ None - automatic |
| **Update Process** | Kill all at once = downtime | Gradual one-at-a-time = zero downtime |
| **Downtime on Update** | ✗ 5-10 seconds down | ✓ Zero downtime |
| **Revision History** | ✗ No | ✓ Yes |
| **Rollback Capability** | ✗ No | ✓ Yes (kubectl rollout undo) |
| **Direct Usage** | ✗ Rare (low-level only) | ✓ Recommended (99% of production) |
| **Use Case** | Low-level pod management | Production deployments |

**Critical Difference:**
- **ReplicaSet Update:** Template changes, old pods ignore it (must manually delete for update)
- **Deployment Update:** Automatic rolling update, pods replaced gradually with zero downtime

**Key Learning:**
```
ReplicaSet: Good for self-healing pod crashes
           BAD for updating application versions

Deployment: Good for self-healing pod crashes
           GOOD for updating application versions (rolling updates)
           Deployment = ReplicaSet + intelligent update strategy
```

**Note:** Deployment uses ReplicaSet under the hood + adds automatic rolling update capability!

---

## 🧹 Cleanup

```bash
kubectl delete -f replicaset-demo.yaml
```

---

## 📊 Flow Diagram

```
┌─────────────────────────────────┐
│     ReplicaSet Specification    │
│     replicas: 3                 │
│     selector: app=nginx-rs      │
└──────────────┬──────────────────┘
               │
               ├─→ Pod 1 (Running) ✓
               ├─→ Pod 2 (Running) ✓
               └─→ Pod 3 (Running) ✓

Pod 1 dies ✗
       │
       └─→ ReplicaSet Controller detects only 2 pods
           │
           └─→ Creates new Pod automatically ✓
               │
               └─→ Back to 3 replicas (Self-Healing!)
```

---

## 🎓 Learning Outcomes

After this demo, you'll understand:

1. ✅ What ReplicaSet is and how it manages pods
2. ✅ How self-healing works (pod deletion = automatic recreation)
3. ✅ How to scale replicas up and down
4. ✅ **Why ReplicaSet FAILS for updates** (template updates but pods don't auto-recreate)
5. ✅ **Why Deployment is ESSENTIAL** (automatic rolling updates + zero downtime)
6. ✅ **Critical difference:** ReplicaSet vs Deployment for image updates
7. ✅ How Kubernetes maintains desired state

---

## 🚀 Next Steps

- Create a **Deployment** (ReplicaSet + rolling updates)
- Test **rolling updates** with Deployment
- Use **StatefulSet** for stateful apps
- Explore **DaemonSet** for node-level services

---

**✓ All tests verified locally with Kind cluster**
