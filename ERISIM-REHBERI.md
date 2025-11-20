# WordPress Kubernetes Erişim Rehberi

Bu rehber, Kubernetes üzerinde deploy edilmiş WordPress'e nasıl erişeceğinizi açıklar.

## 🚀 Hızlı Başlangıç

### 1. Deploy Durumunu Kontrol Edin

```bash
# Namespace'deki tüm kaynakları göster
kubectl get all -n wordpress

# Pod durumlarını kontrol et
kubectl get pods -n wordpress

# Servisleri göster
kubectl get svc -n wordpress
```

**Beklenen Çıktı:**
```
NAME                            READY   STATUS    RESTARTS   AGE
pod/mysql-xxxxx                 1/1     Running   0          5m
pod/wordpress-xxxxx             1/1     Running   0          5m

NAME                        TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)        AGE
service/mysql-service       ClusterIP   10.96.xxx.xxx   <none>        3306/TCP       5m
service/wordpress-service   NodePort    10.96.xxx.xxx   <none>        80:30080/TCP   5m
```

---

## 📍 Erişim Yöntemleri

### Yöntem 1: NodePort ile Erişim ⭐ (Varsayılan - Port: 30080)

WordPress servisi **NodePort** olarak yapılandırılmıştır ve **30080** portunda erişilebilir.

#### Adım 1: Node IP Adresini Bulun

```bash
# Cluster node'larının IP'sini göster
kubectl get nodes -o wide
```

#### Adım 2: WordPress'e Erişin

```
http://<NODE-IP>:30080
```

**Örnekler:**
- Minikube: `http://192.168.49.2:30080`
- Docker Desktop: `http://localhost:30080`
- Cloud: `http://<external-node-ip>:30080`

#### Node IP Bulma Komutları:

```bash
# Sadece IP'yi göster
kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}'

# Minikube kullanıyorsanız
minikube ip
```

---

### Yöntem 2: Port-Forward ile Erişim 🔄 (En Kolay - Local Development)

Port-forward, lokal geliştirme için en pratik yöntemdir:

```bash
# WordPress servisine port-forward
kubectl port-forward -n wordpress service/wordpress-service 8080:80
```

**Artık WordPress'e şu adresten erişebilirsiniz:**
```
http://localhost:8080
```

**Not:** Terminal penceresi açık kaldığı sürece erişim devam eder. Durdurmak için `Ctrl+C` yapın.

#### Farklı Port Kullanma:

```bash
# Port 8081'de erişim için
kubectl port-forward -n wordpress service/wordpress-service 8081:80

# Arka planda çalıştırma
kubectl port-forward -n wordpress service/wordpress-service 8080:80 &
```

---

### Yöntem 3: Minikube Service Komutu 🎯 (Minikube için)

Minikube kullanıyorsanız, en kolay yol:

```bash
# Otomatik olarak tarayıcıda açar
minikube service wordpress-service -n wordpress

# Sadece URL'i göster
minikube service wordpress-service -n wordpress --url

# Tüm servisleri listele
minikube service list -n wordpress
```

---

### Yöntem 4: Ingress ile Erişim 🌐 (Production için Önerilen)

Production ortamı için Ingress kullanmalısınız. Zaten `wordpress-ingress.yaml` dosyası hazır.

#### Adım 1: Ingress Controller Kurun

**Nginx Ingress Controller:**
```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/cloud/deploy.yaml
```

**Veya Minikube'de:**
```bash
minikube addons enable ingress
```

#### Adım 2: Ingress Manifest'ini Düzenleyin

`wordpress-ingress.yaml` dosyasını açın ve domain'inizi ayarlayın:

```yaml
spec:
  rules:
    - host: wordpress.local  # Kendi domain'inizi yazın
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: wordpress-service
                port:
                  number: 80
```

#### Adım 3: Ingress'i Deploy Edin

```bash
kubectl apply -f wordpress-ingress.yaml
```

#### Adım 4: Hosts Dosyasını Güncelleyin (Local için)

```bash
# Linux/Mac
echo "$(minikube ip) wordpress.local" | sudo tee -a /etc/hosts

# Windows (Administrator olarak)
# C:\Windows\System32\drivers\etc\hosts dosyasına ekleyin:
# <minikube-ip> wordpress.local
```

#### Adım 5: Erişim

```
http://wordpress.local
```

---

### Yöntem 5: LoadBalancer Servisi ☁️ (Cloud için)

Cloud ortamında (AWS, GCP, Azure) LoadBalancer kullanabilirsiniz:

```bash
# wordpress-service.yaml dosyasını düzenleyin
kubectl edit svc wordpress-service -n wordpress

# type: NodePort -> type: LoadBalancer olarak değiştirin
```

Veya doğrudan komutla:

```bash
kubectl patch svc wordpress-service -n wordpress -p '{"spec": {"type": "LoadBalancer"}}'
```

External IP atanmasını bekleyin:

```bash
kubectl get svc wordpress-service -n wordpress -w
```

External IP göründüğünde:
```
http://<EXTERNAL-IP>
```

---

## 🔍 Sorun Giderme

### Pod'lar Çalışmıyorsa

```bash
# Pod loglarını kontrol edin
kubectl logs -n wordpress -l app=wordpress
kubectl logs -n wordpress -l app=mysql

# Pod detaylarını göster
kubectl describe pod -n wordpress <pod-name>

# Pod'a bağlanın
kubectl exec -it -n wordpress <wordpress-pod-name> -- bash
```

### Service Çalışmıyorsa

```bash
# Service detaylarını göster
kubectl describe svc wordpress-service -n wordpress

# Endpoint'leri kontrol et
kubectl get endpoints -n wordpress
```

### Database Bağlantı Hatası

```bash
# MySQL pod'unun çalıştığını doğrulayın
kubectl get pods -n wordpress -l app=mysql

# MySQL loglarını kontrol edin
kubectl logs -n wordpress -l app=mysql

# Secrets'ı kontrol edin
kubectl get secret wordpress-secrets -n wordpress -o yaml
```

---

## 📊 Faydalı Komutlar

```bash
# Tüm kaynakları izle (watch mode)
kubectl get all -n wordpress -w

# WordPress pod'unun shell'ine gir
kubectl exec -it -n wordpress $(kubectl get pods -n wordpress -l app=wordpress -o jsonpath='{.items[0].metadata.name}') -- bash

# MySQL'e bağlan
kubectl exec -it -n wordpress $(kubectl get pods -n wordpress -l app=mysql -o jsonpath='{.items[0].metadata.name}') -- mysql -u wpuser -p

# Resource kullanımını göster
kubectl top pods -n wordpress

# Events'leri göster
kubectl get events -n wordpress --sort-by='.lastTimestamp'
```

---

## 🔐 Güvenlik Notları

1. **Production'da NodePort Kullanmayın**: LoadBalancer veya Ingress tercih edin
2. **SSL/TLS Ekleyin**: Ingress üzerinde cert-manager kullanın
3. **Network Policy Ekleyin**: Pod'lar arası trafiği kısıtlayın
4. **Secrets'ı Şifreleyin**: External Secrets Operator kullanın

---

## 📝 Özet Tablo

| Yöntem | Kullanım | Avantaj | Dezavantaj |
|--------|----------|---------|------------|
| **NodePort** | Development/Test | Kolay setup | Port kısıtlaması, güvenlik |
| **Port-Forward** | Local development | Çok hızlı | Her seferinde komut gerekli |
| **Minikube Service** | Minikube local | Otomatik tarayıcı | Sadece Minikube için |
| **Ingress** | Production | SSL, domain routing | İlk kurulum kompleks |
| **LoadBalancer** | Cloud production | Managed external IP | Ek maliyet |

---

## 🚀 Hızlı Erişim Cheat Sheet

```bash
# En hızlı yol (Port-Forward)
kubectl port-forward -n wordpress svc/wordpress-service 8080:80
# Ardından: http://localhost:8080

# NodePort ile (Minikube)
echo "http://$(minikube ip):30080"

# Minikube service komutu
minikube service wordpress-service -n wordpress

# Durum kontrolü
kubectl get all -n wordpress
```

---

İyi çalışmalar! 🎉

