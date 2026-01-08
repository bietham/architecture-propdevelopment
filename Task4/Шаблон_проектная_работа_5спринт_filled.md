# Задание 4 — RBAC для Kubernetes (PropDevelopment)

Ниже заполнена таблица ролей по шаблону.  
Логика разграничения: **по доменам компании → по namespace в Kubernetes**.

**Соответствие доменов и namespace:**
- `sales` — группа сервисов для продаж (витрина/тур/сделка/CRM клиентов)
- `tenant` — группа сервисов ЖКУ (витрина собственников/tenant-core/CRM собственников)
- `finance` — финансы (accountant-service)
- `data` — дата (DWH/хранилище/BI)

**Группы пользователей:**
- `pd-readers` — только просмотр (менеджеры, бизнес‑аналитики, владельцы продуктов)
- `{sales,tenant,finance,data}-ops` — настройка ресурсов в своём домене (DevOps/эксплуатация домена)
- `pd-security` — привилегированная группа (ИБ), доступ к секретам (минимально необходимый)

| Роль | Права роли | Группы пользователей |
| --- | --- | --- |
| `pd-viewer` (ClusterRole) | Только чтение (**get/list/watch**) большинства ресурсов кластера (pods, deployments, services, ingresses, configmaps, events, namespaces и т.д.). **Без доступа к secrets.** | `pd-readers` (PO/BA/менеджеры). Дополнительно можно дать `pd-security` для удобства расследований. |
| `pd-operator` (ClusterRole, namespaced через RoleBinding) | Управление ресурсами **в своём namespace**: create/update/patch/delete/get/list/watch deployments/statefulsets/daemonsets/jobs/cronjobs/services/ingresses/configmaps/pvc/pods. Разрешены `pods/log`, `pods/exec`, `portforward`. **Secrets запрещены.** | `sales-ops` (эксплуатация продаж), `tenant-ops` (эксплуатация ЖКУ), `finance-ops`, `data-ops`. |
| `pd-secret-reader` (Role в каждом namespace) | Чтение секретов (**get/list/watch secrets**) в заданных namespace. Роль создаётся отдельной Role в каждом namespace, чтобы можно было ограничивать охват. | `pd-security` (специалист ИБ). |

