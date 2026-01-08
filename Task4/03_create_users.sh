#!/usr/bin/env bash
set -euo pipefail

# Задание 4 / пункт 3: скрипт создания пользователей (cert-based auth) для Minikube
# Требования:
#   - установлен kubectl и minikube
#   - запущен minikube
#   - доступны файлы CA minikube: ~/.minikube/ca.crt и ~/.minikube/ca.key

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="${ROOT_DIR}/users"
mkdir -p "${OUT_DIR}"

CA_CRT="${HOME}/.minikube/ca.crt"
CA_KEY="${HOME}/.minikube/ca.key"

if [[ ! -f "${CA_CRT}" || ! -f "${CA_KEY}" ]]; then
  echo "ERROR: не найдены CA-файлы Minikube:"
  echo "  ${CA_CRT}"
  echo "  ${CA_KEY}"
  echo "Запустите minikube и убедитесь, что эти файлы доступны."
  exit 1
fi

CURRENT_CONTEXT="$(kubectl config current-context)"
API_SERVER="$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')"
CLUSTER_NAME="${CURRENT_CONTEXT}"

echo "Using cluster context: ${CLUSTER_NAME}"
echo "API server: ${API_SERVER}"

# Пользователи (минимум 2 по заданию, сделаем 3: viewer, operator, security)
# Формат: "username:group:default_namespace"
USERS=(
  "alice-reader:pd-readers:sales"
  "bob-sales-ops:sales-ops:sales"
  "carol-security:pd-security:sales"
)

for entry in "${USERS[@]}"; do
  IFS=":" read -r USER GROUP NAMESPACE <<< "${entry}"

  USER_DIR="${OUT_DIR}/${USER}"
  mkdir -p "${USER_DIR}"

  KEY="${USER_DIR}/${USER}.key"
  CSR="${USER_DIR}/${USER}.csr"
  CRT="${USER_DIR}/${USER}.crt"
  KCFG="${USER_DIR}/kubeconfig_${USER}.yaml"

  echo
  echo "==> Creating user: ${USER} (group: ${GROUP}, ns: ${NAMESPACE})"

  openssl genrsa -out "${KEY}" 2048 >/dev/null 2>&1
  openssl req -new -key "${KEY}" -out "${CSR}" -subj "/CN=${USER}/O=${GROUP}" >/dev/null 2>&1
  openssl x509 -req -in "${CSR}" -CA "${CA_CRT}" -CAkey "${CA_KEY}" -CAcreateserial -out "${CRT}" -days 3650 -sha256 >/dev/null 2>&1

  # kubeconfig на пользователя
  kubectl config --kubeconfig="${KCFG}" set-cluster "${CLUSTER_NAME}" \
    --server="${API_SERVER}" \
    --certificate-authority="${CA_CRT}" \
    --embed-certs=true >/dev/null

  kubectl config --kubeconfig="${KCFG}" set-credentials "${USER}" \
    --client-certificate="${CRT}" \
    --client-key="${KEY}" \
    --embed-certs=true >/dev/null

  kubectl config --kubeconfig="${KCFG}" set-context "${USER}@${CLUSTER_NAME}" \
    --cluster="${CLUSTER_NAME}" \
    --user="${USER}" \
    --namespace="${NAMESPACE}" >/dev/null

  kubectl config --kubeconfig="${KCFG}" use-context "${USER}@${CLUSTER_NAME}" >/dev/null

  echo "Created: ${KCFG}"
done

echo
echo "Готово. Пример проверки (после применения RBAC):"
echo "  KUBECONFIG=${OUT_DIR}/alice-reader/kubeconfig_alice-reader.yaml kubectl get pods -A"
echo "  KUBECONFIG=${OUT_DIR}/alice-reader/kubeconfig_alice-reader.yaml kubectl get secrets -n sales   # должно быть Forbidden"
echo "  KUBECONFIG=${OUT_DIR}/bob-sales-ops/kubeconfig_bob-sales-ops.yaml kubectl -n sales get deploy"
echo "  KUBECONFIG=${OUT_DIR}/carol-security/kubeconfig_carol-security.yaml kubectl -n sales get secrets"
