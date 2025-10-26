#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "=== Kubernetes Cluster Status ==="
echo ""

check_vm() {
    local vm_name=$1
    local vm_dir="${PROJECT_DIR}/vms/${vm_name}"
    local pid_file="${vm_dir}/vm.pid"
    
    if [ -f "$pid_file" ]; then
        local pid=$(cat "$pid_file")
        if ps -p "$pid" > /dev/null 2>&1; then
            echo "✓ ${vm_name}: Running (PID: $pid)"
            return 0
        else
            echo "✗ ${vm_name}: Not running (stale PID file)"
            return 1
        fi
    else
        echo "✗ ${vm_name}: Not running"
        return 1
    fi
}

check_vm "k3s-control-plane"
check_vm "k3s-worker-1"
check_vm "k3s-worker-2"

echo ""
echo "To view VM console logs:"
echo "  tail -f vms/k3s-control-plane/console.log"
echo "  tail -f vms/k3s-worker-1/console.log"
echo "  tail -f vms/k3s-worker-2/console.log"
