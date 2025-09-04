#!/bin/bash

# Скрипт для исправления RBAC проблем с Tetragon
# Использование: ./fix-tetragon-rbac.sh

set -e

echo "🔧 Исправление RBAC проблем с Tetragon..."

# Проверяем, что kubectl доступен
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl не найден. Установите kubectl и настройте доступ к кластеру."
    exit 1
fi

# Проверяем подключение к кластеру
if ! kubectl cluster-info &> /dev/null; then
    echo "❌ Не удается подключиться к кластеру. Проверьте конфигурацию kubectl."
    exit 1
fi

echo "✅ Подключение к кластеру установлено"

# Применяем исправления RBAC
echo "📝 Применение исправлений RBAC..."
kubectl apply -f tetragon-rbac-fix.yaml

# Проверяем, что сервисный аккаунт создан
echo "🔍 Проверка сервисного аккаунта..."
kubectl get serviceaccount tetragon -n devsecops-tetragon

# Проверяем ClusterRoleBinding
echo "🔍 Проверка ClusterRoleBinding..."
kubectl get clusterrolebinding tetragon-binding

# Перезапускаем поды Tetragon для применения изменений
echo "🔄 Перезапуск подов Tetragon..."
kubectl delete pods -n devsecops-tetragon -l app.kubernetes.io/name=tetragon

# Ждем, пока поды перезапустятся
echo "⏳ Ожидание перезапуска подов..."
sleep 30

# Проверяем статус подов
echo "📊 Статус подов Tetragon:"
kubectl get pods -n devsecops-tetragon -l app.kubernetes.io/name=tetragon

# Проверяем логи
echo "📋 Логи Tetragon (последние 20 строк):"
kubectl logs -n devsecops-tetragon -l app.kubernetes.io/name=tetragon --tail=20

echo "✅ Исправления применены!"
echo ""
echo "📋 Следующие шаги:"
echo "1. Проверьте статус подов: kubectl get pods -n devsecops-tetragon"
echo "2. Проверьте логи: kubectl logs -n devsecops-tetragon -l app.kubernetes.io/name=tetragon"
echo "3. Если проблема сохраняется, проверьте конфигурацию Helm chart в ArgoCD"