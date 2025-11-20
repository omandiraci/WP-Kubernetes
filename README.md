# WordPress Kubernetes Manifestoları

Bu dizin, Docker Compose yapılandırmasından dönüştürülmüş Kubernetes manifestolarını içermektedir.

## Dosya Yapısı

- `namespace.yaml` - WordPress için ayrı namespace
- `secrets.yaml` - Veritabanı ve WordPress için gizli bilgiler
- `mysql-pvc.yaml` - MySQL için PersistentVolumeClaim'ler
- `mysql-deployment.yaml` - MySQL Deployment
- `mysql-service.yaml` - MySQL Service
- `wordpress-pvc.yaml` - WordPress için PersistentVolumeClaim'ler
- `wordpress-deployment.yaml` - WordPress Deployment
- `wordpress-service.yaml` - WordPress Service (NodePort)

## Kurulum Adımları

### 1. Secrets Dosyasını Düzenleyin

`secrets.yaml` dosyasındaki değerleri kendi `.env` dosyanızdaki değerlerle güncelleyin:

```yaml
stringData:
  MYSQL_DATABASE: "wordpress"
  MYSQL_USER: "wpuser"
  MYSQL_PASSWORD: "your-secure-password"
  WORDPRESS_DB_HOST: "mysql-service"
  WORDPRESS_DB_USER: "wpuser"
  WORDPRESS_DB_PASSWORD: "your-secure-password"
  WORDPRESS_DB_NAME: "wordpress"
```

### 2. Manifestoları Uygulayın

Tüm manifestoları sırayla uygulayın:

```bash
# Namespace oluştur
kubectl apply -f namespace.yaml

# Secrets oluştur
kubectl apply -f secrets.yaml

# MySQL bileşenlerini dağıt
kubectl apply -f mysql-pvc.yaml
kubectl apply -f mysql-deployment.yaml
kubectl apply -f mysql-service.yaml

# WordPress bileşenlerini dağıt
kubectl apply -f wordpress-pvc.yaml
kubectl apply -f wordpress-deployment.yaml
kubectl apply -f wordpress-service.yaml
```

Veya tüm dosyaları tek komutla uygulayın:

```bash
kubectl apply -f .
```

### 3. Durumu Kontrol Edin

```bash
# Pod'ların durumunu kontrol edin
kubectl get pods -n wordpress

# Servisleri kontrol edin
kubectl get services -n wordpress

# PVC'leri kontrol edin
kubectl get pvc -n wordpress
```

### 4. WordPress'e Erişim

WordPress NodePort servisi olarak yapılandırılmıştır ve 30080 portunda erişilebilir:

```
http://<node-ip>:30080
```

## Notlar

- **Storage Class**: PVC'ler varsayılan storage class'ı kullanır. Özel bir storage class kullanmak isterseniz, PVC dosyalarına `storageClassName` alanını ekleyin.

- **Güvenlik**: 
  - `no-new-privileges` güvenlik özelliği `securityContext` ile uygulanmıştır
  - `tmpfs` mount'ları `emptyDir` volume'ları olarak yapılandırılmıştır

- **Loglar**: 
  - MySQL ve WordPress logları için ayrı PVC'ler oluşturulmuştur
  - Logları görmek için: `kubectl logs -n wordpress <pod-name>`

- **Service Type**: 
  - MySQL: ClusterIP (sadece cluster içinden erişilebilir)
  - WordPress: NodePort (cluster dışından erişilebilir)
  - Production ortamı için LoadBalancer veya Ingress kullanmanız önerilir

## Production için Öneriler

1. **Ingress Kullanın**: NodePort yerine Ingress controller kullanarak SSL/TLS desteği ekleyin
2. **Resource Limits**: Her container için CPU ve memory limit'leri ekleyin
3. **Health Checks**: Liveness ve Readiness probe'ları ayarlayın (WordPress'te mevcut)
4. **Backup**: PVC'ler için düzenli backup stratejisi oluşturun
5. **Secrets Yönetimi**: External Secrets Operator veya Sealed Secrets kullanın
6. **Monitoring**: Prometheus ve Grafana ile monitoring ekleyin
7. **Auto-scaling**: HPA (Horizontal Pod Autoscaler) ekleyin

## Temizleme

Tüm kaynakları silmek için:

```bash
kubectl delete namespace wordpress
```

Bu komut namespace'i ve içindeki tüm kaynakları silecektir.

