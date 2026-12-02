# Kubernetes NetworkPolicy - Network Security Demo

NetworkPolicies define rules for pod-to-pod network communication.
Control traffic: which pods can talk to which pods on which ports.

## 📋 Overview

- **3-Tier Architecture:** Frontend → Backend → Database
- **Default Deny:** All traffic denied by default
- **Selective Allow:** Only specific traffic flows allowed
- **Policies:** 5 NetworkPolicies demonstrating ingress/egress rules
- **File:** `networkpolicy-demo.yaml`

---

## ⚠️ IMPORTANT: Network Policy Requirements

NetworkPolicies only work with network plugins that support them:
- ✅ Calico (default on most clusters)
- ✅ Cilium
- ✅ Weave
- ❌ Flannel (basic) - does NOT support NetworkPolicies
- ❌ kubenet - does NOT support NetworkPolicies

**For Kind cluster:** Install Calico network plugin:
```bash
kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.25.0/manifests/tigera-operator.yaml
kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.25.0/manifests/custom-resources.yaml
```

---

## 🚀 Deploy

```bash
# Deploy all resources and policies
kubectl apply -f networkpolicy-demo.yaml -n k8s-practice

# Verify pods created
kubectl get pods -n k8s-practice
# Shows: frontend-pod, backend-pod, database-pod

# Verify services created
kubectl get svc -n k8s-practice
# Shows: frontend-service, backend-service, database-service

# Verify NetworkPolicies created
kubectl get networkpolicy -n k8s-practice
# Shows: 5 network policies
```

---

## Expected Output

```bash
kubectl get pods -n k8s-practice
# NAME               READY   STATUS    AGE
# frontend-pod       1/1     Running   10s
# backend-pod        1/1     Running   10s
# database-pod       1/1     Running   10s

kubectl get networkpolicy -n k8s-practice
# NAME                              POD-SELECTOR      AGE
# default-deny-ingress              <none>            10s
# allow-frontend-ingress            app=frontend      10s
# allow-backend-from-frontend       app=backend       10s
# allow-database-from-backend       app=database      10s
# allow-backend-egress              app=backend       10s
```

---

## 🧪 Testing NetworkPolicy

### **Test 1: Verify Default Deny (No traffic allowed)**

```bash
# Try to exec into backend pod from outside
kubectl exec -it frontend-pod -n k8s-practice -- sh

# Inside frontend, try to curl backend (should timeout/fail)
curl http://backend-service:8080
# Connection timeout or refused (no policy allows it!)

exit
```

---

### **Test 2: Frontend Can Receive Traffic**

```bash
# Create a test pod to access frontend
kubectl run test-client -it --rm --image=busybox -n k8s-practice -- sh

# Inside test pod, curl frontend (SHOULD WORK - open to all)
curl http://frontend-service:80
# Should return nginx response (allowed by allow-frontend-ingress policy)

exit
```

---

### **Test 3: Frontend → Backend Communication (Allowed)**

```bash
# Exec into frontend pod
kubectl exec -it frontend-pod -n k8s-practice -- sh

# Inside frontend, curl backend (SHOULD WORK)
curl http://backend-service:8080
# Should return response (allowed by allow-backend-from-frontend policy)

# List the network policies
echo "Policy allows: frontend (app=frontend, tier=web) → backend (app=backend, tier=api)"

exit
```

---

### **Test 4: Backend → Database Communication (Allowed)**

```bash
# Exec into backend pod
kubectl exec -it backend-pod -n k8s-practice -- sh

# Inside backend, curl database (SHOULD WORK)
curl http://database-service:3306
# Should return response (allowed by allow-database-from-backend policy)

echo "Policy allows: backend (app=backend, tier=api) → database (app=database, tier=data)"

exit
```

---

### **Test 5: Direct Database Access (Should Fail)**

```bash
# Exec into frontend pod
kubectl exec -it frontend-pod -n k8s-practice -- sh

# Inside frontend, try to curl database (SHOULD FAIL)
curl http://database-service:3306 --max-time 5
# Connection timeout (no policy allows frontend → database!)

echo "No policy allows direct frontend → database access"

exit
```

---

### **Test 6: Pod Without Label (Should Fail)**

```bash
# Create pod without matching labels
kubectl run unlabeled-pod -it --rm --image=busybox -n k8s-practice -- sh

# Inside unlabeled pod, try to curl backend (SHOULD FAIL)
curl http://backend-service:8080 --max-time 5
# Connection timeout (no label matching policy)

echo "Pod without 'app=frontend' label cannot access backend"

exit
```

---

## 🔑 Key Concepts

| Concept | Explanation |
|---------|-------------|
| **NetworkPolicy** | Kubernetes object defining pod communication rules |
| **podSelector** | Selects which pods the policy applies to |
| **Ingress** | Incoming traffic rules (who can send TO this pod) |
| **Egress** | Outgoing traffic rules (who this pod can send TO) |
| **from/to** | Specifies allowed source/destination pods |
| **ports** | Specifies allowed ports and protocols |
| **Default Deny** | If no policy matches, traffic is denied |
| **Labels** | Used in policies to identify pods |

---

## 📊 NetworkPolicy Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Namespace: k8s-practice              │
├─────────────────────────────────────────────────────────┤
│                                                           │
│  ┌──────────────────────────────────────────────────┐   │
│  │ DEFAULT DENY INGRESS: All pods deny by default   │   │
│  └──────────────────────────────────────────────────┘   │
│                                                           │
│  ┌─────────────────────┐   ┌─────────────────────────┐   │
│  │   FRONTEND          │   │   allow-frontend-ingress│   │
│  │   (app: frontend)   │◄──┤   FROM: any (empty)     │   │
│  │   Port: 80          │   │   TO Port: 80           │   │
│  └─────────────────────┘   └─────────────────────────┘   │
│           │                                                │
│           │ (allowed by policy)                            │
│           ▼                                                │
│  ┌─────────────────────┐   ┌──────────────────────────┐   │
│  │   BACKEND           │   │ allow-backend-from-front │   │
│  │   (app: backend)    │◄──┤ FROM: app=frontend       │   │
│  │   Port: 8080        │   │ TO Port: 8080            │   │
│  └─────────────────────┘   └──────────────────────────┘   │
│           │                                                │
│           │ (allowed by policy)                            │
│           ▼                                                │
│  ┌─────────────────────┐   ┌──────────────────────────┐   │
│  │   DATABASE          │   │ allow-database-from-back │   │
│  │   (app: database)   │◄──┤ FROM: app=backend        │   │
│  │   Port: 3306        │   │ TO Port: 3306            │   │
│  └─────────────────────┘   └──────────────────────────┘   │
│                                                           │
└─────────────────────────────────────────────────────────┘

Traffic Flow Allowed:
Frontend (any) → Frontend:80 ✓
Frontend → Backend:8080 ✓
Backend → Database:3306 ✓

Traffic Blocked:
Frontend → Database:3306 ✗
External → Backend:8080 ✗
Database → Backend ✗
```

---

## 📝 NetworkPolicy Examples

### **Policy 1: Default Deny (Secure by Default)**

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-ingress
spec:
  podSelector: {}  # Applies to ALL pods
  policyTypes:
  - Ingress
  # No ingress rules = everything denied
```

**Result:** No pod can receive traffic by default

---

### **Policy 2: Allow Specific Source**

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-backend-from-frontend
spec:
  podSelector:
    matchLabels:
      app: backend
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: frontend
    ports:
    - protocol: TCP
      port: 8080
```

**Result:** Only pods with label `app: frontend` can access backend on port 8080

---

### **Policy 3: Egress Control (Outbound)**

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-backend-egress
spec:
  podSelector:
    matchLabels:
      app: backend
  policyTypes:
  - Egress
  egress:
  - to:
    - podSelector:
        matchLabels:
          app: database
    ports:
    - protocol: TCP
      port: 3306
```

**Result:** Backend pod can only send traffic to database on port 3306

---

## 💡 Real-World Use Cases

### **✅ Good NetworkPolicy Uses:**
- ✓ Restrict database access to backend only
- ✓ Isolate development from production namespaces
- ✓ Implement zero-trust security model
- ✓ Comply with network segmentation requirements
- ✓ Prevent lateral movement in case of pod compromise

### **Common Patterns:**

**1. Deny All, Allow Specific (Recommended)**
```yaml
# Default deny
kind: NetworkPolicy
spec:
  podSelector: {}
  policyTypes: [Ingress, Egress]

# Then add specific allow policies
```

**2. External Traffic Only**
```yaml
ingress:
- from:
  - namespaceSelector:
      matchLabels:
        name: ingress-nginx
```

**3. Service-to-Service**
```yaml
ingress:
- from:
  - podSelector:
      matchLabels:
        app: service-a
  ports:
  - port: 5000
    protocol: TCP
```

---

## 🧹 Cleanup

```bash
kubectl delete -f networkpolicy-demo.yaml -n k8s-practice
```

---

## 🎓 Learning Outcomes

After this demo:

1. ✅ Understand NetworkPolicy purpose and use
2. ✅ Know how to restrict pod communication
3. ✅ Implement default deny pattern
4. ✅ Create selective allow policies
5. ✅ Test network policies
6. ✅ Understand ingress vs egress rules
7. ✅ Design secure pod architectures

---

## 📝 Quick Reference

```bash
# Deploy policies
kubectl apply -f networkpolicy-demo.yaml -n k8s-practice

# View policies
kubectl get networkpolicy -n k8s-practice
kubectl describe networkpolicy allow-backend-from-frontend -n k8s-practice

# Test from pod
kubectl exec -it frontend-pod -n k8s-practice -- curl http://backend-service:8080

# Edit policy
kubectl edit networkpolicy allow-backend-from-frontend -n k8s-practice

# Delete policy
kubectl delete networkpolicy allow-backend-from-frontend -n k8s-practice
```

---

## ⚠️ Important Notes

1. **Network Plugin Required:** Must use network plugin supporting NetworkPolicies (Calico, Cilium, etc.)
2. **Default Allow:** Without policies, all traffic is allowed (if plugin doesn't support policies)
3. **Labels Matter:** Policies rely on labels - ensure pods have correct labels
4. **Testing:** Always test policies to ensure expected behavior
5. **Production:** Use NetworkPolicies as part of defense-in-depth strategy

---

**✓ NetworkPolicies help secure pod-to-pod communication!**
