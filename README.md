# Required Tools
- **Docker Desktop** - Container runtime
- **Minikube** - Local Kubernetes cluster
- **kubectl** - Kubernetes CLI
- **terraform** - Infrastructure as Code

# Deployment Guide

```bash
./deploy.sh
```

Done! The script handles:
- ✅ Prerequisite checks
- ✅ Minikube cluster setup
- ✅ Adding second node
- ✅ All manifests deployment

# Helpful commands

```bash

# Open a service locally
minikube service <name> -n adaptive-env

# Check pods
kubectl get pods -n adaptive-env

# View logs
kubectl logs <pod> -n adaptive-env -f

# Scale service
kubectl scale deployment <name> --replicas=3 -n adaptive-env

# Check all nodes
kubectl get nodes

# Add worker node
minikube node add

# Stop cluster
minikube stop

# Delete cluster
minikube delete
```

# Troubleshooting

```bash
# Check pod status
kubectl describe pod <pod> -n adaptive-env

# Check service endpoints
kubectl get endpoints <service> -n adaptive-env

# Database access
kubectl run -it --rm psql --image=postgres:16-alpine -n adaptive-env -- psql -h postgres -U postgres -d iot
```

# Development

Edit YAML files in `k8s/` and redeploy:
```bash
kubectl apply -f k8s/services/<service>.yaml -n adaptive-env
kubectl rollout status deployment/<name> -n adaptive-env
```

# Extensions

Scaling can be done automatically using Kubernetes HorizontalPodAutoscaler:

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: pump-simulator-hpa
  namespace: adaptive-env
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: pump-simulator
  minReplicas: 1
  maxReplicas: 5
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
```
