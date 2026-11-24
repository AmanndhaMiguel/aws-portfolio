#!/bin/bash
# Script de dados do usuário (user data) executado na primeira inicialização da instância EC2
# Instala o Apache, configura para iniciar com o sistema e publica uma página simples

yum -y install httpd                 # instala o servidor web Apache
systemctl enable httpd               # inicia o Apache automaticamente no boot
systemctl start httpd                # inicia o Apache agora
echo '<html><h1>Olá do seu servidor web!</h1></html>' > /var/www/html/index.html
