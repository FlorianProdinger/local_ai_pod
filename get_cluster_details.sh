#!/usr/bin/env bash

set -euo pipefail

echo "=========================================="
echo " 1. STORAGE CLASSES"
echo "=========================================="
kubectl get storageclasses -o custom-columns="NAME:.metadata.name,PROVISIONER:.provisioner,DEFAULT:.metadata.annotations.storageclass\.kubernetes\.io/is-default-class,RECLAIMPOLICY:.reclaimPolicy" 2>/dev/null || echo "No StorageClasses found or insufficient permissions."

echo -e "\n=========================================="
echo " 2. NODE ARCHITECTURE & CAPACITY"
echo "=========================================="
kubectl get nodes -o custom-columns="NAME:.metadata.name,STATUS:.status.conditions[?(@.type=='Ready')].status,ARCH:.status.nodeInfo.architecture,CPU:.status.capacity.cpu,MEMORY:.status.capacity.memory"

echo -e "\n=========================================="
echo " 3. GPU PRESENCE"
echo "=========================================="
GPU_NODES=$(kubectl get nodes -o jsonpath='{range .items[*]}{.metadata.name}{"\tNVIDIA: "}{.status.capacity.nvidia\.com/gpu}{"\tAMD: "}{.status.capacity.amd\.com/gpu}{"\n"}{end}' | grep -v -E "NVIDIA:\s+AMD:\s*$" || true)

if [ -z "$GPU_NODES" ]; then
  echo "No GPUs detected (nvidia.com/gpu or amd.com/gpu capacity)."
else
  echo "$GPU_NODES"
fi

echo -e "\n=========================================="
echo " 4. CURRENT NAMESPACE & QUOTAS"
echo "=========================================="
CURRENT_NS=$(kubectl config view --minified --output 'jsonpath={..namespace}' 2>/dev/null || true)
CURRENT_NS=${CURRENT_NS:-default}
echo "Active Namespace: $CURRENT_NS"

echo -e "\n--- ResourceQuotas ---"
if ! kubectl get resourcequotas -n "$CURRENT_NS" 2>&1 | grep -q "No resources found"; then
  kubectl get resourcequotas -n "$CURRENT_NS"
else
  echo "No ResourceQuotas defined in '$CURRENT_NS'."
fi

echo -e "\n--- LimitRanges ---"
if ! kubectl get limitranges -n "$CURRENT_NS" 2>&1 | grep -q "No resources found"; then
  kubectl get limitranges -n "$CURRENT_NS"
else
  echo "No LimitRanges defined in '$CURRENT_NS'."
fi