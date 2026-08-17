#!/usr/bin/env bash
set -euo pipefail
echo "=== STORAGE CLASSES ==="
kubectl get sc 2>/dev/null || echo "None"
echo -e "\n=== NODES & ARCH ==="
kubectl get nodes -o custom-columns="NAME:.metadata.name,ARCH:.status.nodeInfo.architecture,CPU:.status.capacity.cpu,MEM:.status.capacity.memory" 2>/dev/null
echo -e "\n=== GPUS ==="
kubectl get nodes -o jsonpath="{range .items[*]}{.metadata.name}{'\t'}{.status.capacity}{'\n'}{end}" 2>/dev/null | grep -E "gpu" || echo "No GPUs detected"
echo -e "\n=== QUOTAS & LIMITS ==="
NS=$(kubectl config view --minified --output 'jsonpath={..namespace}' 2>/dev/null)
NS=${NS:-default}
echo "Namespace: $NS"
kubectl get resourcequotas,limitranges -n "$NS" 2>/dev/null || echo "None"
