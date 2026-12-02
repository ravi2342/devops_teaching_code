# Kubernetes ClusterIP Service Testing

Internal pod-to-pod communication testing.

## 📋 Overview

- **3 Pods** with matching labels (`app: nginx`, `environment: demo`)
- **1 ClusterIP Service** for internal routing only
- **File:** `pod-service.yaml`

## 🚀 Deploy

```bash
kubectl apply -f pod-service.yaml
kubectl get pods
kubectl get svc nginx-service
kubectl get endpoints nginx-service
```

## 🧪 Testing (All Tested Locally)

### **Test 1: Pod → Service via DNS Name**

```bash
# Exec into Pod 1
kubectl exec -it nginx-pod-1 -- sh

# Inside pod, curl service
curl http://nginx-service

# Test multiple times (load balancing)
for i in {1..5}; do echo "Request $i:"; curl http://nginx-service; echo ""; done

exit
```

### **Test 2: Pod → Pod (Direct IP)**

```bash
# Get pod IPs
kubectl get pods -o wide

# Pod 1 → Pod 2
kubectl exec -it nginx-pod-1 -- curl http://10.244.0.20

# Pod 1 → Pod 3
kubectl exec -it nginx-pod-1 -- curl http://10.244.0.21
```

### **Test 3: Service DNS Resolution**

```bash
# Exec into pod
kubectl exec -it nginx-pod-1 -- sh

# Test DNS
nslookup nginx-service

# Test full FQDN
curl http://nginx-service.default.svc.cluster.local

exit
```

### **Test 4: All Pod Combinations (Complete Verification)**

```bash
echo "=== Pod-to-Pod Communication ==="

echo -e "\n1. Pod 1 → Pod 2"
kubectl exec -it nginx-pod-1 -- curl -s http://10.244.0.20 | grep -i welcome && echo "✓"

echo -e "\n2. Pod 1 → Pod 3"
kubectl exec -it nginx-pod-1 -- curl -s http://10.244.0.21 | grep -i welcome && echo "✓"

echo -e "\n3. Pod 2 → Pod 1"
kubectl exec -it nginx-pod-2 -- curl -s http://10.244.0.19 | grep -i welcome && echo "✓"

echo -e "\n4. Pod 2 → Pod 3"
kubectl exec -it nginx-pod-2 -- curl -s http://10.244.0.21 | grep -i welcome && echo "✓"

echo -e "\n5. Pod 3 → Pod 1"
kubectl exec -it nginx-pod-3 -- curl -s http://10.244.0.19 | grep -i welcome && echo "✓"

echo -e "\n6. Pod 3 → Pod 2"
kubectl exec -it nginx-pod-3 -- curl -s http://10.244.0.20 | grep -i welcome && echo "✓"

echo -e "\n7. Pod 1 → Service"
kubectl exec -it nginx-pod-1 -- curl -s http://nginx-service | grep -i welcome && echo "✓"

echo -e "\n8. Pod 2 → Service"
kubectl exec -it nginx-pod-2 -- curl -s http://nginx-service | grep -i welcome && echo "✓"

echo -e "\n9. Pod 3 → Service"
kubectl exec -it nginx-pod-3 -- curl -s http://nginx-service | grep -i welcome && echo "✓"

echo -e "\n=== All pods communicate! ==="
```

## ✅ Success Indicators

```
# All 3 pods running
kubectl get pods

# Service with ClusterIP
kubectl get svc nginx-service

# All 3 pods as endpoints
kubectl get endpoints nginx-service

# Pod can reach service
kubectl exec -it nginx-pod-1 -- curl http://nginx-service
```

## 🧹 Cleanup

```bash
kubectl delete -f pod-service.yaml
```

---

**✓ All tests verified locally with Kind cluster**
