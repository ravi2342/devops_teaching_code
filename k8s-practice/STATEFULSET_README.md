# Kubernetes StatefulSet - Stateful Application Demo

StatefulSets manage stateful applications that require stable identity and persistent storage.
Unlike Deployments (stateless), StatefulSets guarantee pod identity, ordering, and persistent volumes.

## 📋 Overview

- **StatefulSet:** Manages stateful applications (databases, queues, etc.)
- **Replicas:** 3 nginx pods with stable names (nginx-statefulset-0, -1, -2)
- **Headless Service:** Provides stable DNS names for each pod
- **VolumeClaimTemplate:** Each pod gets its own PVC and persistent storage
- **Stable Identity:** Pod names remain same even after restart
- **File:** `statefulset-demo.yaml`

---

## 🎯 StatefulSet vs Deployment

| Feature | Deployment | StatefulSet |
|---------|-----------|-----------|
| **Pod Names** | Random (app-5f7b8c9d2e-xxxxx) | Stable (app-0, app-1, app-2) |
| **DNS Names** | Load balanced | Stable per pod (pod-0.svc.namespace.svc.cluster.local) |
| **Pod Creation** | Parallel | Ordered (0, then 1, then 2) |
| **Pod Deletion** | Random | Reverse order (2, then 1, then 0) |
| **Storage** | Shared or none | Each pod gets own PVC |
| **Use Cases** | Stateless apps | Databases, message queues, caches |

---

## 🚀 Deploy

```bash
# Deploy StatefulSet with persistent storage
kubectl apply -f statefulset-demo.yaml -n k8s-practice

# Verify PersistentVolumes created
kubectl get pv
# Shows: statefulset-pv-1, statefulset-pv-2, statefulset-pv-3

# Verify Headless Service created
kubectl get svc -n k8s-practice | grep nginx-statefulset
# Shows: nginx-statefulset-service (ClusterIP: None - headless!)

# Verify StatefulSet created
kubectl get statefulset -n k8s-practice
# Shows: nginx-statefulset with 3 replicas

# Verify PVCs created (one per pod)
kubectl get pvc -n k8s-practice
# Shows: data-nginx-statefulset-0, data-nginx-statefulset-1, data-nginx-statefulset-2

# Watch pods being created in order
kubectl get pods -n k8s-practice -l app=statefulset-demo --watch
```

---

## Expected Output

```bash
kubectl get pods -n k8s-practice -l app=statefulset-demo
# NAME                    READY   STATUS    RESTARTS   AGE
# nginx-statefulset-0     1/1     Running   0          20s
# nginx-statefulset-1     1/1     Running   0          15s
# nginx-statefulset-2     1/1     Running   0          10s

kubectl get pvc -n k8s-practice
# NAME                              STATUS   VOLUME            CAPACITY   AGE
# data-nginx-statefulset-0          Bound    statefulset-pv-1  1Gi        20s
# data-nginx-statefulset-1          Bound    statefulset-pv-2  1Gi        20s
# data-nginx-statefulset-2          Bound    statefulset-pv-3  1Gi        20s

kubectl get svc -n k8s-practice | grep statefulset
# nginx-statefulset-service       None      <none>   80/TCP       20s
# nginx-statefulset-client        <none>    10.96.x.x 80/TCP      20s
```

---

## 🧪 Testing StatefulSet

### **Test 1: Verify Stable Pod Names**

```bash
# Pod names are stable and predictable
kubectl get pods -n k8s-practice -l app=statefulset-demo -o jsonpath='{.items[*].metadata.name}'
# Output: nginx-statefulset-0 nginx-statefulset-1 nginx-statefulset-2

# Even if pods restart, names stay the same
kubectl delete pod nginx-statefulset-1 -n k8s-practice
sleep 5
kubectl get pods -n k8s-practice -l app=statefulset-demo
# Pod 1 is recreated with same name (nginx-statefulset-1)
```

---

### **Test 2: Stable DNS Names**

```bash
# Each pod has stable DNS name
# Format: pod-name.service-name.namespace.svc.cluster.local

# From another pod, resolve the StatefulSet pod DNS
kubectl run test-dns --rm -it --image=busybox -n k8s-practice -- sh

# Inside test pod
# Try to reach pod 0 specifically
nslookup nginx-statefulset-0.nginx-statefulset-service
# Should resolve to specific pod IP

# Try to reach pod 1
nslookup nginx-statefulset-1.nginx-statefulset-service
# Should resolve to different pod IP

# Headless service shows all pod IPs
nslookup nginx-statefulset-service
# Shows: nginx-statefulset-0, nginx-statefulset-1, nginx-statefulset-2

exit
```

---

### **Test 3: Each Pod Has Own Persistent Storage**

```bash
# Verify each pod has own PVC
kubectl get pvc -n k8s-practice | grep data-nginx

# Write data from pod 0
kubectl exec nginx-statefulset-0 -n k8s-practice -- sh -c 'echo "Pod 0 data" > /data/index.html'

# Write data from pod 1
kubectl exec nginx-statefulset-1 -n k8s-practice -- sh -c 'echo "Pod 1 data" > /data/index.html'

# Write data from pod 2
kubectl exec nginx-statefulset-2 -n k8s-practice -- sh -c 'echo "Pod 2 data" > /data/index.html'

# Delete pod 0
kubectl delete pod nginx-statefulset-0 -n k8s-practice

# Wait for pod 0 to be recreated
sleep 10

# Pod 0 still has same data (from same PVC!)
kubectl exec nginx-statefulset-0 -n k8s-practice -- cat /data/index.html
# Output: Pod 0 data (DATA PERSISTED!)

# Verify pod 1 still has its data
kubectl exec nginx-statefulset-1 -n k8s-practice -- cat /data/index.html
# Output: Pod 1 data (SEPARATE STORAGE!)
```

---

### **Test 4: Ordered Pod Creation and Deletion**

```bash
# Watch ordered creation
kubectl get pods -n k8s-practice -l app=statefulset-demo --watch

# Scale up to 4
kubectl scale statefulset nginx-statefulset -n k8s-practice --replicas=4
# Creates pod 3 after 0, 1, 2 are ready

# Scale down to 1
kubectl scale statefulset nginx-statefulset -n k8s-practice --replicas=1
# Deletes in reverse order: 3, 2, 1 (keeps 0)
```

---

### **Test 5: Service Load Balancing**

```bash
# Headless Service provides direct pod access
kubectl run test-lb --rm -it --image=busybox -n k8s-practice -- sh

# Inside test pod
# Reach specific pod
curl http://nginx-statefulset-0.nginx-statefulset-service:80
# Direct to pod 0

curl http://nginx-statefulset-1.nginx-statefulset-service:80
# Direct to pod 1

# Client service (ClusterIP) provides load balancing
curl http://nginx-statefulset-client:80
# Load balanced across all pods

exit
```

---

### **Test 6: Pod Update Order (Rolling Update)**

```bash
# Update StatefulSet image (rolling update in order)
kubectl set image statefulset/nginx-statefulset -n k8s-practice \
  nginx=nginx:1.20-alpine --record

# Watch update happens in reverse order
kubectl get pods -n k8s-practice -l app=statefulset-demo --watch
# Updates: pod 2, then pod 1, then pod 0 (reverse order)

# Each pod waits for previous to be ready
# Slower than Deployment, but safer for stateful apps
```

---

## 🔑 Key Concepts

| Concept | Explanation |
|---------|-------------|
| **StatefulSet** | Manages stateful applications with stable identity |
| **Headless Service** | Service with ClusterIP: None (no load balancing) |
| **Pod Ordinal** | Number suffix (0, 1, 2) determines pod identity |
| **Stable DNS** | pod-name.service-name.namespace.svc.cluster.local |
| **VolumeClaimTemplate** | Each pod gets own PVC automatically |
| **Ordered Operations** | Pod creation/deletion in specific order |
| **Partition** | Advanced: update only pods with ordinal >= partition |

---

## 📊 StatefulSet Architecture

```
┌─────────────────────────────────────────────────────────┐
│          StatefulSet: nginx-statefulset                 │
│          Replicas: 3                                    │
└─────────────────────────────────────────────────────────┘
           │
           ├─────────────────────────────────────────────┐
           │                                             │
           ▼                                             ▼
┌──────────────────────┐                    ┌──────────────────────┐
│ Headless Service     │                    │ VolumeClaimTemplate  │
│ (nginx-statefulset-  │                    │ (creates PVC for     │
│  service)            │                    │  each pod)           │
│ ClusterIP: None      │                    │                      │
└──────────────────────┘                    └──────────────────────┘
           │                                             │
           ├─────────────────────────────────────────────┤
           │
           ▼                  ▼                 ▼
    ┌────────────┐    ┌────────────┐    ┌────────────┐
    │   Pod 0    │    │   Pod 1    │    │   Pod 2    │
    │ dns: pod-0 │    │ dns: pod-1 │    │ dns: pod-2 │
    └────────────┘    └────────────┘    └────────────┘
         │                  │                  │
         ▼                  ▼                  ▼
    ┌────────────┐    ┌────────────┐    ┌────────────┐
    │ PVC 0      │    │ PVC 1      │    │ PVC 2      │
    │ PV 0       │    │ PV 1       │    │ PV 2       │
    │ Storage    │    │ Storage    │    │ Storage    │
    └────────────┘    └────────────┘    └────────────┘
```

---

## 💡 Real-World Use Cases

### **✅ Perfect For StatefulSets:**
- ✓ MySQL/PostgreSQL (databases need stable storage)
- ✓ MongoDB/Cassandra (needs consistent identity)
- ✓ RabbitMQ/Kafka (message queues with state)
- ✓ Elasticsearch (persistent search index)
- ✓ Redis Cluster (needs stable pod IPs)
- ✓ Any app where each instance is unique

### **❌ Use Deployments For:**
- ❌ Stateless web apps (nginx, Apache, Node.js APIs)
- ❌ Load-balanced services
- ❌ Apps that can scale horizontally
- ❌ Apps without persistent data needs

---

## 📝 StatefulSet Configuration Options

```yaml
spec:
  # Pod Management Policy
  podManagementPolicy: Parallel  # Or OrderedReady (default)
  # - Parallel: Create all pods at once (faster)
  # - OrderedReady: Create one by one (safer for stateful)

  # Update Strategy
  updateStrategy:
    type: RollingUpdate
    rollingUpdate:
      partition: 2  # Update only pods >= ordinal 2
  # - RollingUpdate: Gradual updates
  # - OnDelete: Manual pod deletion triggers update

  # Revision History
  revisionHistoryLimit: 10  # Keep 10 revision versions
```

---

## 🧹 Cleanup

```bash
# Delete StatefulSet (pods, PVCs remain)
kubectl delete statefulset nginx-statefulset -n k8s-practice

# Delete PVCs (data erased)
kubectl delete pvc -l app=statefulset-demo -n k8s-practice

# Delete Services
kubectl delete svc -l app=statefulset-demo -n k8s-practice

# Delete PVs
kubectl delete pv statefulset-pv-1 statefulset-pv-2 statefulset-pv-3
```

---

## 🎓 Learning Outcomes

After this demo:

1. ✅ Understand StatefulSet vs Deployment
2. ✅ Know stable pod identity and naming
3. ✅ Understand headless services
4. ✅ Know ordered pod creation/deletion
5. ✅ Understand per-pod persistent storage
6. ✅ Real-world stateful application deployment

---

## 📝 Quick Reference

```bash
# Create StatefulSet
kubectl apply -f statefulset-demo.yaml -n k8s-practice

# View StatefulSet
kubectl get statefulset -n k8s-practice
kubectl describe statefulset nginx-statefulset -n k8s-practice

# View pods (stable names!)
kubectl get pods -n k8s-practice -l app=statefulset-demo

# View PVCs (one per pod)
kubectl get pvc -n k8s-practice | grep data-nginx

# Access specific pod
kubectl exec nginx-statefulset-0 -n k8s-practice -- sh

# Scale StatefulSet (ordered!)
kubectl scale statefulset nginx-statefulset -n k8s-practice --replicas=5

# Update image (rolling update in order)
kubectl set image statefulset/nginx-statefulset -n k8s-practice nginx=nginx:1.20

# Delete StatefulSet (keep PVCs)
kubectl delete statefulset nginx-statefulset -n k8s-practice
```

---

**✓ StatefulSets enable reliable, ordered deployment of stateful applications!**
