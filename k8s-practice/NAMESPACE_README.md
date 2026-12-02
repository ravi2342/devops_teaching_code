# Kubernetes Namespace - Organization Guide

Namespaces help organize Kubernetes resources into separate, isolated environments.

## 📋 Overview

- **Namespace Name:** `k8s-practice`
- **Purpose:** Isolate all learning demos
- **Benefits:** Organization, resource quotas, access control
- **File:** `namespace.yaml`

---

## 🚀 Deploy Namespace

```bash
kubectl apply -f namespace.yaml

# Verify namespace created
kubectl get namespace
# Should show: k8s-practice
```

---

## ✅ Verify Namespace

```bash
kubectl describe namespace k8s-practice

# Expected output:
# Name:         k8s-practice
# Labels:       environment=local
#               name=k8s-practice
#               purpose=learning-demos
```

---

## 📦 Deploy Resources in Namespace

### **Option 1: Deploy to Specific Namespace (Recommended)**

```bash
# Deploy in k8s-practice namespace
kubectl apply -f pod-service.yaml -n k8s-practice
kubectl apply -f pod-nodeport.yaml -n k8s-practice
kubectl apply -f replicaset-demo.yaml -n k8s-practice
kubectl apply -f deployment-demo.yaml -n k8s-practice
```

---

### **Option 2: Set Default Namespace (Easier)**

```bash
# Set default namespace to k8s-practice
kubectl config set-context --current --namespace=k8s-practice

# Now all commands default to k8s-practice namespace
kubectl get pods          # Shows pods in k8s-practice
kubectl get services      # Shows services in k8s-practice
kubectl get deployments   # Shows deployments in k8s-practice

# Switch back to default namespace
kubectl config set-context --current --namespace=default
```

---

## 🔍 View Resources in Namespace

```bash
# List all resources in namespace
kubectl get all -n k8s-practice

# List pods in namespace
kubectl get pods -n k8s-practice

# List services in namespace
kubectl get svc -n k8s-practice

# List deployments in namespace
kubectl get deployments -n k8s-practice

# List replicasets in namespace
kubectl get replicaset -n k8s-practice
```

---

## 🧪 Testing in Namespace

### **Test 1: Deploy All Demos in Namespace**

```bash
# Create namespace
kubectl apply -f namespace.yaml

# Deploy all resources
kubectl apply -f pod-service.yaml -n k8s-practice
kubectl apply -f pod-nodeport.yaml -n k8s-practice
kubectl apply -f replicaset-demo.yaml -n k8s-practice
kubectl apply -f deployment-demo.yaml -n k8s-practice

# Verify all resources
kubectl get all -n k8s-practice
```

---

### **Test 2: Watch Deployment Rolling Update in Namespace**

```bash
# Terminal 1: Watch pods
kubectl get pods -n k8s-practice --watch

# Terminal 2: Trigger rolling update
kubectl set image deployment/nginx-deployment -n k8s-practice nginx=nginx:1.20-alpine --record

# Watch Terminal 1 for zero-downtime update
```

---

### **Test 3: Verify Isolation**

```bash
# Pods in default namespace (should be empty)
kubectl get pods -n default
# Shows: No resources found

# Pods in k8s-practice namespace (should show all demos)
kubectl get pods -n k8s-practice
# Shows: All your demo pods
```

---

## 🧹 Cleanup Entire Namespace

```bash
# Delete entire namespace (deletes ALL resources in it)
kubectl delete namespace k8s-practice

# Verify deletion
kubectl get namespace
# k8s-practice should be gone
```

Or delete individual resources:

```bash
# Delete specific resources in namespace
kubectl delete -f deployment-demo.yaml -n k8s-practice
kubectl delete -f replicaset-demo.yaml -n k8s-practice
kubectl delete -f pod-nodeport.yaml -n k8s-practice
kubectl delete -f pod-service.yaml -n k8s-practice
```

---

## 🔑 Key Concepts

| Concept | Explanation |
|---------|-------------|
| **Namespace** | Virtual cluster for resource organization |
| **Isolation** | Resources in different namespaces don't conflict |
| **Default Namespace** | `default` - used if no namespace specified |
| **Cluster Resources** | Some resources (nodes) are not in any namespace |
| **Resource Names** | Must be unique within namespace, can repeat across namespaces |
| **Labels** | Used to organize and select resources |

---

## 📊 Namespace Usage Patterns

### **Single Namespace for All Demos (Current Setup)**

```
Namespace: k8s-practice
├── Pod Service (ClusterIP)
├── Pod NodePort (NodePort)
├── ReplicaSet Demo
└── Deployment Demo
```

**Advantages:**
- ✓ All demos isolated together
- ✓ Easy to clean up (delete namespace = delete all)
- ✓ Good for learning
- ✓ Prevents conflicts with other clusters

---

### **Multiple Namespaces (Production Pattern)**

```
Namespace: production
├── Deployments
├── Services
└── ConfigMaps

Namespace: staging
├── Test Deployments
└── Test Services

Namespace: kube-system
└── System components (created by default)
```

---

## ⚠️ Important Notes

1. **Namespace Deletion is Destructive**
   ```bash
   kubectl delete namespace k8s-practice
   # Deletes ALL resources in namespace!
   ```

2. **Services Across Namespaces**
   ```
   Within namespace: curl http://service-name
   Across namespace: curl http://service-name.other-namespace.svc.cluster.local
   ```

3. **Resource Quotas** (Optional)
   ```yaml
   # Could add resource limits per namespace:
   apiVersion: v1
   kind: ResourceQuota
   metadata:
     name: k8s-practice-quota
     namespace: k8s-practice
   spec:
     hard:
       requests.cpu: "10"
       requests.memory: "10Gi"
   ```

---

## 🎓 Learning Outcomes

After this guide:

1. ✅ Understand what Kubernetes namespaces are
2. ✅ Create and manage namespaces
3. ✅ Deploy resources in specific namespaces
4. ✅ Isolate different demos
5. ✅ Clean up resources by namespace
6. ✅ Use namespaces for organization

---

## 📝 Quick Reference

```bash
# Create namespace
kubectl apply -f namespace.yaml

# Set default namespace
kubectl config set-context --current --namespace=k8s-practice

# View resources in namespace
kubectl get all -n k8s-practice

# Deploy to namespace
kubectl apply -f file.yaml -n k8s-practice

# Delete namespace
kubectl delete namespace k8s-practice

# Switch back to default
kubectl config set-context --current --namespace=default
```

---

## 🚀 Next Steps

1. ✅ Create namespace: `kubectl apply -f namespace.yaml`
2. ✅ Deploy all demos in namespace: `kubectl apply -f *.yaml -n k8s-practice`
3. ✅ Test rolling updates in namespace
4. ✅ Clean up when done: `kubectl delete namespace k8s-practice`

---

**✓ Namespaces help keep your cluster organized and learning demos isolated!**
