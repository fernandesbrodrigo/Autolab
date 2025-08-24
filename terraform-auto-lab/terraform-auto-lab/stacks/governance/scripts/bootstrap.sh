#!/bin/bash

set -euxo pipefail

DELTA_LAKE_VERSION=$1

# Instalar dependências
sudo yum update -y
sudo yum install -y java-1.8.0-openjdk-devel

# Baixar e instalar o Delta Lake Spark connector
wget https://repo1.maven.org/maven2/io/delta/delta-core_2.12/${DELTA_LAKE_VERSION}/delta-core_2.12-${DELTA_LAKE_VERSION}.jar -P /usr/lib/delta/
wget https://repo1.maven.org/maven2/io/delta/delta-storage/${DELTA_LAKE_VERSION}/delta-storage-${DELTA_LAKE_VERSION}.jar -P /usr/lib/delta/

# Configurar Spark para Delta Lake
cat <<EOF > /etc/spark/conf/spark-defaults.conf
spark.sql.extensions io.delta.sql.DeltaSparkSessionExtension
spark.sql.catalog.spark_catalog org.apache.spark.sql.delta.catalog.DeltaCatalog
EOF

# Adicionar Delta Lake ao classpath do Spark
cat <<EOF > /etc/spark/conf/spark-env.sh
export SPARK_CLASSPATH="/usr/lib/delta/delta-core_2.12-${DELTA_LAKE_VERSION}.jar:/usr/lib/delta/delta-storage-${DELTA_LAKE_VERSION}.jar"
EOF

echo "Delta Lake ${DELTA_LAKE_VERSION} instalado e configurado no EMR."


