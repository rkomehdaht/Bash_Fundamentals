# Инструкция по исправлению Tetragon в ArgoCD

## Проблема
Под Tetragon находится в состоянии `CrashLoopBackOff` из-за ошибки RBAC:
```
failed to list *v1.Node: nodes "s-aquila-a-ks-application-nodes-85fc682b-78955-8z2gx" is forbidden: User "system:serviceaccount:devsecops-tetragon:tetragon" cannot list resource "nodes" in API group "" at the cluster scope
```

## Решение

### Вариант 1: Обновление через ArgoCD UI

1. **Откройте ArgoCD UI** и найдите приложение Tetragon
2. **Перейдите в настройки приложения** (App Details → Parameters)
3. **Обновите values.yaml** с содержимым из файла `tetragon-values.yaml`
4. **Синхронизируйте приложение** (Sync)

### Вариант 2: Обновление через ArgoCD CLI

```bash
# Обновите values.yaml в ArgoCD
argocd app set tetragon --values tetragon-values.yaml

# Синхронизируйте приложение
argocd app sync tetragon
```

### Вариант 3: Прямое применение RBAC исправлений

Если у вас есть доступ к кластеру через kubectl:

```bash
# Примените исправления RBAC
kubectl apply -f tetragon-rbac-fix.yaml

# Перезапустите поды
kubectl delete pods -n devsecops-tetragon -l app.kubernetes.io/name=tetragon
```

## Ключевые изменения

### 1. RBAC права
Добавлены необходимые права для сервисного аккаунта `tetragon`:
- Доступ к ресурсам `nodes`, `pods`, `namespaces`
- Доступ к ресурсам `deployments`, `replicasets`
- Доступ к ресурсам `networkpolicies`
- Доступ к ресурсам Cilium (если используется)

### 2. Конфигурация Tetragon
- Включен доступ к Kubernetes API (`enableK8sAPI: true`)
- Настроены правильные права доступа
- Добавлены настройки безопасности

## Проверка исправления

После применения изменений проверьте:

```bash
# Статус подов
kubectl get pods -n devsecops-tetragon

# Логи Tetragon
kubectl logs -n devsecops-tetragon -l app.kubernetes.io/name=tetragon

# Проверка RBAC
kubectl auth can-i list nodes --as=system:serviceaccount:devsecops-tetragon:tetragon
```

## Дополнительные настройки

Если вы используете Cilium, убедитесь, что в values.yaml установлено:
```yaml
tetragon:
  cilium:
    enabled: true
```

## Troubleshooting

Если проблема сохраняется:

1. **Проверьте версию Helm chart** - убедитесь, что используется совместимая версия
2. **Проверьте версию Kubernetes** - некоторые функции могут быть недоступны в старых версиях
3. **Проверьте политики безопасности** - убедитесь, что нет ограничений на уровне Pod Security Policy или Security Context Constraints
4. **Проверьте сетевые политики** - убедитесь, что Tetragon может общаться с API сервером Kubernetes