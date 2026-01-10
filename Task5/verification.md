# Task5 — Управление трафиком внутри кластера Kubernetes (NetworkPolicy)

## Namespace
Все ресурсы создаются в `task5`.

## Разворачиваемые сервисы (pod + service)
Команды в скрипте `01_deploy_services.sh` создают 5 pod+service:

1) `front-end-app` с меткой `role=front-end`  
2) `back-end-api-app` с меткой `role=back-end-api`  
3) `admin-front-end-app` с меткой `role=admin-front-end`  
4) `admin-back-end-api-app` с меткой `role=admin-back-end-api`  
5) `isolated-app` с меткой `role=isolated` — **новый сервис, изолированный от других**

## Сетевые политики
- `default-deny-ingress.yaml` — запрещает входящий трафик ко всем pod по умолчанию.
- `non-admin-api-allow.yaml` — разрешает трафик **в обе стороны** между `front-end` и `back-end-api` (на TCP/80).
- `admin-api-allow.yaml` — разрешает трафик **в обе стороны** между `admin-front-end` и `admin-back-end-api` (на TCP/80).
- `isolated-deny-ingress.yaml` — явно запрещает входящий трафик к `role=isolated`.

## Как запустить
```bash
bash 01_deploy_services.sh
bash 02_apply_network_policies.sh
```

## Проверки доступа (как в задании через alpine)

### Проверка: front-end ↔ back-end-api (должно работать)
```bash
kubectl -n task5 run test-fe-$RANDOM --rm -i -t --image=alpine --labels role=front-end -- sh
/ # wget -qO- --timeout=2 http://back-end-api-app
```

```bash
kubectl -n task5 run test-api-$RANDOM --rm -i -t --image=alpine --labels role=back-end-api -- sh
/ # wget -qO- --timeout=2 http://front-end-app
```

### Проверка: admin-front-end ↔ admin-back-end-api (должно работать)
```bash
kubectl -n task5 run test-adm-ui-$RANDOM --rm -i -t --image=alpine --labels role=admin-front-end -- sh
/ # wget -qO- --timeout=2 http://admin-back-end-api-app
```

```bash
kubectl -n task5 run test-adm-api-$RANDOM --rm -i -t --image=alpine --labels role=admin-back-end-api -- sh
/ # wget -qO- --timeout=2 http://admin-front-end-app
```

### Проверка: запреты между “обычной” и “админской” зонами (должно НЕ работать)
```bash
kubectl -n task5 run test-fe2-$RANDOM --rm -i -t --image=alpine --labels role=front-end -- sh
/ # wget -qO- --timeout=2 http://admin-back-end-api-app
```

```bash
kubectl -n task5 run test-adm2-$RANDOM --rm -i -t --image=alpine --labels role=admin-front-end -- sh
/ # wget -qO- --timeout=2 http://back-end-api-app
```

### Проверка: изоляция нового сервиса (isolated-app) — другим нельзя (должно НЕ работать)
```bash
kubectl -n task5 run test-any-$RANDOM --rm -i -t --image=alpine --labels role=front-end -- sh
/ # wget -qO- --timeout=2 http://isolated-app
```
