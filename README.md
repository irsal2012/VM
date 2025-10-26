# Kubernetes Cluster on macOS Hypervisor.framework

This project sets up a multi-node Kubernetes cluster using macOS's native Hypervisor.framework via vfkit, with k3s as the Kubernetes distribution.

## Architecture

- **Control Plane**: 1 VM running k3s server (4GB RAM, 2 vCPUs, 20GB disk)
- **Workers**: 2 VMs running k3s agents (4GB RAM each, 2 vCPUs each, 20GB disk each)
- **Total Resources**: 12GB RAM, 6 vCPUs, 60GB disk
- **OS**: Ubuntu 22.04 ARM64
- **Networking**: NAT (local access only)

## Prerequisites

- macOS 15.3.1+ on Apple Silicon
- Homebrew installed
- At least 16GB RAM (12GB for VMs + 4GB for host)
- At least 70GB free disk space

## Installation

All required tools have been installed:
- ✅ vfkit (Hypervisor.framework wrapper)
- ✅ qemu (for disk image management)
- ✅ kubectl (already available on your system)

## Quick Start

### 1. Start the Cluster

```bash
./scripts/start-cluster.sh
```

This will:
- Start the control plane VM
- Wait 30 seconds
- Start both worker VMs

### 2. Wait for Initialization

Wait 2-3 minutes for:
- Cloud-init to complete
- k3s to install on all nodes
- VMs to be ready for SSH access

### 3. Check VM Status

```bash
./scripts/status-cluster.sh
```

### 4. Get Control Plane IP and Token

Check the console log to find the control plane IP:

```bash
tail -f vms/k3s-control-plane/console.log
```

Look for lines showing the IP address, or SSH into the VM:

```bash
# Find the IP from console log, then:
ssh -i ~/.ssh/k3s-vm ubuntu@<CONTROL_PLANE_IP>

# Once logged in, get the token:
cat ~/node-token
```

### 5. Join Workers to Cluster

SSH into each worker and run the join script:

```bash
# Worker 1
ssh -i ~/.ssh/k3s-vm ubuntu@<WORKER_1_IP>
./join-cluster.sh <CONTROL_PLANE_IP> <TOKEN>

# Worker 2
ssh -i ~/.ssh/k3s-vm ubuntu@<WORKER_2_IP>
./join-cluster.sh <CONTROL_PLANE_IP> <TOKEN>
```

### 6. Configure kubectl on Host

Copy the kubeconfig from the control plane:

```bash
scp -i ~/.ssh/k3s-vm ubuntu@<CONTROL_PLANE_IP>:~/kubeconfig ./kubeconfig
```

Set the KUBECONFIG environment variable:

```bash
export KUBECONFIG=$(pwd)/kubeconfig
```

Update the server address in kubeconfig to use the control plane IP:

```bash
# Edit kubeconfig and replace 127.0.0.1 with the actual control plane IP
sed -i '' "s/127.0.0.1/<CONTROL_PLANE_IP>/g" kubeconfig
```

### 7. Verify Cluster

```bash
kubectl get nodes
kubectl get pods -A
```

You should see 3 nodes (1 control-plane, 2 workers) in Ready state.

## Management Scripts

### Start/Stop Individual VMs

```bash
# Start control plane
./scripts/start-control-plane.sh

# Start a worker (1 or 2)
./scripts/start-worker.sh 1
./scripts/start-worker.sh 2

# Stop any VM
./scripts/stop-vm.sh k3s-control-plane
./scripts/stop-vm.sh k3s-worker-1
./scripts/stop-vm.sh k3s-worker-2
```

### Start/Stop Entire Cluster

```bash
# Start all VMs
./scripts/start-cluster.sh

# Stop all VMs
./scripts/stop-cluster.sh

# Check status
./scripts/status-cluster.sh
```

## Project Structure

```
/Users/irsalimran/Desktop/VM/
├── images/
│   └── ubuntu-22.04-server-cloudimg-arm64.img  # Base Ubuntu cloud image
├── vms/
│   ├── k3s-control-plane/
│   │   ├── cloud-init/                          # Cloud-init configs
│   │   │   ├── meta-data
│   │   │   ├── user-data
│   │   │   └── network-config
│   │   ├── disk.img                             # VM disk (20GB)
│   │   ├── efi-vars.fd                          # EFI variables
│   │   ├── console.log                          # VM console output
│   │   ├── vfkit.log                            # vfkit logs
│   │   └── vm.pid                               # Process ID
│   ├── k3s-worker-1/                            # Same structure
│   └── k3s-worker-2/                            # Same structure
├── scripts/
│   ├── start-control-plane.sh
│   ├── start-worker.sh
│   ├── start-cluster.sh
│   ├── stop-vm.sh
│   ├── stop-cluster.sh
│   └── status-cluster.sh
├── kubeconfig                                    # Kubernetes config (after setup)
└── README.md
```

## SSH Access

SSH key location: `~/.ssh/k3s-vm`

```bash
# SSH into any VM
ssh -i ~/.ssh/k3s-vm ubuntu@<VM_IP>
```

## Troubleshooting

### View VM Console Logs

```bash
tail -f vms/k3s-control-plane/console.log
tail -f vms/k3s-worker-1/console.log
tail -f vms/k3s-worker-2/console.log
```

### View vfkit Logs

```bash
tail -f vms/k3s-control-plane/vfkit.log
tail -f vms/k3s-worker-1/vfkit.log
tail -f vms/k3s-worker-2/vfkit.log
```

### VM Won't Start

1. Check if another VM is using the same resources
2. Ensure you have enough RAM available
3. Check vfkit logs for errors
4. Try stopping and restarting the VM

### Can't SSH into VM

1. Wait 1-2 minutes for cloud-init to complete
2. Check console log for IP address
3. Verify SSH key permissions: `chmod 600 ~/.ssh/k3s-vm`
4. Check if VM is actually running: `./scripts/status-cluster.sh`

### k3s Not Installing

1. Check console log for cloud-init errors
2. Verify internet connectivity from VM
3. SSH into VM and check: `sudo systemctl status k3s`

### Workers Won't Join Cluster

1. Verify control plane is running and k3s is active
2. Check token is correct: `cat ~/node-token` on control plane
3. Verify network connectivity between VMs
4. Check worker logs: `sudo journalctl -u k3s-agent -f`

## Resource Usage

- **Disk**: ~65GB total (60GB for VMs + 5GB for images)
- **RAM**: 12GB dedicated to VMs
- **CPU**: 6 vCPUs allocated

## Cleanup

To completely remove the cluster:

```bash
# Stop all VMs
./scripts/stop-cluster.sh

# Remove all VM data (optional)
rm -rf vms/*/disk.img vms/*/efi-vars.fd vms/*/*.log vms/*/*.pid

# Remove downloaded images (optional)
rm -rf images/

# Remove SSH key (optional)
rm ~/.ssh/k3s-vm ~/.ssh/k3s-vm.pub
```

## Technical Details

### Hypervisor.framework

This setup uses macOS's native Hypervisor.framework through vfkit, which provides:
- Native virtualization on Apple Silicon
- Better performance than traditional hypervisors
- Lower resource overhead
- Direct integration with macOS

### k3s

k3s is a lightweight Kubernetes distribution that:
- Uses ~40MB binary (vs 1GB+ for full Kubernetes)
- Includes all necessary components
- Perfect for development and edge computing
- Fully compatible with standard Kubernetes

### Cloud-init

Cloud-init handles VM initialization:
- User creation and SSH key setup
- Package installation
- k3s installation and configuration
- Network configuration

## Next Steps

- Deploy applications: `kubectl apply -f your-app.yaml`
- Install Helm: `brew install helm`
- Add ingress controller
- Set up persistent storage
- Configure monitoring (Prometheus/Grafana)
- Add more worker nodes if needed

## Support

For issues or questions:
- Check console logs first
- Verify all prerequisites are met
- Ensure sufficient system resources
- Review cloud-init logs: `sudo cat /var/log/cloud-init-output.log`
