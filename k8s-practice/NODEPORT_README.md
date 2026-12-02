# Kubernetes NodePort Service Testing

External access with browser testing.

## 📋 Overview

- **3 Pods** with matching labels (`app: nginx-np`, `environment: demo`)
- **1 NodePort Service** exposed on port 30080
- **Browser accessible** via port-forward to localhost
- **File:** `pod-nodeport.yaml`

## 🚀 Deploy

```bash
kubectl apply -f pod-nodeport.yaml
kubectl get pods
kubectl get svc nginx-nodeport-service
kubectl get endpoints nginx-nodeport-service
```

## 🌐 Browser Access (All Tested Locally)

### **Why Port-Forward on Kind?**

Kind runs Kubernetes inside Docker container. Node IP (172.20.0.2) is inside container, not accessible from Mac.

Port-forward creates tunnel: `localhost:30080 → Kind Container → NodePort Service`

### **Method 1: Access via localhost:30080**

**Terminal 1:**
```bash
kubectl port-forward svc/nginx-nodeport-service 30080:80
```

**Terminal 2:**
```bash
# Open browser
curl http://localhost:30080

# Multiple times to see load balancing
for i in {1..5}; do curl http://localhost:30080; echo ""; done
```

### **Method 2: Access via localhost:8080**

**Terminal 1:**
```bash
kubectl port-forward svc/nginx-nodeport-service 8080:80
```

**Terminal 2:**
```bash
curl http://localhost:8080
```

## 🧪 Testing (All Tested Locally)

### **Test 1: External Access (Browser)**

```bash
# Terminal 1: Start port-forward
kubectl port-forward svc/nginx-nodeport-service 30080:80

# Terminal 2: Test with curl
curl http://localhost:30080
curl http://localhost:30080
curl http://localhost:30080

# Shows nginx welcome page - each may hit different pod (load balancing)
```

### **Test 2: Pod → Service (Internal)**

```bash
# Exec into Pod 1
kubectl exec -it nginx-nodeport-1 -- sh

# Inside pod, curl service
curl http://nginx-nodeport-service

# Test multiple times
for i in {1..5}; do echo "Request $i:"; curl http://nginx-nodeport-service; echo ""; done

exit
```

### **Test 3: Pod → Pod (Direct IP)**

```bash
# Get pod IPs
kubectl get pods -o wide

# Pod 1 → Pod 2 (direct)
kubectl exec -it nginx-nodeport-1 -- curl http://10.244.0.x
```

### **Test 4: Complete Flow**

```bash
echo "=== NodePort Testing ==="

echo -e "\n1. Check setup"
kubectl get svc nginx-nodeport-service
kubectl get endpoints nginx-nodeport-service

echo -e "\n2. Test internal (Pod → Service)"
kubectl exec -it nginx-nodeport-1 -- curl -s http://nginx-nodeport-service | head -3

echo -e "\n3. Start port-forward (separate terminal):"
echo "kubectl port-forward svc/nginx-nodeport-service 30080:80"

echo -e "\n4. Test external (Terminal 2):"
echo "curl http://localhost:30080"
```

## ✅ Success Indicators

```
# All 3 pods running
kubectl get pods

# Service shows NodePort
kubectl get svc nginx-nodeport-service
# Output: PORT(S) shows 80:30080/TCP

# All 3 pods as endpoints
kubectl get endpoints nginx-nodeport-service

# Pod can reach service internally
kubectl exec -it nginx-nodeport-1 -- curl http://nginx-nodeport-service

# Browser can reach via port-forward
curl http://localhost:30080
```

## 🧹 Cleanup

```bash
kubectl delete -f pod-nodeport.yaml
```

---

**✓ All tests verified locally with Kind cluster**
