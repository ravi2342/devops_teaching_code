# Kubernetes PersistentVolume & PersistentVolumeClaim Demo

PersistentVolume (PV) and PersistentVolumeClaim (PVC) provide persistent storage for pods.
Separate cluster administrator role (PV) from user role (PVC).

## 📋 Overview

- **PersistentVolume (PV):** Physical storage in cluster (provided by admin)
- **PersistentVolumeClaim (PVC):** Request for storage (created by developer/app)
- **Pod:** Uses PVC to mount persistent storage
- **Storage Type:** hostPath (for demo) - use cloud storage (EBS, GCP Persistent Disk) in production
- **File:** `pv-pvc-demo.yaml`

---

## 🚀 Deploy

```bash
# Deploy PV, PVC, Pod, and Service
kubectl apply -f pv-pvc-demo.yaml -n k8s-practice

# Verify PV created
kubectl get pv
# NAME       CAPACITY   ACCESS MODES   RECLAIM POLICY   AGE
# demo-pv    1Gi        RWO            Delete           10s

# Verify PVC created and bound
kubectl get pvc -n k8s-practice
# NAME       STATUS   VOLUME   CAPACITY   AGE
# demo-pvc   Bound    demo-pv  1Gi        10s

# Verify Pod created
kubectl get pods -n k8s-practice | grep pv-demo-pod
```

---

## Expected Output

```bash
kubectl get pv
# NAME        CAPACITY   ACCESS MODES   RECLAIM POLICY   STATUS   CLAIM                    AGE
# demo-pv     1Gi        RWO            Delete           Bound    k8s-practice/demo-pvc   10s

kubectl get pvc -n k8s-practice
# NAME       STATUS   VOLUME   CAPACITY   ACCESS MODES   STORAGECLASS   AGE
# demo-pvc   Bound    demo-pv  1Gi        RWO            <unset>        10s

kubectl describe pvc demo-pvc -n k8s-practice
# Shows: PVC bound to demo-pv, mounted in pv-demo-pod
```

---

## 🧪 Testing PV and PVC

### **Test 1: Verify PVC Status**

```bash
# Check PVC is bound to PV
kubectl get pvc demo-pvc -n k8s-practice -o yaml | grep -A5 "status:"
# Shows: status: Bound, volumeName: demo-pv

# Verify pod mounted the PVC
kubectl describe pod pv-demo-pod -n k8s-practice | grep -A10 "Mounts:"
# Shows: /usr/share/nginx/html from storage (ro)
```

---

### **Test 2: Write Data to Persistent Storage**

```bash
# Exec into pod
kubectl exec -it pv-demo-pod -n k8s-practice -- sh

# Inside pod, write data to mounted storage
echo "Hello from persistent storage!" > /usr/share/nginx/html/index.html

# Verify file exists
cat /usr/share/nginx/html/index.html
# Output: Hello from persistent storage!

exit
```

---

### **Test 3: Access Data via Service**

```bash
# Get service and curl it
kubectl run test-curl --rm -it --image=busybox -n k8s-practice -- sh

# Inside test pod
curl http://pv-demo-service:80
# Should show: Hello from persistent storage!

exit
```

---

### **Test 4: Pod Restart - Data Persists**

```bash
# Delete pod (simulate crash)
kubectl delete pod pv-demo-pod -n k8s-practice

# Wait for pod to restart (ReplicaSet would recreate it automatically)
# For manual pod, let's recreate it
kubectl apply -f pv-pvc-demo.yaml -n k8s-practice

# Wait for pod to be ready
sleep 5

# Check if data still exists (should be there!)
kubectl exec -it pv-demo-pod -n k8s-practice -- cat /usr/share/nginx/html/index.html
# Output: Hello from persistent storage! (DATA PERSISTED!)
```

---

### **Test 5: Check Actual Storage on Host**

```bash
# On the host machine (Kind cluster is in Docker)
# For Kind: Files are in Docker container /tmp/k8s-data

# Inside Kind container (if using Kind)
docker exec kind-control-plane ls -la /tmp/k8s-data/

# Should show files written by pod
# Files persist even after pod deletion!
```

---

## 🔑 Key Concepts

| Concept | Explanation |
|---------|-------------|
| **PersistentVolume (PV)** | Cluster-wide storage resource (admin creates) |
| **PersistentVolumeClaim (PVC)** | Request for storage (developer creates) |
| **Binding** | PVC binds to PV (one-to-one relationship) |
| **Access Modes** | RWO (ReadWriteOnce), ROX (ReadOnlyMany), RWX (ReadWriteMany) |
| **Reclaim Policy** | Delete (delete PV when PVC deleted), Retain (keep PV), Recycle (clear data) |
| **hostPath** | Local storage on node (demo only, not recommended for production) |
| **StorageClass** | Dynamic provisioning of PVs (cloud storage) |

---

## 📊 PV-PVC Lifecycle

```
┌─────────────────────────────────────────┐
│ Admin Creates PersistentVolume (PV)     │
│ - Storage: 1Gi                          │
│ - Type: hostPath /tmp/k8s-data          │
│ - Access Mode: ReadWriteOnce            │
└──────────────────┬──────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────┐
│ Developer Creates PersistentVolumeClaim │
│ - Requests: 1Gi storage                 │
│ - Access Mode: ReadWriteOnce            │
└──────────────────┬──────────────────────┘
                   │
                   ▼ (Binding)
┌─────────────────────────────────────────┐
│ PVC Bound to PV                         │
│ PVC Status: Bound                       │
│ PV Status: Bound                        │
└──────────────────┬──────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────┐
│ Pod Uses PVC                            │
│ - Pod mounts PVC at specific path       │
│ - Pod writes/reads data                 │
│ - Data is persistent!                   │
└─────────────────────────────────────────┘
```

---

## 📝 Access Modes

| Mode | Abbreviation | Explanation |
|------|--------------|-------------|
| **ReadWriteOnce** | RWO | Only one node can mount as read-write |
| **ReadOnlyMany** | ROX | Many nodes can mount as read-only |
| **ReadWriteMany** | RWX | Many nodes can mount as read-write |
| **ReadWriteOncePod** | RWOP | Only one pod can mount as read-write |

---

## 🔄 Reclaim Policies

| Policy | Behavior |
|--------|----------|
| **Delete** | PV deleted when PVC deleted |
| **Retain** | PV kept after PVC deleted (manual cleanup needed) |
| **Recycle** | PV cleared and made available for new PVCs |

---

## 💡 Real-World Use Cases

### **✅ Use PV/PVC For:**
- ✓ Database data (persistent across pod restarts)
- ✓ Application logs
- ✓ User uploads/files
- ✓ Cache data that needs to persist
- ✓ Configuration files that shouldn't be in containers

### **❌ Don't Use For:**
- ❌ Temporary data (use emptyDir instead)
- ❌ Sensitive data like passwords (use Secrets)
- ❌ Distributed data (use cloud storage)

---

## 🧹 Cleanup

```bash
# Delete pod (PVC remains, data persists)
kubectl delete pod pv-demo-pod -n k8s-practice

# Delete PVC (PV is deleted per reclaim policy)
kubectl delete pvc demo-pvc -n k8s-practice

# Verify PV is deleted
kubectl get pv
# demo-pv should be gone
```

---

## 📊 Storage Classes (Advanced)

For dynamic storage provisioning (in production):

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: fast-ssd
provisioner: kubernetes.io/aws-ebs
parameters:
  type: gp2  # General purpose SSD
  iops: "3000"
  volumeSize: "100Gi"
```

Then PVC requests storage from StorageClass:

```yaml
spec:
  storageClassName: fast-ssd
  resources:
    requests:
      storage: 10Gi
```

---

## 🎓 Learning Outcomes

After this demo:

1. ✅ Understand PersistentVolume (storage resource)
2. ✅ Understand PersistentVolumeClaim (storage request)
3. ✅ Know how PV and PVC bind together
4. ✅ Create and mount PVCs in pods
5. ✅ Understand data persistence
6. ✅ Know access modes and reclaim policies
7. ✅ Difference between temporary and persistent storage

---

## 📝 Quick Reference

```bash
# Create PV and PVC
kubectl apply -f pv-pvc-demo.yaml -n k8s-practice

# View PV
kubectl get pv
kubectl describe pv demo-pv

# View PVC
kubectl get pvc -n k8s-practice
kubectl describe pvc demo-pvc -n k8s-practice

# Check pod mounting
kubectl describe pod pv-demo-pod -n k8s-practice

# Write to persistent storage
kubectl exec pv-demo-pod -n k8s-practice -- sh -c "echo 'data' > /usr/share/nginx/html/test.txt"

# Read from persistent storage
kubectl exec pv-demo-pod -n k8s-practice -- cat /usr/share/nginx/html/test.txt

# Delete resources
kubectl delete pod pv-demo-pod -n k8s-practice
kubectl delete pvc demo-pvc -n k8s-practice
kubectl delete pv demo-pv
```

---

## ⚠️ Important Notes

1. **hostPath is for Demo Only:**
   - Not recommended for production
   - Data tied to specific node
   - Not portable across clusters
   - Use cloud storage (EBS, GCP Persistent Disk, Azure Disk) in production

2. **Data Loss Scenarios:**
   - hostPath data deleted if node is recreated
   - Cloud storage is more durable

3. **Permissions:**
   - hostPath data accessible by anyone on the node
   - Use cloud IAM for better security

---

**✓ PersistentVolumes and PersistentVolumeClaims provide durable storage for Kubernetes!**
