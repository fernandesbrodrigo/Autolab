#!/bin/bash

set -euxo pipefail

# Instalar Docker
sudo yum update -y
sudo yum install -y docker
sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -aG docker ec2-user # Adicionar usuário ec2-user ao grupo docker

# Instalar Terraform
wget https://releases.hashicorp.com/terraform/1.7.5/terraform_1.7.5_linux_amd64.zip -P /tmp/
unzip /tmp/terraform_1.7.5_linux_amd64.zip -d /usr/local/bin/
rm /tmp/terraform_1.7.5_linux_amd64.zip

echo "Docker e Terraform instalados."


