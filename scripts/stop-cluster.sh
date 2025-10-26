#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Stopping Kubernetes cluster..."
echo ""

# Stop workers first
echo "=== Stopping Worker 2 ==="
"${SCRIPT_DIR}/stop-vm.sh" k3s-worker-2 || true
echo ""

echo "=== Stopping Worker 1 ==="
"${SCRIPT_DIR}/stop-vm.sh" k3s-worker-1 || true
echo ""

# Stop control plane last
echo "=== Stopping Control Plane ==="
"${SCRIPT_DIR}/stop-vm.sh" k3s-control-plane || true
echo ""

echo "=== Cluster Stopped ==="
