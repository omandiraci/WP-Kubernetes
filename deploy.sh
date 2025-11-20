#!/bin/bash

# WordPress Kubernetes Deployment Script
# Bu script WordPress uygulamasını Kubernetes cluster'ınıza dağıtır

set -e

echo "🚀 WordPress Kubernetes Deployment Başlıyor..."
echo ""

# Renk kodları
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# kubectl kontrolü
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}❌ kubectl bulunamadı. Lütfen kubectl'i yükleyin.${NC}"
    exit 1
fi

echo -e "${GREEN}✓ kubectl bulundu${NC}"

# Kubernetes cluster bağlantısı kontrolü
if ! kubectl cluster-info &> /dev/null; then
    echo -e "${RED}❌ Kubernetes cluster'a bağlanılamıyor. Lütfen bağlantınızı kontrol edin.${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Kubernetes cluster'a bağlantı başarılı${NC}"
echo ""

# Secrets dosyası kontrolü
echo -e "${YELLOW}⚠️  ÖNEMLI: secrets.yaml dosyasındaki değerleri güncellediniz mi?${NC}"
read -p "Devam etmek için 'y' tuşlayın (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${RED}Deployment iptal edildi.${NC}"
    exit 1
fi

echo ""
echo "📦 Namespace oluşturuluyor..."
kubectl apply -f namespace.yaml

echo ""
echo "🔐 Secrets oluşturuluyor..."
kubectl apply -f secrets.yaml

echo ""
echo "💾 MySQL PersistentVolumeClaim'leri oluşturuluyor..."
kubectl apply -f mysql-pvc.yaml

echo ""
echo "🗄️  MySQL Deployment oluşturuluyor..."
kubectl apply -f mysql-deployment.yaml

echo ""
echo "🔗 MySQL Service oluşturuluyor..."
kubectl apply -f mysql-service.yaml

echo ""
echo "💾 WordPress PersistentVolumeClaim'leri oluşturuluyor..."
kubectl apply -f wordpress-pvc.yaml

echo ""
echo "📝 WordPress Deployment oluşturuluyor..."
kubectl apply -f wordpress-deployment.yaml

echo ""
echo "🔗 WordPress Service oluşturuluyor..."
kubectl apply -f wordpress-service.yaml

echo ""
echo "⏳ Pod'ların hazır olması bekleniyor..."
kubectl wait --for=condition=ready pod -l app=mysql -n wordpress --timeout=300s
kubectl wait --for=condition=ready pod -l app=wordpress -n wordpress --timeout=300s

echo ""
echo -e "${GREEN}✅ Deployment başarıyla tamamlandı!${NC}"
echo ""
echo "📊 Durum bilgisi:"
echo "================================"
kubectl get all -n wordpress
echo ""
echo "💾 Volume bilgisi:"
kubectl get pvc -n wordpress
echo ""
echo "🌐 WordPress'e erişim:"
echo "================================"
NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
echo -e "${GREEN}http://${NODE_IP}:30080${NC}"
echo ""
echo "📝 Logları görüntülemek için:"
echo "kubectl logs -n wordpress -l app=wordpress -f"
echo "kubectl logs -n wordpress -l app=mysql -f"
echo ""
echo "🗑️  Temizlemek için:"
echo "kubectl delete namespace wordpress"


