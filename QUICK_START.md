# Quick Start Guide

## Start Your Kubernetes Cluster

```bash
# 1. Start all VMs
./scripts/start-cluster.sh

# 2. Wait 2-3 minutes, then check status
./scripts/status-cluster.sh

# 3. View control plane console to find IP
tail -f vms/k3s-control-plane/console.log
# Press Ctrl+C to exit

# 4. SSH into control plane (replace <IP> with actual IP)
ssh -i ~/.ssh/k3s-vm ubuntu@<CONTROL_PLANE_IP>

# 5. Get the cluster token
cat ~/node-token
# Copy this token

# 6. Exit control plane
exit

# 7. SSH into worker 1 (find IP from console log)
ssh -i ~/.ssh/k3s-vm ubuntu@<WORKER_1_IP>
./join-cluster.sh <CONTROL_PLANE_IP> <TOKEN>
exit

# 8. SSH into worker 2
ssh -i ~/.ssh/k3s-vm ubuntu@<WORKER_2_IP>
./join-cluster.sh <CONTROL_PLANE_IP> <TOKEN>
exit

# 9. Copy kubeconfig to your host
scp -i ~/.ssh/k3s-vm ubuntu@<CONTROL_PLANE_IP>:~/kubeconfig ./kubeconfig

# 10. Update kubeconfig with control plane IP
sed -i '' "s/127.0.0.1/<CONTROL_PLANE_IP>/g" kubeconfig

# 11. Use kubectl
export KUBECONFIG=$(pwd)/kubeconfig
kubectl get nodes
kubectl get pods -A
```

## Stop Your Cluster

```bash
./scripts/stop-cluster.sh
```

## Common Commands

```bash
# Check cluster status
./scripts/status-cluster.sh

# View logs
tail -f vms/k3s-control-plane/console.log

# SSH into any VM
ssh -i ~/.ssh/k3s-vm ubuntu@<VM_IP>

# Deploy an app
kubectl create deployment nginx --image=nginx
kubectl expose deployment nginx --port=80 --type=NodePort
kubectl get services
```

## Troubleshooting

If VMs don't start:
```bash
# Check vfkit logs
tail -f vms/k3s-control-plane/vfkit.log

# Ensure no other VMs are running
./scripts/status-cluster.sh
```

If k3s doesn't install:
```bash
# SSH into VM and check
ssh -i ~/.ssh/k3s-vm ubuntu@<VM_IP>
sudo systemctl status k3s
sudo journalctl -u k3s -f
```

For more details, see README.md
