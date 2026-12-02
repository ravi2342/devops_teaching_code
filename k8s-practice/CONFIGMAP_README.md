# Kubernetes ConfigMap - Configuration Management Demo

ConfigMaps store non-sensitive configuration data as key-value pairs.
Use for: Environment variables, config files, app settings, feature flags.

## 📋 Overview

- **ConfigMap:** `app-config` with various config data
- **Pod:** `nginx-with-config` using ConfigMap data
- **Two Methods:** Environment variables + Volume mounts
- **File:** `configmap-demo.yaml`

---

## 🚀 Deploy

```bash
# Deploy ConfigMap and Pod
kubectl apply -f configmap-demo.yaml -n k8s-practice

# Verify ConfigMap created
kubectl get configmap -n k8s-practice
kubectl describe configmap app-config -n k8s-practice

# Verify Pod created
kubectl get pods -n k8s-practice
kubectl describe pod nginx-with-config -n k8s-practice
```

---

## Expected Output

```bash
# ConfigMap
kubectl get configmap -n k8s-practice
# NAME         DATA   AGE
# app-config   7      10s

# Pod
kubectl get pods -n k8s-practice
# NAME                  READY   STATUS    AGE
# nginx-with-config     1/1     Running   10s
```

---

## 🧪 Testing ConfigMap

### **Test 1: View ConfigMap Data**

```bash
# View all ConfigMap data
kubectl get configmap app-config -n k8s-practice -o yaml

# View specific key
kubectl get configmap app-config -n k8s-practice -o jsonpath='{.data.APP_ENV}'
# Output: production

kubectl get configmap app-config -n k8s-practice -o jsonpath='{.data.APP_LOG_LEVEL}'
# Output: info
```

---

### **Test 2: Check Environment Variables in Pod**

```bash
# Exec into pod
kubectl exec -it nginx-with-config -n k8s-practice -- sh

# Inside pod, check environment variables
echo $APP_ENV
# Output: production

echo $APP_LOG_LEVEL
# Output: info

echo $DATABASE_HOST
# Output: db.example.com

exit
```

---

### **Test 3: Check Volume-Mounted Config File**

```bash
# Exec into pod
kubectl exec -it nginx-with-config -n k8s-practice -- sh

# Check config file mounted at /etc/nginx/nginx.conf
cat /etc/nginx/nginx.conf
# Shows the nginx.conf from ConfigMap

exit
```

---

### **Test 4: Update ConfigMap (Pod Updates Automatically)**

```bash
# Edit ConfigMap
kubectl edit configmap app-config -n k8s-practice

# Change: APP_LOG_LEVEL: info → APP_LOG_LEVEL: debug

# Check pod (environment variables from ConfigMap are NOT auto-updated)
# BUT volume-mounted files ARE updated!
```

---

### **Test 5: Test Service Communication**

```bash
# From another pod, curl the service
kubectl run test-pod -it --rm --image=nginx:alpine -n k8s-practice -- sh

# Inside test pod
curl http://configmap-demo-service:80
# Should get nginx response

exit
```

---

## 🔑 Key Concepts

| Concept | Explanation |
|---------|-------------|
| **ConfigMap** | Stores non-sensitive config as key-value pairs |
| **Data Types** | Text, JSON, YAML, config files |
| **Environment Variables** | Passed to containers via `env` section |
| **Volume Mounts** | Config files mounted as files in pod filesystem |
| **Updates** | Volume-mounted configs update automatically (env vars don't) |
| **Namespace-scoped** | Belongs to specific namespace |

---

## 📊 ConfigMap Usage Methods

### **Method 1: Environment Variables (Simple, Static)**

```yaml
env:
- name: APP_ENV
  valueFrom:
    configMapKeyRef:
      name: app-config
      key: APP_ENV
```

**Pros:** Simple, direct  
**Cons:** Not updated if ConfigMap changes (pod must restart)

---

### **Method 2: Volume Mount (Dynamic, File-based)**

```yaml
volumeMounts:
- name: config-volume
  mountPath: /etc/config

volumes:
- name: config-volume
  configMap:
    name: app-config
```

**Pros:** Auto-updates if ConfigMap changes  
**Cons:** More complex setup

---

## 💡 Real-World Examples

### **Use ConfigMap For:**
- ✅ Database connection URLs
- ✅ API endpoints
- ✅ Feature flags
- ✅ Application settings
- ✅ Config files (nginx.conf, app.yaml)
- ✅ Logging levels

### **Do NOT Use ConfigMap For:**
- ❌ Passwords (use Secrets instead)
- ❌ API keys (use Secrets instead)
- ❌ Tokens (use Secrets instead)
- ❌ Large binary data (use PersistentVolumes instead)

---

## 🔧 Create ConfigMap Different Ways

### **Method 1: From YAML File (Current)**

```bash
kubectl apply -f configmap-demo.yaml
```

### **Method 2: From Literal Values**

```bash
kubectl create configmap app-config \
  --from-literal=APP_ENV=production \
  --from-literal=APP_LOG_LEVEL=info \
  -n k8s-practice
```

### **Method 3: From File**

```bash
kubectl create configmap app-config \
  --from-file=nginx.conf=./nginx.conf \
  -n k8s-practice
```

### **Method 4: From Directory**

```bash
kubectl create configmap app-config \
  --from-file=./config-directory/ \
  -n k8s-practice
```

---

## 🧹 Cleanup

```bash
kubectl delete -f configmap-demo.yaml -n k8s-practice
```

---

## 🎓 Learning Outcomes

After this demo:

1. ✅ Understand what ConfigMaps are
2. ✅ Know when to use ConfigMaps (non-sensitive config)
3. ✅ Learn two methods: environment variables + volume mounts
4. ✅ Understand difference between ConfigMap and Secrets
5. ✅ Create and manage ConfigMaps
6. ✅ Apply configuration to pods

---

## 📝 Quick Reference

```bash
# Create ConfigMap
kubectl apply -f configmap-demo.yaml -n k8s-practice

# View ConfigMap
kubectl get configmap -n k8s-practice
kubectl describe configmap app-config -n k8s-practice

# Check pod environment
kubectl exec nginx-with-config -n k8s-practice -- env | grep APP_

# Edit ConfigMap
kubectl edit configmap app-config -n k8s-practice

# Delete ConfigMap
kubectl delete configmap app-config -n k8s-practice
```

---

**✓ ConfigMaps help externalize application configuration!**
