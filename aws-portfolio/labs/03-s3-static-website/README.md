# 03 — Hospedagem de site estático no Amazon S3

**Status:** publicação e atualização do site verificadas em 09/12/2026.

## Objetivo

Implantar um site de cafeteria no Amazon S3 e automatizar sua atualização usando AWS CLI e Bash, a partir de uma instância EC2 com Amazon Linux 2023.

## Arquitetura

```mermaid
flowchart LR
    A[PuTTY / SSH] --> B[EC2 / Amazon Linux]
    B -->|AWS CLI| C[Amazon S3]
    D[IAM] -->|Permissões| C
    C -->|HTTP / leitura pública| E[Navegador]
```

## Etapas realizadas

1. Conexão SSH à instância EC2 pelo PuTTY, como ec2-user. O laboratório também disponibilizava SSM.
2. Configuração da AWS CLI na região us-west-2, com saída JSON.
3. Criação e listagem de um bucket S3.
4. Criação de um usuário IAM e associação da política AmazonS3FullAccess. A associação foi executada sem erro; o teste de login separado não foi documentado.
5. Desativação do bloqueio de acesso público do bucket de teste e habilitação de ACLs.
6. Extração dos arquivos fornecidos no ambiente de treinamento: index.html, css/ e images/.
7. Ativação da hospedagem estática, upload e validação visual no navegador.
8. Criação de script Bash executável, alteração das cores do HTML e republicação.

## Comandos principais

Substitua o nome de exemplo por um bucket exclusivo da sua conta de treinamento.

```bash
aws configure
BUCKET=meu-bucket-exclusivo
aws s3api create-bucket --bucket "$BUCKET" --region us-west-2 --create-bucket-configuration LocationConstraint=us-west-2
aws s3 ls

aws iam create-user --user-name awsS3user
aws iam list-policies --query "Policies[?contains(PolicyName,'S3')]"
aws iam attach-user-policy --policy-arn arn:aws:iam::aws:policy/AmazonS3FullAccess --user-name awsS3user

cd ~/sysops-activity-files
tar xvzf static-website-v2.tar.gz
cd static-website
ls

aws s3 website "s3://$BUCKET/" --index-document index.html
aws s3 cp ./ "s3://$BUCKET/" --recursive --acl public-read
aws s3 ls "s3://$BUCKET/"
```

A configuração do perfil de login IAM foi omitida dos exemplos para não registrar senhas. As permissões do bucket foram ajustadas no console.

## Automação e solução de problemas

Foi criado um script de atualização com `aws s3 cp --recursive --acl public-read`. A versão parametrizada está em [update-website.sh](update-website.sh).

Durante a edição do HTML no VI, um comando de substituição foi inserido como texto por engano. A edição foi descartada sem salvar e a alteração foi realizada com sed:

```bash
sed -i 's/bgcolor="aquamarine"/bgcolor="gainsboro"/g; s/bgcolor="orange"/bgcolor="cornsilk"/g' ~/sysops-activity-files/static-website/index.html
```

## Resultado

O site foi exibido com imagens e estilos, e a atualização substituiu os fundos verde-água e laranja por cinza-claro e creme. O terminal confirmou o reenvio dos arquivos ao S3. O endpoint do laboratório é temporário.

## Evidências da execução

Capturas de tela do laboratório, organizadas por etapa. Dados sensíveis foram ocultados na preparação das imagens.

### Conexão EC2 e PuTTY

**Instância EC2 em execução**

![Instância EC2 em execução](screenshots/01-ec2-instancia.png)

**Dados para conexão SSH**

![Dados para conexão SSH](screenshots/02-ec2-cliente-ssh.png)

**Configuração do PuTTY**

![Configuração do PuTTY](screenshots/03-putty-configuracao.png)

### AWS CLI, criação do bucket e acesso alternativo

**Configuração da AWS CLI e criação do bucket**

![Configuração da AWS CLI e criação do bucket](screenshots/04-cli-configuracao-e-bucket.png)

**Session Manager — alternativa de conexão**

![Session Manager — alternativa de conexão](screenshots/05-session-manager-alternativo.png)

### IAM e bucket S3

**Associação da política IAM**

![Associação da política IAM](screenshots/06-iam-politica-s3.png)

**Bucket criado no S3**

![Bucket criado no S3](screenshots/07-s3-bucket.png)

### Permissões e ACLs

**Configuração de bloqueio de acesso público**

![Configuração de bloqueio de acesso público](screenshots/08-s3-bloqueio-publico.png)

**Bucket antes do envio dos arquivos**

![Bucket antes do envio dos arquivos](screenshots/09-s3-objetos.png)

**Habilitação das ACLs**

![Habilitação das ACLs](screenshots/10-s3-acls.png)

**Confirmação das ACLs e propriedade do objeto**

![Confirmação das ACLs e propriedade do objeto](screenshots/11-s3-confirmacao-acls.png)

### Extração dos arquivos

**Extração dos arquivos do site**

![Extração dos arquivos do site](screenshots/12-extracao-arquivos.png)

### Publicação do site

**Site publicado — visual original**

![Site publicado — visual original](screenshots/13-site-publicado.png)

### Automação, solução de problemas e atualização

**Criação e permissão de execução do script**

![Criação e permissão de execução do script](screenshots/14-script-atualizacao.png)

**Tentativa de edição HTML no VI — antes da correção com sed**

![Tentativa de edição HTML no VI — antes da correção com sed](screenshots/15-edicao-html.png)

**Execução do script e reenvio dos arquivos**

![Execução do script e reenvio dos arquivos](screenshots/16-execucao-script.png)

**Site atualizado — visual final**

![Site atualizado — visual final](screenshots/17-site-atualizado.png)

## Segurança e aprendizados

- IAM, permissões de objetos, hospedagem estática, SSH, AWS CLI e automação Bash.
- A configuração pública e a política ampla foram usadas exclusivamente para a atividade; em produção, aplicar menor privilégio, manter ACLs desabilitadas quando possível e usar CloudFront com HTTPS e origem privada.
- Nunca publicar credenciais, chaves SSH ou identificadores de sessão.
- Os arquivos-fonte originais do curso não foram incluídos; as capturas registram a execução e o resultado visual do laboratório. O desafio opcional com `aws s3 sync` não foi executado/documentado.

## Referências

- [AWS CLI — S3](https://docs.aws.amazon.com/cli/latest/reference/s3/)
- [Amazon S3 — hospedagem estática](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)
