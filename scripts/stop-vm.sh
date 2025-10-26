#!/bin/bash
set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <vm-name>"
    echo "Example: $0 k3s-control-plane"
    echo "         $0 k3s-worker-1"
    exit 1
fi

VM_NAME=$1
VM_DIR="$(cd "$(dirname "$0")/.." && pwd)/vms/${VM_NAME}"
PID_FILE="${VM_DIR}/vm.pid"

if [ ! -f "$PID_FILE" ]; then
    echo "Error: PID file not found. VM may not be running."
    exit 1
fi

PID=$(cat "$PID_FILE")

if ! ps -p "$PID" > /dev/null 2>&1; then
    echo "VM process not found. Cleaning up PID file."
    rm -f "$PID_FILE"
    exit 0
fi

echo "Stopping ${VM_NAME} (PID: $PID)..."
kill "$PID"

# Wait for process to terminate
for i in {1..30}; do
    if ! ps -p "$PID" > /dev/null 2>&1; then
        echo "${VM_NAME} stopped successfully"
        rm -f "$PID_FILE"
        exit 0
    fi
    sleep 1
done

# Force kill if still running
if ps -p "$PID" > /dev/null 2>&1; then
    echo "Force killing ${VM_NAME}..."
    kill -9 "$PID"
    sleep 2
fi

rm -f "$PID_FILE"
echo "${VM_NAME} stopped"
