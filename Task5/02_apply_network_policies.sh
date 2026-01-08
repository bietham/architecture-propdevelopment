#!/usr/bin/env bash
set -euo pipefail

NS="task5"

kubectl get ns "${NS}" >/dev/null 2>&1 || kubectl create ns "${NS}"

# Важно: сначала default deny (Ingress), затем точечные allow
kubectl -n "${NS}" apply -f default-deny-ingress.yaml
kubectl -n "${NS}" apply -f non-admin-api-allow.yaml
kubectl -n "${NS}" apply -f admin-api-allow.yaml
kubectl -n "${NS}" apply -f isolated-deny-ingress.yaml

echo
echo "NetworkPolicies:"
kubectl -n "${NS}" get netpol
