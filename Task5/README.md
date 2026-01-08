# Task5 — Разграничение трафика NetworkPolicy

Файлы:
- `01_deploy_services.sh` — разворачивает 4 сервиса по заданию + 1 изолированный
- `02_apply_network_policies.sh` — применяет NetworkPolicy
- `default-deny-ingress.yaml` — default deny ingress в namespace
- `non-admin-api-allow.yaml` — allow между front-end и back-end-api (в обе стороны)
- `admin-api-allow.yaml` — allow между admin-front-end и admin-back-end-api (в обе стороны)
- `isolated-deny-ingress.yaml` — запрет входящего трафика к isolated-app
- `verification.md` — команды проверки (wget)

Запуск:
```bash
bash 01_deploy_services.sh
bash 02_apply_network_policies.sh
```
