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

## Segurança e aprendizados

- IAM, permissões de objetos, hospedagem estática, SSH, AWS CLI e automação Bash.
- A configuração pública e a política ampla foram usadas exclusivamente para a atividade; em produção, aplicar menor privilégio, manter ACLs desabilitadas quando possível e usar CloudFront com HTTPS e origem privada.
- Nunca publicar credenciais, chaves SSH ou identificadores de sessão.
- Os arquivos e imagens originais do curso não foram redistribuídos. O desafio opcional com `aws s3 sync` não foi executado/documentado.

## Referências

- [AWS CLI — S3](https://docs.aws.amazon.com/cli/latest/reference/s3/)
- [Amazon S3 — hospedagem estática](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)
