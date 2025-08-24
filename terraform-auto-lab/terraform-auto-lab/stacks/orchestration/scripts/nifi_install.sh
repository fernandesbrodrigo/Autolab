#!/bin/bash

set -euxo pipefail

# Instalar Java
sudo yum update -y
sudo yum install -y java-1.8.0-openjdk-devel

# Baixar e extrair Apache NiFi
NIFI_VERSION="1.25.0" # Use a versão desejada
wget https://archive.apache.org/dist/nifi/${NIFI_VERSION}/nifi-${NIFI_VERSION}-bin.tar.gz -P /opt/
tar -xvzf /opt/nifi-${NIFI_VERSION}-bin.tar.gz -C /opt/

# Criar link simbólico para facilitar o acesso
ln -s /opt/nifi-${NIFI_VERSION} /opt/nifi

# Configurar NiFi (exemplo: alterar porta, se necessário)
# sed -i 's/nifi.web.http.port=8080/nifi.web.http.port=8080/' /opt/nifi/conf/nifi.properties

# Iniciar NiFi como serviço (opcional, pode ser feito manualmente ou com systemd)
# /opt/nifi/bin/nifi.sh start

echo "Apache NiFi ${NIFI_VERSION} instalado em /opt/nifi."


