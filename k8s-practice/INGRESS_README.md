# Kubernetes Ingress Demo

## Overview

**Ingress** provides external HTTP/HTTPS access to services. Like a reverse proxy:
- Route based on hostname (app.local → web-app)
- Route based on path (/api → api-service)
- TLS/HTTPS termination
- Load balancing

Requires Ingress Controller (nginx, traefik, etc.)

## Architecture

```
External Request (app.local/path)
        ↓
Ingress Controller (nginx)
        ↓
Ingress Rules (hostname/path matching)
        ↓
Service (ClusterIP)
        ↓
Pods
```

## Setup: Install Ingress Controller

```bash
# Option 1: NGINX Ingress (most common)
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/kind/deploy.yaml

# Option 2: Traefik (simpler)
helm repo add traefik https://traefik.github.io/charts
helm install traefik traefik/traefik -n ingress-traefik --create-namespace

# Verify controller is running
kubectl get deployment -n ingress-nginx  # For nginx
kubectl get deployment -n ingress-traefik  # For traefik
```

## Deploy

```bash
# Deploy web and API apps + services
kubectl apply -f ingress-webapp-demo.yaml
kubectl apply -f ingress-api-demo.yaml

# Deploy ingress rules
kubectl apply -f ingress-rules-demo.yaml
kubectl apply -f ingress-tls-demo.yaml

# Verify
kubectl get ingress -n k8s-practice
kubectl get svc -n k8s-practice
```

## Test Scenarios

### Test 1: Verify Ingress Created
```bash
kubectl apply -f ingress-rules-demo.yaml

# Check ingress
kubectl get ingress -n k8s-practice
# Output:
# NAME          CLASS   HOSTS          ADDRESS    PORTS   AGE
# app-ingress   nginx   app.local      localhost  80      10s
#               ...     api.local

# ADDRESS: localhost (Kind cluster)
# HOSTS: app.local, api.local
```

### Test 2: View Ingress Rules
```bash
# Detailed ingress spec
kubectl describe ingress app-ingress -n k8s-practice
# Shows:
# - Host: app.local
#   Path: / → web-app-service:80
# - Host: api.local
#   Path: /api → api-service-svc:80
```

### Test 3: Access Web App via Ingress
```bash
# Get ingress IP/hostname
INGRESS_HOST=$(kubectl get ingress app-ingress -n k8s-practice \
  -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

# OR for Kind (use localhost)
INGRESS_HOST=localhost

# Add to /etc/hosts (or use curl header)
# echo "127.0.0.1 app.local" | sudo tee -a /etc/hosts

# Access via curl
curl -H "Host: app.local" http://localhost/
# Output: <h1>Web App</h1>

# OR port-forward to ingress controller
kubectl port-forward -n ingress-nginx svc/ingress-nginx-controller 8080:80 &

curl -H "Host: app.local" http://localhost:8080/
```

### Test 4: Access API via Ingress Path
```bash
# API service at api.local/api
curl -H "Host: api.local" http://localhost/api
# Output: <h1>API Service</h1>

# Non-existent path
curl -H "Host: api.local" http://localhost/other
# Output: 404 (not in ingress rules)
```

### Test 5: Hostname-based Routing
```bash
# app.local routes to web-app-service
curl -H "Host: app.local" http://localhost/ -v
# Output: 200 OK (web app served)

# api.local routes to api-service-svc
curl -H "Host: api.local" http://localhost/ -v
# Output: 404 (api service doesn't have root path, only /api)

# api.local with /api path
curl -H "Host: api.local" http://localhost/api -v
# Output: 200 OK (api service served)

# Different hostname gets 404
curl -H "Host: other.local" http://localhost/ -v
# Output: 404 Not Found (no matching ingress rule)
```

### Test 6: Ingress Controller Logs
```bash
# View nginx ingress controller logs
kubectl logs -n ingress-nginx \
  -l app.kubernetes.io/name=ingress-nginx \
  -c controller \
  --tail=20

# Shows: incoming requests and routing
# Examples:
# - GET / HTTP/1.1 200 (web app request)
# - GET /api HTTP/1.1 200 (api request)
# - GET /unknown HTTP/1.1 404 (not found)
```

### Test 7: Update Ingress Rules
```bash
# Edit ingress to add new path
kubectl edit ingress app-ingress -n k8s-practice

# Add new rule:
# - host: admin.local
#   http:
#     paths:
#     - path: /
#       pathType: Prefix
#       backend:
#         service:
#           name: web-app-service
#           port:
#             number: 80

# Test new hostname
curl -H "Host: admin.local" http://localhost/
```

### Test 8: TLS/HTTPS Ingress
```bash
# Create self-signed certificate (for testing)
openssl req -x509 -newkey rsa:4096 -keyout key.pem -out cert.pem -days 365 -nodes \
  -subj "/CN=secure.local"

# Create secret
kubectl create secret tls tls-secret \
  --cert=cert.pem \
  --key=key.pem \
  -n k8s-practice

# Deploy TLS ingress
kubectl apply -f ingress-tls-demo.yaml

# Access via HTTPS (ignore cert warning)
curl -k -H "Host: secure.local" https://localhost/
# Output: Web app content (via HTTPS)
```

## Key Concepts

| Concept | Purpose | Example |
|---------|---------|---------|
| **host** | Hostname matching | app.local, api.local |
| **path** | URL path matching | /, /api, /admin |
| **pathType** | Exact, Prefix, or ImplementationSpecific | Prefix |
| **backend** | Target service:port | web-app-service:80 |
| **tls** | HTTPS certificate | secretName: tls-secret |
| **ingressClassName** | Which controller | nginx, traefik |

## Path Types

```yaml
pathType: Prefix      # Matches /api and /api/v1/users
pathType: Exact       # Matches only /api exactly
pathType: ImplementationSpecific  # Controller decides
```

## Real-World Use Cases

### 1. Microservices Routing
```yaml
Ingress:
  - app.local → web-service:80
  - api.app.local → api-service:8080
  - admin.app.local → admin-service:9000
```

### 2. API Gateway
```yaml
Ingress:
  - /auth → auth-service
  - /users → user-service
  - /products → product-service
  - /orders → order-service
```

### 3. Production Environment
```yaml
Ingress:
  - myapp.com → production-web
  - api.myapp.com → production-api
  - tls: certificate from Let's Encrypt
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Ingress shows no ADDRESS | Ingress controller not running or not ready |
| 404 errors on valid paths | Check ingress rules match exactly |
| Connection refused | Ingress controller service may not be accessible |
| Certificate errors | Check tls-secret exists and is properly formatted |

## Prerequisites

```bash
# Ingress Controller MUST be running
kubectl get deployment -n ingress-nginx
# OR
kubectl get deployment -n ingress-traefik

# Services must exist
kubectl get svc -n k8s-practice

# Pods behind services must be running
kubectl get pods -n k8s-practice
```

## Cleanup

```bash
kubectl delete ingress --all -n k8s-practice
kubectl delete secret tls-secret -n k8s-practice
kubectl delete deployment web-app -n k8s-practice
kubectl delete deployment api-service -n k8s-practice
kubectl delete service web-app-service -n k8s-practice
kubectl delete service api-service-svc -n k8s-practice
```

## Quick Reference

```bash
# Create basic ingress
kubectl create ingress my-ingress \
  --rule="myapp.com/=web-service:80" \
  --rule="myapp.com/api=api-service:8080" \
  -n k8s-practice

# View ingress
kubectl get ingress -n k8s-practice

# Describe ingress
kubectl describe ingress app-ingress -n k8s-practice

# Edit ingress
kubectl edit ingress app-ingress -n k8s-practice

# Check ingress controller logs
kubectl logs -n ingress-nginx -l app.kubernetes.io/name=ingress-nginx

# Port-forward to test locally
kubectl port-forward -n ingress-nginx \
  svc/ingress-nginx-controller 8080:80
```

## Files Used

- `ingress-webapp-demo.yaml` - Web app deployment + service
- `ingress-api-demo.yaml` - API deployment + service
- `ingress-rules-demo.yaml` - Ingress rules (hostname/path routing)
- `ingress-tls-demo.yaml` - Ingress with TLS (HTTPS)
