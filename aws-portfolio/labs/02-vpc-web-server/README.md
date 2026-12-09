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

## Implementação — passo a passo ilustrado

### 1. Criação da VPC

Criei a Lab VPC na região Oregon, com CIDR `10.0.0.0/16`, uma AZ inicial, uma sub-rede pública e uma privada. Desativei a geração automática de nomes, configurei o NAT Gateway zonal em uma AZ, desativei os endpoints e mantive as opções de DNS habilitadas.

**Figura 01 — Assistente de criação da VPC e CIDR inicial**

![Assistente de criação da VPC e CIDR inicial](images/01.png)

**Figura 02 — Desativação da geração automática de nomes**

![Desativação da geração automática de nomes](images/02.png)

**Figura 03 — Uma zona de disponibilidade e duas sub-redes iniciais**

![Uma zona de disponibilidade e duas sub-redes iniciais](images/03.png)

**Figura 04 — CIDRs público e privado**

![CIDRs público e privado](images/04.png)

**Figura 05 — Opções de conectividade antes dos ajustes**

![Opções de conectividade antes dos ajustes](images/05.png)

**Figura 06 — NAT Gateway em uma AZ**

![NAT Gateway em uma AZ](images/06.png)

**Figura 07 — Nomes das tabelas de rotas e endpoints desativados**

![Nomes das tabelas de rotas e endpoints desativados](images/07.png)

---

### 2. Criação das sub-redes adicionais

Adicionei Public Subnet 2 e Private Subnet 2 na zona `us-west-2b`, com os CIDRs `10.0.2.0/24` e `10.0.3.0/24`, respectivamente.

**Figura 08 — Seleção da Lab VPC**

![Seleção da Lab VPC](images/08.png)

**Figura 09 — Configuração da Public Subnet 2**

![Configuração da Public Subnet 2](images/09.png)

**Figura 10 — Configuração da Private Subnet 2**

![Configuração da Private Subnet 2](images/10.png)

**Figura 11 — Confirmação de disponibilidade da sub-rede privada**

![Confirmação de disponibilidade da sub-rede privada](images/11.png)

---

### 3. Associação das tabelas de rotas

Associei Public Subnet 1 e 2 à Public Route Table, e Private Subnet 1 e 2 à Private Route Table. A captura abaixo mostra a seleção da tabela pública antes da inclusão da segunda sub-rede.

**Figura 12 — Tabela de rotas pública**

![Tabela de rotas pública](images/12.png)

---

### 4. Configuração do Security Group

Criei o Web Security Group na Lab VPC, permitindo HTTP na porta TCP 80 a partir de `0.0.0.0/0`, conforme solicitado pelo laboratório. Mantive a regra de saída padrão. Em produção, a exposição deve ser revisada e HTTPS deve ser utilizado.

**Figura 13 — Regras de entrada e saída do Security Group**

![Regras de entrada e saída do Security Group](images/13.png)

---

### 5. Provisionamento do servidor EC2

Acessei o console EC2 e configurei Web Server 1 com Amazon Linux 2023 (x86), tipo `t3.micro`, chave `vockey`, Public Subnet 2, IP público automático e Web Security Group existente. O roteiro original indicava Amazon Linux 2, mas essa versão não aparecia nas opções de início rápido. Adaptei o [script de inicialização Bash](user-data.sh) para instalar Apache e PHP usando `dnf`, MariaDB e `systemctl`.

**Figura 14 — Console EC2 antes da criação**

![Console EC2 antes da criação](images/14.png)

**Figura 15 — Configuração inicial da instância**

![Configuração inicial da instância](images/15.png)

**Figura 16 — AMI Amazon Linux 2023**

![AMI Amazon Linux 2023](images/16.png)

**Figura 17 — Consulta das AMIs disponíveis**

![Consulta das AMIs disponíveis](images/17.png)

**Figura 18 — Continuação da consulta de AMIs**

![Continuação da consulta de AMIs](images/18.png)

**Figura 19 — Tipo de instância e tela de escolha da chave**

![Tipo de instância e tela de escolha da chave](images/19.png)

**Figura 20 — Confirmação de execução da instância**

![Confirmação de execução da instância](images/20.png)

---

### 6. Validação do servidor web

Acessei o DNS público da instância via HTTP. A aplicação carregou e exibiu a zona de disponibilidade `us-west-2b` e CPU em 0% naquele momento. Isso confirmou o funcionamento do servidor web após a adaptação do sistema operacional.

**Figura 21 — Aplicação web funcionando**

![Aplicação web funcionando](images/21.png)

## Resultado e aprendizados

O teste funcional foi bem-sucedido. Pratiquei segmentação de redes, CIDR, zonas de disponibilidade, roteamento, gateways, firewall virtual, provisionamento EC2, automação Bash e adaptação de dependências Linux.

A pontuação oficial do avaliador, testes de carga e RDS não foram verificados. As 21 capturas foram preparadas com ocultação de identificadores sensíveis; os CIDRs privados foram mantidos para explicar a arquitetura.

**Referência de estudo:** laboratório AWS Training and Certification “Crie sua VPC e lance um servidor web”. Documentação da execução prática, sem reproduzir o roteiro integral.
