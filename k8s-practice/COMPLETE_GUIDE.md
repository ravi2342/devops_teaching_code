# Kubernetes Learning Demos - Complete Reference Guide

Complete hands-on learning environment covering all major Kubernetes concepts.
Each demo includes YAML files and comprehensive testing guides.

---

## 📚 Complete Demo Collection

### **1. Networking & Services**

#### 📄 [ClusterIP Service](CLUSTERIP_README.md)
- **File:** `pod-service.yaml`
- **Purpose:** Internal pod-to-pod communication
- **Tests:** 4 comprehensive scenarios
- **Learning:** Pod DNS resolution, load balancing, internal communication

#### 📄 [NodePort Service](NODEPORT_README.md)
- **File:** `pod-nodeport.yaml`
- **Purpose:** External access via node port + port-forward
- **Tests:** 2 testing methods
- **Learning:** External access, port-forward tunneling, Kind cluster architecture

---

### **2. Pod Management & Lifecycle**

#### 📄 [ReplicaSet - Self-Healing](REPLICASET_README.md) ⭐ UPDATED
- **File:** `replicaset-demo.yaml`
- **Purpose:** Pod replication and automatic recovery
- **Tests:** 8 scenarios including update failures
- **Learning:** Self-healing, why ReplicaSet fails for updates
- **KEY:** Shows ReplicaSet limitation (template updates but pods don't auto-recreate!)

#### 📄 [Deployment - Rolling Updates](DEPLOYMENT_README.md) ⭐ UPDATED
- **File:** `deployment-demo.yaml`
- **Purpose:** Zero-downtime rolling updates
- **Tests:** 6 comprehensive test scenarios
- **Learning:** Why Deployment is essential, rolling update strategy
- **KEY:** Automatic rolling updates vs ReplicaSet's all-at-once downtime

---

### **3. Configuration & Secrets**

#### 📄 [ConfigMap - Configuration](CONFIGMAP_README.md)
- **File:** `configmap-demo.yaml`
- **Purpose:** Non-sensitive configuration data
- **Methods:** Environment variables + Volume mounts
- **Tests:** 5 testing scenarios
- **Learning:** Externalize app configuration, dynamic updates

#### 📄 [Secrets - Sensitive Data](SECRETS_README.md)
- **File:** `secrets-demo.yaml`
- **Purpose:** Store passwords, API keys, tokens
- **Methods:** Environment variables + Volume mounts
- **Tests:** 6 testing scenarios
- **Learning:** Base64 encoding (not encryption), security best practices
- **Security:** Production recommendations (Vault, encryption at rest)

---

### **4. Network Security**

#### 📄 [NetworkPolicy - Pod Communication Rules](NETWORKPOLICY_README.md)
- **File:** `networkpolicy-demo.yaml`
- **Purpose:** Control pod-to-pod traffic
- **Architecture:** 3-tier (Frontend → Backend → Database)
- **Tests:** 6 testing scenarios with policy validation
- **Learning:** Default deny pattern, selective allow rules
- **Requirements:** Needs Calico or Cilium network plugin

---

### **5. Storage**

#### 📄 [PersistentVolume & PersistentVolumeClaim](PVPVC_README.md)
- **File:** `pv-pvc-demo.yaml`
- **Purpose:** Persistent storage for pods
- **Tests:** 5 testing scenarios
- **Learning:** PV lifecycle, data persistence, access modes
- **Types:** hostPath (demo), cloud storage (production)

#### 📄 [StatefulSet - Stateful Applications](STATEFULSET_README.md)
- **File:** `statefulset-demo.yaml`
- **Purpose:** Ordered deployment of stateful apps
- **Features:** Stable pod names, per-pod storage, ordered operations
- **Tests:** 6 testing scenarios
- **Learning:** StatefulSet vs Deployment, headless services
- **Use Cases:** Databases, message queues, stateful services

---

### **6. Pod Health & Reliability**

#### 📄 [Probes - Health Checks](PROBES_README.md)
- **File:** `probes-demo.yaml` (Pod + Deployment examples)
- **Probe Types:** Startup, Readiness, Liveness
- **Tests:** 7 testing scenarios
- **Learning:** Pod health monitoring, automatic recovery
- **Detection Methods:** HTTP GET, TCP Socket, Exec command

---

### **7. Organization & Namespace**

#### 📄 [Namespace - Resource Organization](NAMESPACE_README.md)
- **File:** `namespace.yaml`
- **Purpose:** Isolate resources into logical groups
- **Tests:** 3 testing scenarios
- **Learning:** Namespace isolation, organization patterns
- **Best Practice:** All demos run in `k8s-practice` namespace

---

## 🎯 Learning Progression

### **Beginner Path**
1. ✅ Namespace - Organize your cluster
2. ✅ ClusterIP Service - Internal communication
3. ✅ ReplicaSet - Pod management basics
4. ✅ ConfigMap - Store configuration
5. ✅ Secrets - Store sensitive data

### **Intermediate Path**
6. ✅ Deployment - Rolling updates
7. ✅ NodePort Service - External access
8. ✅ Probes - Health monitoring
9. ✅ PersistentVolume - Data persistence

### **Advanced Path**
10. ✅ StatefulSet - Stateful applications
11. ✅ NetworkPolicy - Network security

---

## 📂 File Structure

```
k8s-practice/
├── namespace.yaml                    ← Start here
├── NAMESPACE_README.md
│
├── README.md                         ← Overview
├── COMPLETE_GUIDE.md                 ← This file
│
├── Services (Communication)
│ ├── pod-service.yaml
│ ├── pod-nodeport.yaml
│ ├── CLUSTERIP_README.md
│ └── NODEPORT_README.md
│
├── Pod Management (Lifecycle)
│ ├── replicaset-demo.yaml
│ ├── deployment-demo.yaml
│ ├── REPLICASET_README.md
│ └── DEPLOYMENT_README.md
│
├── Configuration (Config & Secrets)
│ ├── configmap-demo.yaml
│ ├── secrets-demo.yaml
│ ├── CONFIGMAP_README.md
│ └── SECRETS_README.md
│
├── Network Security
│ ├── networkpolicy-demo.yaml
│ └── NETWORKPOLICY_README.md
│
├── Storage (Data Persistence)
│ ├── pv-pvc-demo.yaml
│ ├── statefulset-demo.yaml
│ ├── PVPVC_README.md
│ └── STATEFULSET_README.md
│
└── Health & Reliability
  ├── probes-demo.yaml
  └── PROBES_README.md
```

---

## 🚀 Quick Start

### **1. Create Namespace**
```bash
kubectl apply -f namespace.yaml
kubectl config set-context --current --namespace=k8s-practice
```

### **2. Deploy Basic Services**
```bash
kubectl apply -f pod-service.yaml
kubectl apply -f pod-nodeport.yaml
```

### **3. Add Pod Management**
```bash
kubectl apply -f replicaset-demo.yaml
kubectl apply -f deployment-demo.yaml
```

### **4. Add Configuration & Security**
```bash
kubectl apply -f configmap-demo.yaml
kubectl apply -f secrets-demo.yaml
kubectl apply -f networkpolicy-demo.yaml
```

### **5. Add Storage & Stateful Apps**
```bash
kubectl apply -f pv-pvc-demo.yaml
kubectl apply -f statefulset-demo.yaml
```

### **6. Add Health Checks**
```bash
kubectl apply -f probes-demo.yaml
```

### **7. View Everything**
```bash
kubectl get all -n k8s-practice
kubectl get configmap -n k8s-practice
kubectl get secret -n k8s-practice
kubectl get networkpolicy -n k8s-practice
kubectl get pvc -n k8s-practice
kubectl get pv
```

---

## 🧪 Testing by Category

### **Test Services**
```bash
# ClusterIP: Internal communication
kubectl exec -it <pod> -- curl http://service-name:port

# NodePort: External access
kubectl port-forward svc/service-name 30080:80
curl localhost:30080
```

### **Test Pod Management**
```bash
# ReplicaSet: Self-healing
kubectl delete pod <pod-name>
# Watch: New pod created automatically

# Deployment: Rolling updates
kubectl set image deployment/name container=image:version
kubectl get pods --watch
```

### **Test Configuration**
```bash
# ConfigMap: Access config
kubectl exec -it <pod> -- echo $CONFIG_VAR

# Secrets: Access secrets securely
kubectl exec -it <pod> -- cat /etc/secrets/password
```

### **Test Network Policy**
```bash
# Default deny: Should fail
kubectl exec frontend -- curl backend:8080

# With policy: Should succeed
kubectl exec backend -- curl database:3306
```

### **Test Storage**
```bash
# Write to persistent storage
kubectl exec <pod> -- echo "data" > /data/file.txt

# Delete pod, recreate, verify data persists
kubectl delete pod <pod-name>
sleep 10
kubectl exec <pod> -- cat /data/file.txt
# Data should still exist!
```

### **Test Probes**
```bash
# Watch pod health
kubectl describe pod <pod-name>

# Check readiness
kubectl get pod <pod-name> -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}'

# Simulate failure and watch restart
kubectl exec <pod> -- kill -9 1
watch kubectl get pods
```

---

## 📊 Concept Matrix

| Concept | File | Use Case | Difficulty |
|---------|------|----------|-----------|
| Namespace | namespace.yaml | Organize resources | Easy |
| ClusterIP | pod-service.yaml | Internal communication | Easy |
| NodePort | pod-nodeport.yaml | External access | Easy |
| ConfigMap | configmap-demo.yaml | Store configuration | Easy |
| Secrets | secrets-demo.yaml | Store sensitive data | Easy |
| ReplicaSet | replicaset-demo.yaml | Pod replication | Medium |
| Deployment | deployment-demo.yaml | Rolling updates | Medium |
| Probes | probes-demo.yaml | Health monitoring | Medium |
| NetworkPolicy | networkpolicy-demo.yaml | Network security | Medium |
| PersistentVolume | pv-pvc-demo.yaml | Persistent storage | Medium |
| StatefulSet | statefulset-demo.yaml | Stateful apps | Hard |

---

## 🎯 Real-World Architecture Example

```
┌─────────────────────────────────────────────────────┐
│                    Namespace                        │
│              k8s-practice (Production)              │
└─────────────────────────────────────────────────────┘
         │
         ├─ ConfigMap: app-config (environment vars)
         ├─ Secret: app-secrets (passwords, keys)
         ├─ NetworkPolicy: default-deny-ingress (security)
         │
         ├─────────────────────────────────────────────┐
         │          Frontend Layer (ClusterIP)         │
         │  ┌───────────────────────────────────────┐  │
         │  │  Service: frontend-service (nginx)    │  │
         │  │  ┌─────────────────────────────────┐  │  │
         │  │  │ Pod 1 (readiness probe: OK)    │  │  │
         │  │  │ Pod 2 (readiness probe: OK)    │  │  │
         │  │  │ Pod 3 (readiness probe: OK)    │  │  │
         │  │  └─────────────────────────────────┘  │  │
         │  └───────────────────────────────────────┘  │
         │
         ├─────────────────────────────────────────────┐
         │          Backend Layer (ClusterIP)          │
         │  ┌───────────────────────────────────────┐  │
         │  │ Deployment: backend-app               │  │
         │  │ Strategy: RollingUpdate               │  │
         │  │ ┌─────────────────────────────────┐  │  │
         │  │ │ Pod 1 (liveness probe: OK)     │  │  │
         │  │ │ Pod 2 (readiness probe: OK)    │  │  │
         │  │ │ Pod 3 (startup probe: OK)      │  │  │
         │  │ └─────────────────────────────────┘  │  │
         │  │ Mounts: ConfigMap, Secret            │  │
         │  └───────────────────────────────────────┘  │
         │
         └─────────────────────────────────────────────┐
         │       Database Layer (StatefulSet)         │
         │  ┌───────────────────────────────────────┐  │
         │  │ StatefulSet: mysql-db                │  │
         │  │ Replicas: 3 (master-slave topology) │  │
         │  │ ┌─────────────────────────────────┐  │  │
         │  │ │ mysql-db-0 (liveness probe)    │  │  │
         │  │ │ ├─ PVC: data-0 (1Gi storage)   │  │  │
         │  │ │ └─ Secret: mysql-credentials   │  │  │
         │  │ │ mysql-db-1 (readiness probe)    │  │  │
         │  │ │ ├─ PVC: data-1 (1Gi storage)   │  │  │
         │  │ │ mysql-db-2 (startup probe)      │  │  │
         │  │ │ ├─ PVC: data-2 (1Gi storage)   │  │  │
         │  │ └─────────────────────────────────┘  │  │
         │  │ Service: mysql-headless (stable DNS)│  │
         │  └───────────────────────────────────────┘  │
         │
         └─ NetworkPolicy: Frontend can access Backend
         └─ NetworkPolicy: Backend can only access Database
```

---

## ✅ Validation Checklist

After deploying all demos, verify:

- [ ] Namespace `k8s-practice` created
- [ ] Pods running in correct namespace
- [ ] ClusterIP service resolves via DNS
- [ ] NodePort service accessible via port-forward
- [ ] ReplicaSet recovers deleted pods automatically
- [ ] Deployment rolling updates work smoothly
- [ ] ConfigMap environment variables accessible
- [ ] Secrets mounted securely
- [ ] NetworkPolicy restricts traffic correctly
- [ ] PVC bound to PV, data persists
- [ ] StatefulSet pods have stable names and storage
- [ ] Probes detecting pod health correctly

---

## 📖 Documentation Structure

Each demo includes:

1. **Overview Section**
   - What it does
   - Key features
   - Files involved

2. **Deployment Guide**
   - Deploy commands
   - Expected output
   - Verification steps

3. **Testing Scenarios**
   - 4-8 comprehensive tests
   - Step-by-step instructions
   - Expected results

4. **Key Concepts**
   - Terminology
   - Configuration options
   - Best practices

5. **Real-World Examples**
   - Use cases
   - Do's and Don'ts
   - Production patterns

6. **Quick Reference**
   - Common commands
   - Troubleshooting
   - Cleanup procedures

---

## 🎓 Learning Tips

1. **Read Overview First:** Understand the concept before testing
2. **Deploy Then Test:** Deploy, then follow test scenarios in order
3. **Check Logs:** Use `kubectl logs` to understand behavior
4. **Describe Resources:** Use `kubectl describe` for detailed info
5. **Watch Behavior:** Use `--watch` flag to see changes in real-time
6. **Modify and Experiment:** Edit YAML and see what breaks
7. **Compare Concepts:** Read related READMEs to understand differences

---

## 🚀 Next Steps After Learning

### Explore More Kubernetes Features
- Horizontal Pod Autoscaler (HPA)
- Vertical Pod Autoscaler (VPA)
- Ingress (advanced routing)
- Operators (custom resources)
- Helm (package management)

### Contribute & Share
- Modify demos for your needs
- Create custom probes
- Add more test scenarios
- Share with your team

### Production Deployment
- Replace hostPath with cloud storage
- Add resource quotas
- Implement logging/monitoring
- Set up continuous deployment

---

## 🆘 Troubleshooting

### Common Issues

**Pod stuck in Pending**
```bash
kubectl describe pod <pod-name>
# Check: Events, PVC status, resource availability
```

**Probe failures**
```bash
kubectl logs <pod-name>
kubectl describe pod <pod-name>
# Check: Endpoint health, probe configuration
```

**Service not accessible**
```bash
kubectl get endpoints <service-name>
# Check: Pod ready status (readiness probe), labels
```

---

## 📞 Additional Resources

- [Kubernetes Official Docs](https://kubernetes.io/docs/)
- [Kubernetes Best Practices](https://kubernetes.io/docs/concepts/configuration/overview/)
- [Kind Cluster Setup](https://kind.sigs.k8s.io/)
- [kubectl Cheatsheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)

---

**✓ Complete Kubernetes Learning Environment - Ready for Production Understanding!**

---

## 📝 Document History

| Date | Version | Changes |
|------|---------|---------|
| 2024-10-24 | 1.0 | Initial creation with all demos |
| 2024-10-29 | 2.0 | Added PV/PVC, StatefulSet, Probes |

---

**Last Updated:** October 29, 2024  
**Namespace:** k8s-practice  
**Total Demos:** 11 major concepts  
**Total YAML Files:** 11  
**Total Documentation:** 11 comprehensive guides
