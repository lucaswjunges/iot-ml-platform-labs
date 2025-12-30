#!/bin/bash

# Script para testar conectividade da câmera do celular
# Uso: ./test_mobile_camera.sh IP_DO_CELULAR

if [ "$#" -ne 1 ]; then
    echo "Uso: $0 IP_DO_CELULAR"
    echo "Exemplo: $0 192.168.1.100"
    exit 1
fi

IP=$1

echo "🔍 Testando conectividade da câmera do celular..."
echo "IP: $IP"
echo ""

# Testar conectividade básica
echo "1. Testando ping..."
if ping -c 3 $IP > /dev/null 2>&1; then
    echo "✅ Ping OK"
else
    echo "❌ Ping falhou - verifique se o celular está na mesma rede"
    exit 1
fi

# Testar DroidCam (porta 4747)
echo ""
echo "2. Testando DroidCam (porta 4747)..."
if curl -I --connect-timeout 5 http://$IP:4747/video 2>/dev/null | head -1 | grep -q "200"; then
    echo "✅ DroidCam detectado"
    DROIDCAM_OK=true
else
    echo "❌ DroidCam não detectado na porta 4747"
    DROIDCAM_OK=false
fi

# Testar IP Webcam (porta 8080)
echo ""
echo "3. Testando IP Webcam (porta 8080)..."
if curl -I --connect-timeout 5 http://$IP:8080/video 2>/dev/null | head -1 | grep -q "200"; then
    echo "✅ IP Webcam detectado"
    IPWEBCAM_OK=true
else
    echo "❌ IP Webcam não detectado na porta 8080"
    IPWEBCAM_OK=false
fi

# Testar ffmpeg se algum serviço foi detectado
echo ""
echo "4. Testando stream com ffmpeg..."

if [ "$DROIDCAM_OK" = true ]; then
    echo "Testando DroidCam..."
    if timeout 10 ffmpeg -f mjpeg -i http://$IP:4747/video -frames:v 1 -y test_droidcam.jpg 2>/dev/null; then
        echo "✅ Stream DroidCam funcionando"
        echo "📸 Imagem teste salva: test_droidcam.jpg"
    else
        echo "❌ Stream DroidCam com problemas"
    fi
fi

if [ "$IPWEBCAM_OK" = true ]; then
    echo "Testando IP Webcam..."
    if timeout 10 ffmpeg -f mjpeg -i http://$IP:8080/video -frames:v 1 -y test_ipwebcam.jpg 2>/dev/null; then
        echo "✅ Stream IP Webcam funcionando"
        echo "📸 Imagem teste salva: test_ipwebcam.jpg"
    else
        echo "❌ Stream IP Webcam com problemas"
    fi
fi

# Mostrar próximos passos
echo ""
echo "📋 Próximos passos:"
echo ""

if [ "$DROIDCAM_OK" = true ]; then
    echo "Para usar DroidCam:"
    echo "1. Editar lab02-frigate/config/config.yml"
    echo "2. Alterar o IP em mobile_camera para: $IP"
    echo "3. Alterar 'enabled: false' para 'enabled: true'"
    echo "4. Reiniciar o container: docker compose restart frigate"
    echo ""
fi

if [ "$IPWEBCAM_OK" = true ]; then
    echo "Para usar IP Webcam:"
    echo "1. Editar lab02-frigate/config/config.yml"
    echo "2. Alterar o IP em mobile_camera_ipwebcam para: $IP"
    echo "3. Alterar 'enabled: false' para 'enabled: true'"
    echo "4. Reiniciar o container: docker compose restart frigate"
    echo ""
fi

if [ "$DROIDCAM_OK" = false ] && [ "$IPWEBCAM_OK" = false ]; then
    echo "❌ Nenhum serviço de câmera detectado"
    echo "Verifique se:"
    echo "- O app está rodando no celular"
    echo "- O celular está na mesma rede Wi-Fi"
    echo "- O firewall não está bloqueando as portas"
    echo ""
fi

echo "🌐 Acesso web do Frigate: http://localhost:5000"
echo "📖 Documentação completa: MOBILE_CAMERA_SETUP.md"