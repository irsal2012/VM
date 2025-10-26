#!/bin/bash
set -e

VM_DIR="$(cd "$(dirname "$0")/.." && pwd)/vms/k3s-control-plane"
CLOUD_INIT_DIR="${VM_DIR}/cloud-init"
DISK_IMG="${VM_DIR}/disk.img"
EFI_VARS="${VM_DIR}/efi-vars.fd"
CONSOLE_LOG="${VM_DIR}/console.log"
PID_FILE="${VM_DIR}/vm.pid"

# Check if VM is already running
if [ -f "$PID_FILE" ]; then
    PID=$(cat "$PID_FILE")
    if ps -p "$PID" > /dev/null 2>&1; then
        echo "Control plane VM is already running (PID: $PID)"
        exit 1
    fi
fi

echo "Starting k3s-control-plane VM..."

# Launch vfkit in background
nohup vfkit \
    --cpus 2 \
    --memory 4096 \
    --bootloader efi,variable-store="${EFI_VARS}",create \
    --device virtio-blk,path="${DISK_IMG}" \
    --device virtio-net,nat,mac=52:54:00:12:34:56 \
    --device virtio-rng \
    --device virtio-serial,logFilePath="${CONSOLE_LOG}" \
    --device virtio-fs,sharedDir="${CLOUD_INIT_DIR}",mountTag=cidata \
    > "${VM_DIR}/vfkit.log" 2>&1 &

VM_PID=$!
echo $VM_PID > "$PID_FILE"

echo "Control plane VM started with PID: $VM_PID"
echo "Console log: ${CONSOLE_LOG}"
echo "vfkit log: ${VM_DIR}/vfkit.log"
echo ""
echo "Wait 2-3 minutes for cloud-init to complete and k3s to install."
echo "Then SSH into the VM: ssh -i ~/.ssh/k3s-vm ubuntu@<VM_IP>"
echo "To find the VM IP, check the console log or use: scripts/get-vm-ip.sh k3s-control-plane"
