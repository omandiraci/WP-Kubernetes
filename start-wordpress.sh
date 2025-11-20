#!/bin/bash

# WordPress ve MySQL Pod'larını Başlatma Script'i

echo "🚀 WordPress ve MySQL pod'ları başlatılıyor..."
echo ""

kubectl scale deployment mysql -n wordpress --replicas=1
kubectl scale deployment wordpress -n wordpress --replicas=1

echo ""
echo "⏳ Pod'ların hazır olması bekleniyor..."
sleep 10

echo ""
echo "✅ Durum:"
kubectl get pods -n wordpress

echo ""
echo "🌐 WordPress'e erişim:"
echo "   http://localhost:30080"

