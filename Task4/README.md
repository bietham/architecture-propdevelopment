# Task4 — RBAC для Kubernetes (Minikube)

## Что внутри
- `Шаблон_проектная_работа_5спринт_filled.md` — заполненная таблица ролей/прав/групп
- `03_create_users.sh` — создание пользователей (сертификаты + kubeconfig)
- `04_create_roles.sh` — создание namespace и ролей (ClusterRole/Role)
- `05_bind_users_to_roles.sh` — привязки групп к ролям (RoleBinding/ClusterRoleBinding)

## Как прогнать 
1) Запустить minikube:
```bash
minikube start
kubectl get nodes
```

2) Создать роли:
```bash
bash 04_create_roles.sh
```

3) Создать пользователей:
```bash
bash 03_create_users.sh
```

4) Привязать роли:
```bash
bash 05_bind_users_to_roles.sh
```

## Проверки
```bash
# viewer
KUBECONFIG=./users/alice-reader/kubeconfig_alice-reader.yaml kubectl get pods -A
KUBECONFIG=./users/alice-reader/kubeconfig_alice-reader.yaml kubectl get secrets -n sales
# ожидается: Forbidden

# operator (sales)
KUBECONFIG=./users/bob-sales-ops/kubeconfig_bob-sales-ops.yaml kubectl -n sales get deploy
KUBECONFIG=./users/bob-sales-ops/kubeconfig_bob-sales-ops.yaml kubectl -n sales create configmap demo --from-literal=a=b
KUBECONFIG=./users/bob-sales-ops/kubeconfig_bob-sales-ops.yaml kubectl -n sales get secrets
# ожидается: Forbidden

# security
KUBECONFIG=./users/carol-security/kubeconfig_carol-security.yaml kubectl -n sales get secrets
```
