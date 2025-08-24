#!/bin/bash

set -euxo pipefail

HUDI_VERSION=$1

# Instalar dependências
sudo yum update -y
sudo yum install -y java-1.8.0-openjdk-devel

# Baixar e instalar o Hudi utilities
wget https://repo.maven.apache.org/maven2/org/apache/hudi/hudi-utilities-bundle_2.12/${HUDI_VERSION}/hudi-utilities-bundle_2.12-${HUDI_VERSION}.jar -P /usr/lib/hudi/

# Configurar Spark para Hudi
cat <<EOF > /etc/spark/conf/spark-defaults.conf
spark.serializer org.apache.spark.serializer.KryoSerializer
spark.sql.extensions org.apache.spark.sql.hudi.HoodieSparkSessionExtension
spark.sql.catalog.spark_catalog org.apache.spark.sql.hudi.catalog.HoodieCatalog
spark.sql.hive.convertMetastoreParquet false
EOF

# Adicionar Hudi ao classpath do Spark
cat <<EOF > /etc/spark/conf/spark-env.sh
export SPARK_CLASSPATH="/usr/lib/hudi/hudi-utilities-bundle_2.12-${HUDI_VERSION}.jar"
EOF

# Reiniciar serviços Spark (se necessário, dependendo da versão do EMR)
# sudo systemctl restart spark-history-server
# sudo systemctl restart spark-thriftserver

echo "Hudi ${HUDI_VERSION} instalado e configurado no EMR."


