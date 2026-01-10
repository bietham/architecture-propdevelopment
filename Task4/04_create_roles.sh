#!/usr/bin/env bash
set -euo pipefail

# Задание 4 / пункт 4: скрипт создания ролей (ClusterRole/Role) и namespace

cat <<'YAML' | kubectl apply -f -
apiVersion: v1
kind: Namespace
metadata:
  name: sales
---
apiVersion: v1
kind: Namespace
metadata:
  name: tenant
---
apiVersion: v1
kind: Namespace
metadata:
  name: finance
---
apiVersion: v1
kind: Namespace
metadata:
  name: data
---
# 1) pd-viewer — read-only, без secrets
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: pd-viewer
rules:
  - apiGroups: [""]
    resources: ["pods","pods/log","services","endpoints","events","configmaps","persistentvolumeclaims","namespaces"]
    verbs: ["get","list","watch"]
  - apiGroups: ["apps"]
    resources: ["deployments","statefulsets","daemonsets","replicasets"]
    verbs: ["get","list","watch"]
  - apiGroups: ["batch"]
    resources: ["jobs","cronjobs"]
    verbs: ["get","list","watch"]
  - apiGroups: ["networking.k8s.io"]
    resources: ["ingresses","networkpolicies"]
    verbs: ["get","list","watch"]
  # ВАЖНО: secrets намеренно НЕ включены
---
# 2) pd-operator — управление workload в namespace, без secrets и без RBAC-объектов
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: pd-operator
rules:
  - apiGroups: [""]
    resources: ["pods","pods/log","pods/exec","services","endpoints","events","configmaps","persistentvolumeclaims"]
    verbs: ["get","list","watch","create","update","patch","delete"]
  - apiGroups: ["apps"]
    resources: ["deployments","statefulsets","daemonsets","replicasets"]
    verbs: ["get","list","watch","create","update","patch","delete"]
  - apiGroups: ["batch"]
    resources: ["jobs","cronjobs"]
    verbs: ["get","list","watch","create","update","patch","delete"]
  - apiGroups: ["networking.k8s.io"]
    resources: ["ingresses","networkpolicies"]
    verbs: ["get","list","watch","create","update","patch","delete"]
  - apiGroups: [""]
    resources: ["pods/portforward"]
    verbs: ["create"]
  # ВАЖНО: secrets намеренно НЕ включены, RBAC-объекты (roles/rolebindings) тоже не включены
---
# 3) pd-secret-reader — Role (а не ClusterRole), чтобы можно было ограничивать доступ по namespace
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pd-secret-reader
  namespace: sales
rules:
  - apiGroups: [""]
    resources: ["secrets"]
    verbs: ["get","list","watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pd-secret-reader
  namespace: tenant
rules:
  - apiGroups: [""]
    resources: ["secrets"]
    verbs: ["get","list","watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pd-secret-reader
  namespace: finance
rules:
  - apiGroups: [""]
    resources: ["secrets"]
    verbs: ["get","list","watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pd-secret-reader
  namespace: data
rules:
  - apiGroups: [""]
    resources: ["secrets"]
    verbs: ["get","list","watch"]
YAML

echo "Готово: namespace + роли созданы/обновлены."
