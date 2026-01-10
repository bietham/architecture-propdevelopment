#!/usr/bin/env bash
set -euo pipefail

# Task5: развернуть 5 pod+service (4 требуемых + 1 изолированный) в одном namespace
NS="task5"

kubectl get ns "${NS}" >/dev/null 2>&1 || kubectl create ns "${NS}"

# 4 сервиса по заданию
kubectl -n "${NS}" run front-end-app --image=nginx --labels role=front-end --expose --port 80
kubectl -n "${NS}" run back-end-api-app --image=nginx --labels role=back-end-api --expose --port 80
kubectl -n "${NS}" run admin-front-end-app --image=nginx --labels role=admin-front-end --expose --port 80
kubectl -n "${NS}" run admin-back-end-api-app --image=nginx --labels role=admin-back-end-api --expose --port 80

# Новый сервис, который нужно изолировать
kubectl -n "${NS}" run isolated-app --image=nginx --labels role=isolated --expose --port 80

echo
echo "Pods:"
kubectl -n "${NS}" get pods -o wide
echo
echo "Services:"
kubectl -n "${NS}" get svc -o wide
