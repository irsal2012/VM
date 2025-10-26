#!/bin/bash
set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <worker-number>"
    echo "Example: $0 1"
    exit 1
fi

WORKER_NUM=$1
VM_NAME="k3s-worker-${WORKER_NUM}"
VM_DIR="$(cd "$(dirname "$0")/.." && pwd)/vms/${VM_NAME}"
CLOUD_INIT_DIR="${VM_DIR}/cloud-init"
DISK_IMG="${VM_DIR}/disk.img"
EFI_VARS="${VM_DIR}/efi-vars.fd"
CONSOLE_LOG="${VM_DIR}/console.log"
PID_FILE="${VM_DIR}/vm.pid"

# Check if VM directory exists
if [ ! -d "$VM_DIR" ]; then
    echo "Error: VM directory not found: $VM_DIR"
    exit 1
fi

# Check if VM is already running
if [ -f "$PID_FILE" ]; then
    PID=$(cat "$PID_FILE")
    if ps -p "$PID" > /dev/null 2>&1; then
        echo "${VM_NAME} is already running (PID: $PID)"
        exit 1
    fi
fi

# Calculate MAC address (increment last byte)
MAC_LAST_BYTE=$((0x56 + WORKER_NUM))
MAC=$(printf "52:54:00:12:34:%02x" $MAC_LAST_BYTE)

echo "Starting ${VM_NAME}..."

# Launch vfkit in background
nohup vfkit \
    --cpus 2 \
    --memory 4096 \
    --bootloader efi,variable-store="${EFI_VARS}",create \
    --device virtio-blk,path="${DISK_IMG}" \
    --device virtio-net,nat,mac="${MAC}" \
    --device virtio-rng \
    --device virtio-serial,logFilePath="${CONSOLE_LOG}" \
    --device virtio-fs,sharedDir="${CLOUD_INIT_DIR}",mountTag=cidata \
    > "${VM_DIR}/vfkit.log" 2>&1 &

VM_PID=$!
echo $VM_PID > "$PID_FILE"

echo "${VM_NAME} started with PID: $VM_PID"
echo "Console log: ${CONSOLE_LOG}"
echo "vfkit log: ${VM_DIR}/vfkit.log"
echo ""
echo "Wait 1-2 minutes for cloud-init to complete."
echo "Then SSH into the VM: ssh -i ~/.ssh/k3s-vm ubuntu@<VM_IP>"
echo "To join the cluster, run: ./join-cluster.sh <CONTROL_PLANE_IP> <TOKEN>"
