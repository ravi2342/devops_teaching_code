# Kubernetes Secrets - Sensitive Data Management Demo

Secrets store sensitive data: passwords, API keys, tokens, certificates.
Data is base64 encoded (NOT encrypted by default! Consider encryption at rest).

## ⚠️ IMPORTANT SECURITY NOTE

Kubernetes Secrets are base64 encoded, NOT encrypted by default!
- ✅ Better than storing in ConfigMap (which is completely plain text)
- ❌ Not as secure as proper encryption
- ✓ For production: Enable encryption at rest (etcd encryption) or use external secret managers

For this demo: Secrets are shown, but treat like demo data only.

---

## 📋 Overview

- **Secret:** `app-secrets` with sensitive data
- **Pod:** `app-with-secrets` using Secret data
- **Two Methods:** Environment variables + Volume mounts
- **File:** `secrets-demo.yaml`

---

## 🚀 Deploy

```bash
# Deploy Secret and Pod
kubectl apply -f secrets-demo.yaml -n k8s-practice

# Verify Secret created
kubectl get secret -n k8s-practice
kubectl describe secret app-secrets -n k8s-practice

# Verify Pod created
kubectl get pods -n k8s-practice
kubectl describe pod app-with-secrets -n k8s-practice
```

---

## Expected Output

```bash
# Secret
kubectl get secret -n k8s-practice
# NAME          TYPE     DATA   AGE
# app-secrets   Opaque   6      10s

# Pod
kubectl get pods -n k8s-practice
# NAME                  READY   STATUS    AGE
# app-with-secrets      1/1     Running   10s
```

---

## 🧪 Testing Secrets

### **Test 1: View Secret Data (Base64 Encoded)**

```bash
# View all secret data
kubectl get secret app-secrets -n k8s-practice -o yaml

# Output (base64 encoded):
# data:
#   api.key: c2stMTIzNDU2Nzg5MGFiY2RlZmdoaWo=
#   database.password: U2VjdXJlUGFzc3dvcmQxMjMh
#   database.username: YWRtaW4=
#   ...

# Decode specific value
kubectl get secret app-secrets -n k8s-practice -o jsonpath='{.data.database\.username}' | base64 -d
# Output: admin

kubectl get secret app-secrets -n k8s-practice -o jsonpath='{.data.database\.password}' | base64 -d
# Output: SecurePassword123!
```

---

### **Test 2: Check Environment Variables in Pod**

```bash
# Exec into pod
kubectl exec -it app-with-secrets -n k8s-practice -- sh

# Inside pod, check environment variables (values from secrets)
echo $DB_USERNAME
# Output: admin

echo $DB_PASSWORD
# Output: SecurePassword123!

echo $API_KEY
# Output: sk-1234567890abcdefghij

echo $JWT_SECRET
# Output: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9

exit
```

---

### **Test 3: Check Volume-Mounted Secret Files**

```bash
# Exec into pod
kubectl exec -it app-with-secrets -n k8s-practice -- sh

# List secret files mounted at /etc/secrets
ls -la /etc/secrets/
# Shows all secret keys as files

# Read a secret file
cat /etc/secrets/database.username
# Output: admin

cat /etc/secrets/database.password
# Output: SecurePassword123!

# Check file permissions (should be restrictive)
stat /etc/secrets/database.password
# Shows mode 0400 (read-only for owner)

exit
```

---

### **Test 4: Secret is Not in Pod Logs**

```bash
# Pod logs do NOT contain secret values
kubectl logs app-with-secrets -n k8s-practice

# Secret values are accessible only from within pod via env vars or files
# NOT visible in logs, yaml, or pod description
```

---

### **Test 5: Update Secret (Pod Updates Automatically)**

```bash
# Edit Secret
kubectl edit secret app-secrets -n k8s-practice

# Change database password (remember it's base64 encoded)
# To encode new value: echo -n 'NewPassword123!' | base64
# Output: TmV3UGFzc3dvcmQxMjMh

# Replace the data.database.password value with new base64 value

# Check pod (environment variables from Secret are NOT auto-updated)
# BUT volume-mounted files ARE updated immediately!
```

---

### **Test 6: Try to Access Secret from Another Pod (Should Fail)**

```bash
# Create a test pod
kubectl run test-pod --rm -it --image=nginx:alpine -n k8s-practice -- sh

# Try to access the service
curl http://localhost:80
# Only works if pod has authorization (this is network-level, not secret access)

# Secrets are NOT directly accessible via network
# You can only access secrets from within a pod via env vars or volume mounts

exit
```

---

## 🔑 Key Concepts

| Concept | Explanation |
|---------|-------------|
| **Secret** | Stores sensitive data (passwords, keys, tokens) |
| **Base64 Encoding** | Data encoded (not encrypted) - easy to decode |
| **Type: Opaque** | Generic secret type for any data |
| **Security Level** | Better than ConfigMap, but not encrypted |
| **Environment Variables** | Passed securely to containers via `valueFrom` |
| **Volume Mounts** | Files mounted securely in pod filesystem |
| **File Permissions** | Volume-mounted secrets have restrictive permissions (0400) |

---

## 📊 Secret Usage Methods

### **Method 1: Environment Variables**

```yaml
env:
- name: DB_PASSWORD
  valueFrom:
    secretKeyRef:
      name: app-secrets
      key: database.password
```

**Pros:** Simple, direct  
**Cons:** Not updated if Secret changes, visible in pod describe/yaml

---

### **Method 2: Volume Mount (Recommended)**

```yaml
volumeMounts:
- name: secret-volume
  mountPath: /etc/secrets
  readOnly: true

volumes:
- name: secret-volume
  secret:
    secretName: app-secrets
    defaultMode: 0400  # Read-only
```

**Pros:** More secure, auto-updates, restricted permissions  
**Cons:** Requires file reading in application

---

## 💡 Secret Types

```yaml
# Opaque (default) - arbitrary data
type: Opaque

# Docker registry credentials
type: kubernetes.io/dockercfg

# SSH authentication
type: kubernetes.io/ssh-auth

# Basic HTTP authentication
type: kubernetes.io/basic-auth

# TLS certificate
type: kubernetes.io/tls

# Service account token
type: kubernetes.io/service-account-token
```

---

## 🔒 Security Best Practices

### **✅ DO:**
- ✓ Use volume mounts (more secure than env vars)
- ✓ Set restrictive file permissions (0400)
- ✓ Use Secrets for sensitive data only
- ✓ Enable encryption at rest in production
- ✓ Use external secret managers (Vault, AWS Secrets Manager)
- ✓ Rotate secrets regularly
- ✓ Restrict RBAC access to secrets

### **❌ DON'T:**
- ✗ Use ConfigMap for sensitive data
- ✗ Commit secrets to git repositories
- ✗ Use base64 encoding as encryption
- ✗ Log secret values
- ✗ Pass secrets as command-line arguments
- ✗ Store plaintext passwords in YAML

---

## 🧹 Cleanup

```bash
kubectl delete -f secrets-demo.yaml -n k8s-practice
```

---

## 🎓 Learning Outcomes

After this demo:

1. ✅ Understand what Secrets are
2. ✅ Know when to use Secrets (sensitive data)
3. ✅ Learn difference between base64 encoding and encryption
4. ✅ Learn two methods: environment variables + volume mounts
5. ✅ Understand security implications
6. ✅ Practice secret management

---

## 📝 Quick Reference

```bash
# Create Secret
kubectl apply -f secrets-demo.yaml -n k8s-practice

# View Secrets (encoded)
kubectl get secret -n k8s-practice
kubectl get secret app-secrets -n k8s-practice -o yaml

# Decode a secret value
kubectl get secret app-secrets -n k8s-practice -o jsonpath='{.data.database\.password}' | base64 -d

# Check pod environment
kubectl exec app-with-secrets -n k8s-practice -- env | grep DB_

# Edit Secret
kubectl edit secret app-secrets -n k8s-practice

# Create Secret from command line
kubectl create secret generic my-secret --from-literal=password=mypassword -n k8s-practice

# Delete Secret
kubectl delete secret app-secrets -n k8s-practice
```

---

## ⚠️ Production Security Notes

For production environments:

1. **Enable Encryption at Rest:**
   ```bash
   # Encrypt secrets in etcd database
   # Requires etcd encryption configuration
   ```

2. **Use External Secret Manager:**
   - HashiCorp Vault
   - AWS Secrets Manager
   - Azure Key Vault
   - Google Cloud Secret Manager

3. **RBAC Controls:**
   ```bash
   # Restrict who can access secrets
   kubectl create rolebinding secret-reader \
     --clusterrole=secret-reader \
     --serviceaccount=k8s-practice:app-sa
   ```

4. **Secret Rotation:**
   - Rotate secrets periodically
   - Update applications without downtime
   - Use secrets management tools

---

**✓ Secrets help protect sensitive application data!**
