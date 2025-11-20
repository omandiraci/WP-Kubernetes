#!/bin/bash

# WordPress ve MySQL Pod'larını Durdurma Script'i
# Veriler korunur, tekrar başlatmak kolay olur

echo "🛑 WordPress ve MySQL pod'ları durduruluyor..."
echo ""

kubectl scale deployment wordpress -n wordpress --replicas=0
kubectl scale deployment mysql -n wordpress --replicas=0

echo ""
echo "⏳ Pod'ların kapanması bekleniyor..."
sleep 5

echo ""
echo "✅ Durum:"
kubectl get pods -n wordpress

echo ""
echo "ℹ️  Pod'lar durduruldu. Tekrar başlatmak için:"
echo "   ./start-wordpress.sh"

