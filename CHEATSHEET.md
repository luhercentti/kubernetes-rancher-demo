# Rancher + Kubernetes Cheat Sheet

Quick reference for common commands and operations.

## Setup Commands

```bash
# Install dependencies
./scripts/install-dependencies.sh

# Start Minikube
./scripts/start-minikube.sh

# Install Rancher
./scripts/install-rancher.sh

# Access Rancher via port-forward
./scripts/port-forward-rancher.sh

# Cleanup everything
./scripts/cleanup.sh
```

## Rancher Access

```bash
# Get Rancher URL
echo "https://$(minikube ip).sslip.io"

# Get admin password
kubectl get secret --namespace cattle-system bootstrap-secret \
  -o go-template='{{.data.bootstrapPassword|base64decode}}{{"\n"}}'

# Port forward (alternative access)
kubectl -n cattle-system port-forward svc/rancher 8443:443
```

## Minikube Commands

```bash
# Start/Stop
minikube start
minikube stop
minikube delete

# Status
minikube status
minikube ip
minikube version

# Access cluster
minikube ssh
minikube dashboard

# Addons
minikube addons list
minikube addons enable <addon>
minikube addons disable <addon>

# Service access
minikube service <service-name> -n <namespace>
minikube tunnel  # For LoadBalancer services
```

## kubectl Basics

```bash
# Cluster info
kubectl version
kubectl cluster-info
kubectl get nodes
kubectl top nodes

# Contexts
kubectl config get-contexts
kubectl config use-context <context>
kubectl config current-context

# Namespaces
kubectl get namespaces
kubectl create namespace <name>
kubectl delete namespace <name>
```

## Workloads

```bash
# Deployments
kubectl get deployments -n <namespace>
kubectl describe deployment <name> -n <namespace>
kubectl create deployment <name> --image=<image> -n <namespace>
kubectl scale deployment <name> --replicas=3 -n <namespace>
kubectl delete deployment <name> -n <namespace>

# Pods
kubectl get pods -n <namespace>
kubectl get pods --all-namespaces
kubectl describe pod <name> -n <namespace>
kubectl logs <pod-name> -n <namespace>
kubectl logs <pod-name> -n <namespace> --follow
kubectl logs <pod-name> -n <namespace> --previous
kubectl exec -it <pod-name> -n <namespace> -- sh
kubectl delete pod <pod-name> -n <namespace>

# StatefulSets
kubectl get statefulsets -n <namespace>
kubectl scale statefulset <name> --replicas=3 -n <namespace>

# DaemonSets
kubectl get daemonsets -n <namespace>

# Jobs & CronJobs
kubectl get jobs -n <namespace>
kubectl get cronjobs -n <namespace>
```

## Services & Networking

```bash
# Services
kubectl get services -n <namespace>
kubectl get svc -n <namespace>
kubectl describe service <name> -n <namespace>
kubectl expose deployment <name> --port=80 --type=LoadBalancer

# Ingress
kubectl get ingress -n <namespace>
kubectl describe ingress <name> -n <namespace>

# Network Policies
kubectl get networkpolicies -n <namespace>

# Port Forward
kubectl port-forward pod/<pod-name> 8080:80 -n <namespace>
kubectl port-forward svc/<service-name> 8080:80 -n <namespace>
kubectl port-forward deployment/<name> 8080:80 -n <namespace>
```

## Configuration

```bash
# ConfigMaps
kubectl get configmaps -n <namespace>
kubectl describe configmap <name> -n <namespace>
kubectl create configmap <name> --from-file=<file> -n <namespace>
kubectl create configmap <name> --from-literal=key=value -n <namespace>

# Secrets
kubectl get secrets -n <namespace>
kubectl describe secret <name> -n <namespace>
kubectl create secret generic <name> --from-literal=key=value -n <namespace>
kubectl create secret docker-registry <name> \
  --docker-server=<server> \
  --docker-username=<user> \
  --docker-password=<pass>
```

## Storage

```bash
# PersistentVolumes
kubectl get pv
kubectl describe pv <name>

# PersistentVolumeClaims
kubectl get pvc -n <namespace>
kubectl describe pvc <name> -n <namespace>

# StorageClasses
kubectl get storageclasses
kubectl get sc
```

## Resource Management

```bash
# Apply/Create/Delete
kubectl apply -f <file.yaml>
kubectl apply -f <directory>/
kubectl create -f <file.yaml>
kubectl delete -f <file.yaml>

# Get resources
kubectl get all -n <namespace>
kubectl get <resource> -n <namespace>
kubectl get <resource> --all-namespaces

# Edit resources
kubectl edit <resource> <name> -n <namespace>

# Patch resources
kubectl patch deployment <name> -p '{"spec":{"replicas":5}}' -n <namespace>

# Label resources
kubectl label pod <name> app=myapp -n <namespace>
kubectl label pod <name> app- -n <namespace>  # Remove label
```

## Monitoring & Debugging

```bash
# Resource usage
kubectl top nodes
kubectl top pods -n <namespace>

# Events
kubectl get events -n <namespace>
kubectl get events --all-namespaces --sort-by='.lastTimestamp'

# Logs
kubectl logs <pod-name> -n <namespace>
kubectl logs -f <pod-name> -n <namespace>  # Follow
kubectl logs <pod-name> -c <container> -n <namespace>  # Multi-container
kubectl logs deployment/<name> -n <namespace>
kubectl logs --previous <pod-name> -n <namespace>  # Previous instance

# Describe (shows events)
kubectl describe <resource> <name> -n <namespace>

# Exec into pod
kubectl exec -it <pod-name> -n <namespace> -- /bin/sh
kubectl exec -it <pod-name> -n <namespace> -- /bin/bash

# Debug
kubectl debug <pod-name> -it --image=busybox -n <namespace>
kubectl run debug --image=nicolaka/netshoot -it --rm -- bash
```

## Helm Commands

```bash
# Repo management
helm repo add <name> <url>
helm repo update
helm repo list
helm repo remove <name>

# Search
helm search repo <keyword>
helm search hub <keyword>

# Install
helm install <release-name> <chart> -n <namespace>
helm install <release-name> <chart> --values values.yaml
helm install <release-name> <chart> --set key=value

# Upgrade
helm upgrade <release-name> <chart> -n <namespace>
helm upgrade --install <release-name> <chart>  # Install if not exists

# List releases
helm list -n <namespace>
helm list --all-namespaces

# Status
helm status <release-name> -n <namespace>

# History
helm history <release-name> -n <namespace>

# Rollback
helm rollback <release-name> <revision> -n <namespace>

# Uninstall
helm uninstall <release-name> -n <namespace>

# Get values
helm get values <release-name> -n <namespace>
helm get manifest <release-name> -n <namespace>
```

## Rancher-Specific

```bash
# Rancher logs
kubectl logs -n cattle-system deployment/rancher

# Rancher version
kubectl get settings.management.cattle.io server-version -o jsonpath='{.value}'

# Restart Rancher
kubectl rollout restart deployment/rancher -n cattle-system

# Rancher webhooks
kubectl get validatingwebhookconfigurations
kubectl get mutatingwebhookconfigurations

# Rancher CRDs
kubectl get crds | grep cattle

# Fleet (GitOps)
kubectl get gitrepo -n fleet-default
kubectl get clusters -n fleet-default
```

## YAML Templates

### Deployment
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: myapp
  namespace: default
spec:
  replicas: 3
  selector:
    matchLabels:
      app: myapp
  template:
    metadata:
      labels:
        app: myapp
    spec:
      containers:
      - name: myapp
        image: nginx:latest
        ports:
        - containerPort: 80
        resources:
          requests:
            memory: "64Mi"
            cpu: "100m"
          limits:
            memory: "128Mi"
            cpu: "200m"
```

### Service
```yaml
apiVersion: v1
kind: Service
metadata:
  name: myapp
  namespace: default
spec:
  type: LoadBalancer  # or ClusterIP, NodePort
  selector:
    app: myapp
  ports:
  - protocol: TCP
    port: 80
    targetPort: 80
```

### Ingress
```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: myapp
  namespace: default
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  ingressClassName: nginx
  rules:
  - host: myapp.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: myapp
            port:
              number: 80
```

### ConfigMap
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: myconfig
  namespace: default
data:
  key1: value1
  config.yaml: |
    setting1: value1
    setting2: value2
```

### Secret
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: mysecret
  namespace: default
type: Opaque
stringData:
  username: admin
  password: secret123
```

## Quick Reference

### Resource Short Names
```
pods = po
services = svc
deployments = deploy
replicasets = rs
statefulsets = sts
daemonsets = ds
configmaps = cm
secrets
persistentvolumes = pv
persistentvolumeclaims = pvc
namespaces = ns
nodes = no
```

### Common Label Selectors
```bash
kubectl get pods -l app=myapp
kubectl get pods -l app=myapp,version=v1
kubectl get pods -l 'app in (myapp,yourapp)'
kubectl get pods -l app!=myapp
```

### Output Formats
```bash
kubectl get pods -o wide
kubectl get pods -o yaml
kubectl get pods -o json
kubectl get pods -o name
kubectl get pods -o jsonpath='{.items[*].metadata.name}'
```

### Useful Aliases
```bash
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kgd='kubectl get deployments'
alias kga='kubectl get all'
alias kaf='kubectl apply -f'
alias kdf='kubectl delete -f'
alias kdp='kubectl describe pod'
alias kl='kubectl logs'
alias kx='kubectl exec -it'
```

## Tips & Tricks

```bash
# Get all resources in a namespace
kubectl get all -n <namespace>

# Watch resources (-w flag)
kubectl get pods -n <namespace> -w

# JSON Path examples
kubectl get pods -o jsonpath='{.items[*].metadata.name}'
kubectl get nodes -o jsonpath='{.items[*].status.addresses[?(@.type=="InternalIP")].address}'

# Delete all pods in namespace
kubectl delete pods --all -n <namespace>

# Force delete stuck pod
kubectl delete pod <name> -n <namespace> --grace-period=0 --force

# Copy files to/from pod
kubectl cp <pod-name>:/path/to/file ./local-file -n <namespace>
kubectl cp ./local-file <pod-name>:/path/to/file -n <namespace>

# Run one-off commands
kubectl run tmp-shell --rm -i --tty --image=alpine -- /bin/sh

# Get pod on specific node
kubectl get pods --all-namespaces -o wide --field-selector spec.nodeName=<node-name>
```
