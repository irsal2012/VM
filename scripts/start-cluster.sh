#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Starting Kubernetes cluster..."
echo ""

# Start control plane
echo "=== Starting Control Plane ==="
"${SCRIPT_DIR}/start-control-plane.sh"
echo ""

echo "Waiting 30 seconds before starting workers..."
sleep 30

# Start workers
echo "=== Starting Worker 1 ==="
"${SCRIPT_DIR}/start-worker.sh" 1
echo ""

echo "Waiting 5 seconds..."
sleep 5

echo "=== Starting Worker 2 ==="
"${SCRIPT_DIR}/start-worker.sh" 2
echo ""

echo "=== Cluster VMs Started ==="
echo ""
echo "Next steps:"
echo "1. Wait 2-3 minutes for control plane to complete k3s installation"
echo "2. Get control plane IP and token:"
echo "   ssh -i ~/.ssh/k3s-vm ubuntu@<CONTROL_PLANE_IP>"
echo "   cat ~/node-token"
echo "3. SSH into each worker and join the cluster:"
echo "   ssh -i ~/.ssh/k3s-vm ubuntu@<WORKER_IP>"
echo "   ./join-cluster.sh <CONTROL_PLANE_IP> <TOKEN>"
echo "4. Copy kubeconfig from control plane:"
echo "   scp -i ~/.ssh/k3s-vm ubuntu@<CONTROL_PLANE_IP>:~/kubeconfig ./kubeconfig"
echo "5. Use kubectl:"
echo "   export KUBECONFIG=./kubeconfig"
echo "   kubectl get nodes"
