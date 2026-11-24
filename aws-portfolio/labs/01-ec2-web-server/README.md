# 01 — Servidor web no Amazon EC2

## 🎯 Objetivo

Criar uma instância Amazon EC2 que sobe automaticamente um servidor web Apache, liberar o acesso HTTP pelo grupo de segurança, monitorar a instância, redimensioná-la (tipo e disco) e testar a proteção contra encerramento acidental.

## 🧰 Serviços utilizados

| Serviço | Uso no laboratório |
|---------|-------------------|
| **Amazon EC2** | Servidor virtual que hospeda a página web |
| **Amazon EBS** | Disco raiz da instância (expandido de 8 GiB para 10 GiB) |
| **Amazon VPC** | Rede privada onde a instância foi criada (`Lab VPC`) |
| **Security Group** | Firewall da instância, liberando apenas HTTP (porta 80) |
| **Amazon CloudWatch** | Métricas de monitoramento da instância |

## 🏗️ Arquitetura

```mermaid
flowchart LR
    U[👤 Usuário<br/>navegador] -- HTTP :80 --> SG
    subgraph AWS[AWS Cloud]
      subgraph VPC[Lab VPC]
        SG[🛡️ Web Server security group<br/>entrada: HTTP 80 / 0.0.0.0/0]
        SG --> EC2[🖥️ EC2 Web Server<br/>Amazon Linux 2023<br/>Apache httpd]
        EC2 --- EBS[(💾 EBS<br/>volume raiz)]
      end
      EC2 -. métricas .-> CW[📊 CloudWatch]
    end
```

## ⚙️ Configuração da instância

| Item | Valor |
|------|-------|
| Nome | `Web Server` |
| AMI | Amazon Linux 2023 |
| Tipo | `t3.micro` → alterado para `t3.small` |
| Par de chaves | Nenhum (acesso SSH não necessário) |
| VPC | `Lab VPC` |
| Grupo de segurança | `Web Server security group` |
| Regras de entrada | SSH removido · HTTP (80) liberado para Anywhere-IPv4 |
| Armazenamento | EBS 8 GiB → expandido para 10 GiB |
| Proteção contra término | Ativada |
| User data | [`user-data.sh`](user-data.sh) |

## 🪜 Passo a passo

### 1. Criação da instância
- Instância criada com a AMI Amazon Linux 2023, tipo `t3.micro`, na `Lab VPC`.
- A regra SSH foi **removida** do grupo de segurança, porque o acesso por terminal não era necessário. Isso reduz a superfície de ataque.
- A **proteção contra término** foi ativada.
- O script [`user-data.sh`](user-data.sh) foi passado em *Dados do usuário* para instalar e iniciar o Apache automaticamente.

![Instância criada com sucesso](prints/00-execucao-sucesso.png)
![Instância em execução](prints/01-instancia-executando.png)

### 2. Monitoramento
- As verificações de status (sistema, instância e EBS) foram aprovadas: **3/3**.
- As métricas foram analisadas na aba *Monitoramento* (CloudWatch, monitoramento básico a cada 5 minutos).
- Usei a opção *Obter captura de tela da instância* para ver o console sem acesso SSH.

![Verificações de status](prints/02-status-checks.png)
![Captura de tela da instância](prints/02b-captura-tela.png)

### 3. Liberação do acesso web
- Ao acessar o IP público, a página **não carregou**, porque o grupo de segurança não tinha regra de entrada para a porta 80.
- Adicionei a regra **HTTP · porta 80 · Anywhere-IPv4**, e a página passou a responder.

![Erro antes de liberar a porta 80](prints/03a-erro-sem-porta-80.png)
![Regra HTTP](prints/03-regra-http.png)
![Página no ar](prints/04-pagina-web.png)

### 4. Redimensionamento
- A instância foi **parada** (instância parada não gera cobrança de computação, mas o volume EBS continua sendo cobrado).
- O tipo foi alterado de `t3.micro` (1 GiB de RAM) para `t3.small` (2 GiB de RAM).
- O volume EBS foi expandido de **8 GiB para 10 GiB**.
- A instância foi iniciada novamente.

![Tipo alterado](prints/05-tipo-t3-small.png)
![Instância t3.small em execução](prints/05b-t3-small-executando.png)
![Volume 10 GiB](prints/06-volume-10gib.png)

### 5. Proteção contra término
- Tentei encerrar a instância e a AWS **bloqueou a ação**, porque a proteção estava ativa.
- Desativei a proteção e encerrei a instância.

![Erro ao encerrar](prints/07-protecao-termino.png)
![Encerramento após desativar a proteção](prints/08-encerrada.png)

## 🧩 Problema encontrado e solução

O roteiro do laboratório estava traduzido automaticamente, e o script de user data vinha com comandos em português (`yum -y instalar httpd`, `systemctl iniciar httpd`). Esses comandos **não existem no Linux**: o Apache não seria instalado e a página não abriria, mesmo com a porta 80 liberada.

**Solução:** usei os comandos originais em inglês (`install` / `start`), como está em [`user-data.sh`](user-data.sh).

Outro ponto: depois de parar e iniciar a instância, o **IP público mudou** (de `34.221.25.22` para `35.90.62.248`). Para manter um IP fixo, seria preciso usar um **Elastic IP**.

## 📚 O que aprendi

- O **grupo de segurança** funciona como firewall: sem regra de entrada, nenhum tráfego chega à instância.
- É uma boa prática de segurança **liberar só as portas necessárias**.
- Com **user data**, um servidor já sobe configurado, sem acesso manual.
- Para mudar o **tipo da instância** é preciso pará-la antes; o **volume EBS** pode ser expandido.
- A **proteção contra término** evita a exclusão acidental de recursos importantes.
- Uma instância parada não cobra computação, mas o armazenamento EBS continua sendo cobrado.

## 🔗 Referências

- [Documentação do Amazon EC2](https://docs.aws.amazon.com/ec2/)
- [Grupos de segurança do Amazon EC2](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-security-groups.html)
- [User data e scripts de shell](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/user-data.html)
