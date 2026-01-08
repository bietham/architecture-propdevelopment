#!/usr/bin/env bash
set -euo pipefail

# Задание 4 / пункт 5: связка пользователей/групп с ролями (RoleBinding/ClusterRoleBinding)
# ВАЖНО: в скрипте предполагается, что группы приходят из сертификатов пользователя (поле O=...):
#   pd-readers, sales-ops, tenant-ops, finance-ops, data-ops, pd-security

cat <<'YAML' | kubectl apply -f -
# 1) Только просмотр по всему кластеру для pd-readers
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: pd-readers-view
subjects:
  - kind: Group
    name: pd-readers
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: pd-viewer
  apiGroup: rbac.authorization.k8s.io
---
# 2) Операторы доменов — pd-operator, но только в своем namespace
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: sales-ops-operator
  namespace: sales
subjects:
  - kind: Group
    name: sales-ops
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: pd-operator
  apiGroup: rbac.authorization.k8s.io
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: tenant-ops-operator
  namespace: tenant
subjects:
  - kind: Group
    name: tenant-ops
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: pd-operator
  apiGroup: rbac.authorization.k8s.io
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: finance-ops-operator
  namespace: finance
subjects:
  - kind: Group
    name: finance-ops
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: pd-operator
  apiGroup: rbac.authorization.k8s.io
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: data-ops-operator
  namespace: data
subjects:
  - kind: Group
    name: data-ops
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: pd-operator
  apiGroup: rbac.authorization.k8s.io
---
# 3) Привилегированная группа ИБ — чтение secrets (Role) в нужных namespace
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: pd-security-secrets-sales
  namespace: sales
subjects:
  - kind: Group
    name: pd-security
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: pd-secret-reader
  apiGroup: rbac.authorization.k8s.io
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: pd-security-secrets-tenant
  namespace: tenant
subjects:
  - kind: Group
    name: pd-security
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: pd-secret-reader
  apiGroup: rbac.authorization.k8s.io
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: pd-security-secrets-finance
  namespace: finance
subjects:
  - kind: Group
    name: pd-security
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: pd-secret-reader
  apiGroup: rbac.authorization.k8s.io
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: pd-security-secrets-data
  namespace: data
subjects:
  - kind: Group
    name: pd-security
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: pd-secret-reader
  apiGroup: rbac.authorization.k8s.io
---
# (Опционально) дать группе ИБ возможность смотреть ресурсы (без secrets это уже есть через secret-reader? нет)
# Поэтому добавляем viewer для pd-security тоже:
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: pd-security-view
subjects:
  - kind: Group
    name: pd-security
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: pd-viewer
  apiGroup: rbac.authorization.k8s.io
YAML

echo "Готово: привязки ролей применены."
