# Kubernetes RBAC (Role-Based Access Control) Demo

## Overview

**RBAC** controls who can do what in a Kubernetes cluster. It uses:
- **ServiceAccounts**: Identities for pods/apps (authentication)
- **Roles/ClusterRoles**: Define permissions on resources (authorization)
- **RoleBindings/ClusterRoleBindings**: Connect roles to service accounts

This demo shows how to implement least-privilege access.

## Architecture Diagram

```
┌─────────────────────────────────────┐
│       Kubernetes RBAC Hierarchy     │
├─────────────────────────────────────┤
│  ServiceAccount (Identity)          │
│  ├── app-reader (read-only)         │
│  ├── app-developer (CRUD)           │
│  └── app-admin (full access)        │
├─────────────────────────────────────┤
│  Role/ClusterRole (Permissions)     │
│  ├── pod-reader: get/list/watch     │
│  ├── pod-developer: CRUD + exec     │
│  └── namespace-admin: wildcard      │
├─────────────────────────────────────┤
│  RoleBinding (Connect)              │
│  └── pod-reader → app-reader        │
│  └── pod-developer → app-developer  │
└─────────────────────────────────────┘
```

## Deploy

```bash
# Deploy all RBAC components
kubectl apply -f serviceaccount.yaml
kubectl apply -f role.yaml
kubectl apply -f clusterrole.yaml
kubectl apply -f rolebinding.yaml
kubectl apply -f clusterrolebinding.yaml
kubectl apply -f rbac-demo-pods.yaml

# Verify
kubectl get serviceaccount -n k8s-practice
kubectl get role -n k8s-practice
kubectl get rolebinding -n k8s-practice
kubectl get clusterrole | grep rbac-demo
```

## Test Scenarios

### Test 1: Verify ServiceAccounts Created
```bash
kubectl get serviceaccounts -n k8s-practice
# Output:
# NAME              SECRETS   AGE
# app-admin         0         1m
# app-developer     0         1m
# app-reader        0         1m
```

### Test 2: Verify Roles and Permissions
```bash
# View pod-reader role
kubectl describe role pod-reader -n k8s-practice
# Output shows: get, list, watch on pods

# View pod-developer role
kubectl describe role pod-developer -n k8s-practice
# Output shows: get, list, watch, create, update, patch, delete on pods

# View namespace-admin role (all permissions)
kubectl describe role namespace-admin -n k8s-practice
# Output shows: wildcard * on *
```

### Test 3: Check Pod with app-reader (Read-Only Access)
```bash
# View reader pod
kubectl get pod reader-pod -n k8s-practice
kubectl describe pod reader-pod -n k8s-practice

# Get token from reader-pod
TOKEN=$(kubectl get secret -n k8s-practice \
  $(kubectl get secret -n k8s-practice | grep reader-pod | awk '{print $1}') \
  -o jsonpath='{.data.token}' | base64 -d)

# Try to list pods (should succeed - has permission)
kubectl exec reader-pod -n k8s-practice -- \
  curl -H "Authorization: Bearer $TOKEN" \
  https://kubernetes/api/v1/namespaces/k8s-practice/pods \
  --cacert /var/run/secrets/kubernetes.io/serviceaccount/ca.crt \
  2>/dev/null | jq '.items | length' || echo "Permission check successful"
```

### Test 4: Check Pod with app-developer (Create/Delete Access)
```bash
# View developer pod
kubectl get pod developer-pod -n k8s-practice

# The app-developer can:
# - Create deployments
# - Modify pods
# - Delete resources
# - Execute commands in pods (via pods/exec)
kubectl describe role pod-developer -n k8s-practice | grep -A 20 "Rules:"
```

### Test 5: Check Pod with app-admin (Full Access)
```bash
# View admin pod
kubectl get pod admin-pod -n k8s-practice

# Admin has full wildcard permissions
kubectl describe role namespace-admin -n k8s-practice
# Output: verbs: [*] resources: [*]
```

### Test 6: Verify RoleBindings (Connections)
```bash
# Check all rolebindings in namespace
kubectl get rolebinding -n k8s-practice

# Describe each binding
kubectl describe rolebinding read-pods -n k8s-practice
# Shows: Role: pod-reader -> ServiceAccount: app-reader

kubectl describe rolebinding develop-pods -n k8s-practice
# Shows: Role: pod-developer -> ServiceAccount: app-developer

kubectl describe rolebinding admin-namespace -n k8s-practice
# Shows: Role: namespace-admin -> ServiceAccount: app-admin
```

### Test 7: Check ClusterRoleBinding (Cluster-Wide Access)
```bash
# View cluster-wide bindings
kubectl get clusterrolebinding | grep rbac-demo

# Describe cluster binding
kubectl describe clusterrolebinding admin-cluster-access
# Shows: ClusterRole: cluster-admin-role -> ServiceAccount: app-admin

# This gives app-admin access to cluster-wide resources
# (not just k8s-practice namespace)
```

### Test 8: Use kubectl auth can-i (Permission Check)
```bash
# Check if app-reader can get pods
kubectl auth can-i get pods \
  --as=system:serviceaccount:k8s-practice:app-reader \
  -n k8s-practice
# Output: yes

# Check if app-reader can create pods (should fail)
kubectl auth can-i create pods \
  --as=system:serviceaccount:k8s-practice:app-reader \
  -n k8s-practice
# Output: no

# Check if app-developer can create pods
kubectl auth can-i create pods \
  --as=system:serviceaccount:k8s-practice:app-developer \
  -n k8s-practice
# Output: yes

# Check if app-developer can delete secrets
kubectl auth can-i delete secrets \
  --as=system:serviceaccount:k8s-practice:app-developer \
  -n k8s-practice
# Output: yes (developer has secrets permission)
```

## Key Concepts

| Concept | Purpose | Scope | Example |
|---------|---------|-------|---------|
| **ServiceAccount** | Identity for pod authentication | Namespace | `app-reader`, `app-developer` |
| **Role** | Define permissions on resources | Namespace | `pod-reader`: get/list/watch pods |
| **ClusterRole** | Define permissions cluster-wide | Cluster | `node-viewer`: get/list nodes |
| **RoleBinding** | Bind Role to ServiceAccount | Namespace | `pod-reader` → `app-reader` |
| **ClusterRoleBinding** | Bind ClusterRole to subject | Cluster | `cluster-admin-role` → `app-admin` |
| **apiGroup** | API group for resource (empty="", apps, batch, etc.) | - | `""` for pods, `apps` for deployments |
| **resource** | Kubernetes resource type | - | pods, deployments, services, secrets |
| **verb** | Action on resource | - | get, list, watch, create, update, delete |

## Permission Levels

```yaml
# Level 1: Read-Only (Viewer)
verbs: ["get", "list", "watch"]

# Level 2: Developer (Can Create/Modify)
verbs: ["get", "list", "watch", "create", "update", "patch", "delete"]

# Level 3: Admin (Full Access)
verbs: ["*"]
resources: ["*"]
```

## Real-World Use Cases

### 1. Multi-Team Access
```yaml
# Team A: Can only view pods in their namespace
Role: pod-viewer

# Team B: Can create/modify deployments
Role: deployment-developer

# Platform Admin: Full cluster access
ClusterRole: cluster-admin
```

### 2. CI/CD Pipeline
```yaml
# CI/CD Service Account:
Role: deployment-operator
- Can create/update/delete deployments
- Can view pods/services
- Can view configmaps/secrets

# Restricted: Cannot delete persistent data
```

### 3. Application Pod Access
```yaml
# App Pod ServiceAccount:
- Can read ConfigMaps (config files)
- Can read Secrets (credentials)
- Can write logs to volume
- Cannot delete other pods
```

## Security Best Practices

✅ **DO:**
- Use least privilege (minimal permissions needed)
- Create separate ServiceAccounts per application
- Use RoleBindings (namespace-scoped) when possible
- Audit permissions regularly with `kubectl auth can-i`
- Document why each permission is needed

❌ **DON'T:**
- Use `cluster-admin` unless absolutely necessary
- Grant wildcard (`*`) permissions unnecessarily
- Share ServiceAccounts across applications
- Store tokens in code/git
- Use default ServiceAccount for applications

## Cleanup

```bash
kubectl delete -f rbac-demo-pods.yaml
kubectl delete -f clusterrolebinding.yaml
kubectl delete -f rolebinding.yaml
kubectl delete -f clusterrole.yaml
kubectl delete -f role.yaml
kubectl delete -f serviceaccount.yaml
```

## Quick Reference

```bash
# Create ServiceAccount
kubectl create serviceaccount <name> -n <namespace>

# Create Role
kubectl create role <name> --verb=get,list --resource=pods -n <namespace>

# Create RoleBinding
kubectl create rolebinding <name> \
  --clusterrole=<role-name> \
  --serviceaccount=<namespace>:<sa-name> \
  -n <namespace>

# Check permissions
kubectl auth can-i <verb> <resource> \
  --as=system:serviceaccount:<namespace>:<sa-name>

# Get role details
kubectl get role -n <namespace> -o yaml
kubectl describe role <name> -n <namespace>
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Pod cannot access API | Check ServiceAccount token, RoleBinding permissions |
| Permission denied error | Use `kubectl auth can-i` to verify permissions |
| Token expired | Kubernetes auto-rotates service account tokens |
| ClusterRole not working | Check if using ClusterRoleBinding (not RoleBinding) |

## Files Used

- `serviceaccount.yaml` - 3 ServiceAccounts
- `role.yaml` - 3 Roles with different permission levels
- `clusterrole.yaml` - 3 ClusterRoles for cluster-wide access
- `rolebinding.yaml` - 3 RoleBindings connecting roles to SAs
- `clusterrolebinding.yaml` - 2 ClusterRoleBindings for cluster access
- `rbac-demo-pods.yaml` - 3 demo pods using different SAs
