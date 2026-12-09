# Laboratório 02 — VPC e servidor web na AWS

## Objetivo
Construir uma rede virtual personalizada com sub-redes públicas e privadas em duas zonas de disponibilidade e disponibilizar um servidor web EC2. Projeto prático de formação em Cloud AWS.

## Arquitetura
- Região: Oregon (us-west-2)
- Lab VPC: `10.0.0.0/16`
- Internet Gateway para as sub-redes públicas; NAT Gateway zonal para saída das privadas.

| Sub-rede | CIDR | Zona |
|---|---|---|
| Public Subnet 1 | 10.0.0.0/24 | us-west-2a |
| Private Subnet 1 | 10.0.1.0/24 | us-west-2a |
| Public Subnet 2 | 10.0.2.0/24 | us-west-2b |
| Private Subnet 2 | 10.0.3.0/24 | us-west-2b |

## Implementação
1. Criei a VPC com uma sub-rede pública, uma privada, Internet Gateway e NAT Gateway em uma AZ, sem endpoints VPC.
2. Criei as duas sub-redes adicionais na segunda AZ.
3. Associei as duas sub-redes públicas à Public Route Table e as duas privadas à Private Route Table.
4. Criei o Web Security Group com entrada HTTP/TCP 80 de `0.0.0.0/0`, conforme o requisito de servidor público do laboratório, e saída padrão.
5. Lancei a instância Web Server 1 (t3.micro) na Public Subnet 2, com IP público automático e o grupo de segurança existente.
6. Configurei o Apache e PHP com um script de inicialização Bash ([user-data.sh](user-data.sh)).

## Desafio técnico
A AMI Amazon Linux 2 indicada no roteiro não estava disponível no menu de início rápido. Utilizei Amazon Linux 2023 e adaptei a instalação para `dnf`, MariaDB e `systemctl`.

## Resultado
A página web do laboratório carregou pelo DNS público via HTTP, exibindo os metadados da instância, a zona us-west-2b e utilização de CPU de 0% naquele momento. O teste funcional foi bem-sucedido; a pontuação oficial do avaliador não foi verificada.

## Aprendizados
Segmentação de redes, roteamento, gateways, firewall virtual, provisionamento EC2, automação com Bash e adaptação de dependências Linux.

## Evidências
Capturas de tela e PDF serão adicionados após revisão dos dados sensíveis.
