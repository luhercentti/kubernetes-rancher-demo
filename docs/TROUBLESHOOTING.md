# Troubleshooting Guide

Common issues and solutions for running Rancher on Kubernetes with Minikube on Apple Silicon.

## Table of Contents

- [Minikube Issues](#minikube-issues)
- [Rancher Issues](#rancher-issues)
- [Network Issues](#network-issues)
- [Resource Issues](#resource-issues)
- [Application Issues](#application-issues)
- [General Debugging](#general-debugging)

---

## Minikube Issues

### Minikube Won't Start

**Symptoms:**
```
❌ Exiting due to GUEST_PROVISION: error provisioning guest
```

**Solutions:**

1. Delete and recreate:
```bash
minikube delete
minikube start --driver=docker --cpus=4 --memory=8192
```

2. Check Docker is running:
```bash
docker ps
# If this fails, start Docker Desktop
```

3. Try with different driver:
```bash
minikube start --driver=podman  # If you have Podman
```

### Minikube Addons Not Working

**Symptoms:**
```
Dashboard or metrics-server pods failing
```

**Solutions:**

```bash
# Re-enable addons
minikube addons disable metrics-server
minikube addons disable ingress
minikube addons enable metrics-server
minikube addons enable ingress

# Check status
minikube addons list
```

### Minikube Slow Performance

**Symptoms:**
- Pods take long to start
- Commands are slow

**Solutions:**

1. Increase resources:
```bash
minikube delete
minikube start --cpus=6 --memory=12288 --disk-size=40g
```

2. Check Docker Desktop resources:
   - Open Docker Desktop settings
   - Increase CPU/Memory allocation

3. Clean up unused images:
```bash
minikube ssh
docker system prune -a
```

### Cannot Access Minikube IP

**Symptoms:**
```bash
minikube ip
# Returns: 192.168.49.2 but not accessible
```

**Solutions:**

1. Use minikube tunnel (requires sudo):
```bash
minikube tunnel
```

2. Use port-forward instead:
```bash
kubectl port-forward -n cattle-system svc/rancher 8443:443
```

3. Use minikube service:
```bash
minikube service <service-name> -n <namespace>
```

---

## Rancher Issues

### Rancher Pods Not Starting

**Symptoms:**
```bash
kubectl get pods -n cattle-system
# Shows: CrashLoopBackOff or ImagePullBackOff
```

**Solutions:**

1. Check pod logs:
```bash
kubectl logs -n cattle-system -l app=rancher --tail=100
```

2. Check events:
```bash
kubectl get events -n cattle-system --sort-by='.lastTimestamp'
```

3. Verify cert-manager is running:
```bash
kubectl get pods -n cert-manager
# All pods should be Running
```

4. Reinstall if needed:
```bash
# Uninstall
helm uninstall rancher -n cattle-system
kubectl delete namespace cattle-system

# Reinstall
./scripts/install-rancher.sh
```

### Cannot Access Rancher UI

**Symptoms:**
- Browser shows "Connection refused" or timeout

**Solutions:**

1. Check Rancher pods are ready:
```bash
kubectl get pods -n cattle-system
# All should be Running and READY 1/1
```

2. Check Rancher service:
```bash
kubectl get svc -n cattle-system rancher
# Should show ports 80, 443
```

3. Use port-forward:
```bash
kubectl port-forward -n cattle-system svc/rancher 8443:443
# Access at https://localhost:8443
```

4. Check if webhook is blocking:
```bash
kubectl get validatingwebhookconfigurations
kubectl get mutatingwebhookconfigurations
# Delete if causing issues
```

### SSL Certificate Errors

**Symptoms:**
- Browser shows certificate warnings
- "x509: certificate signed by unknown authority"

**Solutions:**

1. Accept the self-signed certificate in browser
   - Click "Advanced" > "Proceed to site"

2. For API access, skip SSL verification:
```bash
curl -k https://$(minikube ip).sslip.io
```

3. Use proper certificates (production):
```bash
helm upgrade rancher rancher-stable/rancher \
  --namespace cattle-system \
  --set ingress.tls.source=letsEncrypt \
  --set letsEncrypt.email=your@email.com
```

### Rancher Admin Password Issues

**Symptoms:**
- Can't login or forgot password

**Solutions:**

1. Get bootstrap password:
```bash
kubectl get secret --namespace cattle-system bootstrap-secret \
  -o go-template='{{.data.bootstrapPassword|base64decode}}{{"\n"}}'
```

2. Reset password:
```bash
# Delete the bootstrap secret to reset
kubectl delete secret bootstrap-secret -n cattle-system

# Restart Rancher
kubectl rollout restart deployment/rancher -n cattle-system

# New password will be generated
```

### Rancher Stuck on "Waiting for server to finish provisioning"

**Symptoms:**
- UI shows loading spinner indefinitely

**Solutions:**

1. Check pod logs:
```bash
kubectl logs -n cattle-system deployment/rancher -f
```

2. Restart Rancher:
```bash
kubectl rollout restart deployment/rancher -n cattle-system
```

3. Clear browser cache and cookies

4. Try incognito/private browsing mode

---

## Network Issues

### Services Not Accessible

**Symptoms:**
- LoadBalancer stuck in "Pending"
- Cannot access services

**Solutions:**

1. Use minikube tunnel (for LoadBalancer):
```bash
# In a separate terminal (requires sudo)
minikube tunnel
```

2. Use NodePort instead:
```yaml
apiVersion: v1
kind: Service
metadata:
  name: my-service
spec:
  type: NodePort  # Changed from LoadBalancer
  ports:
  - port: 80
    targetPort: 80
```

3. Use port-forward:
```bash
kubectl port-forward svc/<service-name> 8080:80
```

### Ingress Not Working

**Symptoms:**
- Ingress created but not accessible

**Solutions:**

1. Enable ingress addon:
```bash
minikube addons enable ingress
```

2. Check ingress controller:
```bash
kubectl get pods -n ingress-nginx
```

3. Add entry to /etc/hosts:
```bash
echo "$(minikube ip) myapp.local" | sudo tee -a /etc/hosts
```

4. Test ingress:
```bash
curl http://myapp.local
```

### DNS Resolution Issues

**Symptoms:**
- Pods cannot resolve service names

**Solutions:**

1. Check CoreDNS:
```bash
kubectl get pods -n kube-system -l k8s-app=kube-dns
```

2. Test DNS from pod:
```bash
kubectl run -it --rm debug --image=busybox --restart=Never -- nslookup kubernetes.default
```

3. Restart CoreDNS:
```bash
kubectl rollout restart deployment/coredns -n kube-system
```

---

## Resource Issues

### Out of Memory Errors

**Symptoms:**
```
OOMKilled
Pod evicted
```

**Solutions:**

1. Increase Minikube memory:
```bash
minikube delete
minikube start --memory=12288
```

2. Add resource limits to pods:
```yaml
resources:
  limits:
    memory: "512Mi"
    cpu: "500m"
  requests:
    memory: "256Mi"
    cpu: "250m"
```

3. Check resource usage:
```bash
kubectl top nodes
kubectl top pods --all-namespaces
```

### Disk Space Issues

**Symptoms:**
```
not enough space
Failed to pull image
```

**Solutions:**

1. Check disk usage:
```bash
minikube ssh
df -h
docker system df
```

2. Clean up:
```bash
minikube ssh
docker system prune -a --volumes
```

3. Increase disk size:
```bash
minikube delete
minikube start --disk-size=40g
```

### Pod Pending Due to Insufficient Resources

**Symptoms:**
```
kubectl get pods
# Shows: Pending
kubectl describe pod <pod-name>
# Shows: Insufficient cpu/memory
```

**Solutions:**

1. Scale down other workloads
2. Increase cluster resources
3. Reduce resource requests
4. Add more nodes (in multi-node setup)

---

## Application Issues

### Image Pull Errors

**Symptoms:**
```
ErrImagePull
ImagePullBackOff
```

**Solutions:**

1. Check image name and tag:
```bash
kubectl describe pod <pod-name>
```

2. Pull image manually:
```bash
minikube ssh
docker pull <image-name>
```

3. Use image pull secrets (for private repos):
```bash
kubectl create secret docker-registry regcred \
  --docker-server=<registry> \
  --docker-username=<username> \
  --docker-password=<password>
```

### CrashLoopBackOff

**Symptoms:**
```
Pod repeatedly restarting
```

**Solutions:**

1. Check logs:
```bash
kubectl logs <pod-name> --previous
```

2. Check liveness/readiness probes:
```bash
kubectl describe pod <pod-name>
```

3. Increase timeout/delay:
```yaml
livenessProbe:
  initialDelaySeconds: 60
  periodSeconds: 10
```

4. Debug interactively:
```bash
kubectl debug <pod-name> -it --image=busybox
```

### ConfigMap or Secret Not Found

**Symptoms:**
```
Error: couldn't find key in ConfigMap
```

**Solutions:**

1. Verify resource exists:
```bash
kubectl get configmap -n <namespace>
kubectl get secret -n <namespace>
```

2. Check the key name:
```bash
kubectl describe configmap <name> -n <namespace>
```

3. Ensure same namespace:
```yaml
# Both must be in same namespace
apiVersion: v1
kind: ConfigMap
metadata:
  name: my-config
  namespace: my-app
---
apiVersion: apps/v1
kind: Deployment
metadata:
  namespace: my-app  # Same namespace
```

---

## General Debugging

### Useful Commands

```bash
# Get all resources in namespace
kubectl get all -n <namespace>

# Describe resource for events
kubectl describe <resource-type> <name> -n <namespace>

# View logs
kubectl logs <pod-name> -n <namespace>
kubectl logs <pod-name> -c <container-name>  # For multi-container pods
kubectl logs <pod-name> --previous  # Previous instance

# Execute commands in pod
kubectl exec -it <pod-name> -n <namespace> -- sh
kubectl exec -it <pod-name> -c <container-name> -- sh

# Port forward
kubectl port-forward <pod-name> 8080:80
kubectl port-forward svc/<service-name> 8080:80

# Check resource usage
kubectl top nodes
kubectl top pods -n <namespace>

# Get events
kubectl get events -n <namespace> --sort-by='.lastTimestamp'
kubectl get events --all-namespaces --sort-by='.lastTimestamp'

# Check API resources
kubectl api-resources

# Explain resource fields
kubectl explain pod.spec
kubectl explain deployment.spec.template.spec.containers
```

### Debug Containers

```bash
# Create a debug pod
kubectl run debug --image=nicolaka/netshoot -it --rm -- bash

# Debug a failing pod (ephemeral container)
kubectl debug <pod-name> -it --image=busybox

# Debug node issues
kubectl debug node/<node-name> -it --image=ubuntu
```

### Check Cluster Health

```bash
# Component status
kubectl get cs  # Deprecated in newer versions
kubectl get --raw='/readyz?verbose'

# Node status
kubectl get nodes -o wide
kubectl describe node <node-name>

# Cluster info
kubectl cluster-info
kubectl cluster-info dump > cluster-dump.txt

# API server health
kubectl get --raw /healthz
```

### Rancher-Specific Debugging

```bash
# Rancher logs
kubectl logs -n cattle-system deployment/rancher -f

# Rancher agent logs (on imported clusters)
kubectl logs -n cattle-system deployment/cattle-cluster-agent
kubectl logs -n cattle-system deployment/cattle-node-agent

# Rancher webhooks
kubectl get validatingwebhookconfigurations
kubectl get mutatingwebhookconfigurations

# Rancher CRDs
kubectl get crds | grep cattle

# Rancher settings
kubectl get settings.management.cattle.io
```

---

## Getting Help

### Collect Information

When reporting issues, collect:

```bash
# Cluster info
kubectl version
minikube version
helm version

# Rancher version
kubectl get settings.management.cattle.io server-version -o jsonpath='{.value}'

# Pod status
kubectl get pods --all-namespaces

# Events
kubectl get events --all-namespaces --sort-by='.lastTimestamp' > events.txt

# Logs
kubectl logs -n cattle-system deployment/rancher > rancher.log
```

### Resources

- [Rancher Forums](https://forums.rancher.com/)
- [Rancher Slack](https://slack.rancher.io/)
- [Rancher GitHub Issues](https://github.com/rancher/rancher/issues)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Minikube Issues](https://github.com/kubernetes/minikube/issues)

---

## Complete Reset

If all else fails:

```bash
# Nuclear option - delete everything
minikube delete
docker system prune -a --volumes

# Start fresh
./scripts/start-minikube.sh
./scripts/install-rancher.sh
```
