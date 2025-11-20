#!/bin/bash

# WordPress Namespace'ini Tamamen Silme Script'i
# DİKKAT: Bu işlem TÜM VERİLERİ SİLER!

echo "⚠️  UYARI: Bu işlem tüm WordPress verilerini silecek!"
echo "   - Tüm pod'lar"
echo "   - Tüm deployment'lar"
echo "   - Tüm veritabanı verileri"
echo "   - Tüm WordPress dosyaları"
echo ""
read -p "Devam etmek istediğinize emin misiniz? (evet/hayir): " -r
echo

if [[ $REPLY =~ ^[Ee][Vv][Ee][Tt]$ ]]; then
    echo "🗑️  WordPress namespace'i siliniyor..."
    kubectl delete namespace wordpress
    
    echo ""
    echo "⏳ Namespace'in silinmesi bekleniyor..."
    kubectl wait --for=delete namespace/wordpress --timeout=60s 2>/dev/null || true
    
    echo ""
    echo "✅ WordPress tamamen silindi."
    echo ""
    echo "ℹ️  Tekrar kurmak için:"
    echo "   ./deploy.sh"
else
    echo "❌ İşlem iptal edildi."
fi

