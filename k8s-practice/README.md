# Kubernetes Service Testing - ClusterIP vs NodePort

Practical testing guides for Kubernetes services with labels and selectors in Kind cluster.

## 📚 Choose Your Guide

### 1. **ClusterIP Service** - Internal Pod-to-Pod Communication
📄 File: `CLUSTERIP_README.md`

**Test:**
- Pod-to-pod direct communication
- Service DNS discovery
- Load balancing across pods

**Quick Start:**
```bash
kubectl apply -f pod-service.yaml
kubectl exec -it nginx-pod-1 -- curl http://nginx-service
```

---

### 2. **NodePort Service** - External Access & Browser Testing
📄 File: `NODEPORT_README.md`

**Test:**
- Browser access via localhost
- External service exposure
- Port-forward tunneling

**Quick Start:**
```bash
kubectl apply -f pod-nodeport.yaml
kubectl port-forward svc/nginx-nodeport-service 30080:80
# Then: curl http://localhost:30080
```

---

## 📁 Project Files

```
k8s-practice/
├── README.md                    ← Overview (this file)
├── CLUSTERIP_README.md          ← Internal testing guide
├── NODEPORT_README.md           ← External testing guide
├── pod-service.yaml             ← ClusterIP demo (3 pods + service)
├── pod-nodeport.yaml            ← NodePort demo (3 pods + service)
├── pod-label.yaml               ← Example: Pod with labels
└── pod.yaml                     ← Example: Basic pod
```

---

## 🎯 Quick Comparison

| Aspect | ClusterIP | NodePort |
|--------|-----------|----------|
| **Access** | Internal only | External + Internal |
| **Port Type** | Service IP | Node Port (30000-32767) |
| **Use Case** | Pod-to-pod | External testing |
| **Browser Access** | No | Yes (via port-forward) |
| **Kubectl Needed** | Yes (exec) | Yes (exec + port-forward) |
| **Kind/Docker** | Port-forward for external | Port-forward for external |

---

## 🏷️ Labels & Selectors (Both Use)

### ClusterIP Manifest
```yaml
# Pods with labels
labels:
  app: nginx
  environment: demo

# Service selector (finds pods with these labels)
selector:
  app: nginx
  environment: demo
```

### NodePort Manifest
```yaml
# Pods with labels
labels:
  app: nginx-np
  environment: demo

# Service selector (finds pods with these labels)
selector:
  app: nginx-np
  environment: demo
```

---

## 🚀 Which One First?

**Start with ClusterIP if:** You want to understand internal service basics  
**Start with NodePort if:** You want to access from browser immediately

**Recommended:** Start with ClusterIP, then move to NodePort

---

## ✅ What's Been Tested

✓ Both services deployed on Kind cluster  
✓ All 3 pods running and healthy  
✓ ClusterIP: Pod-to-pod communication via DNS  
✓ ClusterIP: Load balancing verified  
✓ NodePort: Browser access via port-forward  
✓ NodePort: External routing verified  
✓ Labels and selectors working correctly  

---

## 🔑 Key Concepts (Both Services)

**Labels:**
- Metadata on pods for grouping
- Used to organize and categorize

**Selectors:**
- Used by services to find matching pods
- Multiple selectors = AND condition

**Service Discovery:**
- Pods found via labels matching selectors
- Service gets assigned ClusterIP automatically

**Load Balancing:**
- Service distributes traffic round-robin
- Works for both ClusterIP and NodePort

**Endpoints:**
- Actual pod IPs that service routes to
- Automatically managed by Kubernetes

---

## 📖 Learning Path

1. Read comparison table above
2. Pick one: `CLUSTERIP_README.md` or `NODEPORT_README.md`
3. Deploy the manifest (`kubectl apply -f ...`)
4. Run the tests in the guide
5. Compare both services
6. Experiment with your own manifests

---

## 🧹 Quick Cleanup

```bash
# Delete ClusterIP demo
kubectl delete -f pod-service.yaml

# Delete NodePort demo
kubectl delete -f pod-nodeport.yaml

# Delete all
kubectl delete -f pod-service.yaml -f pod-nodeport.yaml
```

---

## 📚 Resources

- [Kubernetes Services](https://kubernetes.io/docs/concepts/services-networking/service/)
- [ClusterIP](https://kubernetes.io/docs/concepts/services-networking/service/#clusterip)
- [NodePort](https://kubernetes.io/docs/concepts/services-networking/service/#type-nodeport)
- [Labels & Selectors](https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/)

---

## 🎓 After Testing

Next topics to explore:
- LoadBalancer service (external IP)
- Ingress (URL-based routing)
- Multiple services and networking
- StatefulSets vs Deployments
- Persistent volumes

---

**Start with a guide above → Deploy → Test locally → Learn!** 🚀
