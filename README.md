# Home Manager com Docker Compose

O Compose usa PostgreSQL com volume persistente e serve o frontend React pela mesma origem do backend. O login usa Google OpenID Connect. A origem local é `http://127.0.0.1:8081/`.

## Google Auth Platform

No projeto do Google Cloud, configure o consentimento e crie um cliente OAuth do tipo **Aplicativo da Web**. Registre este URI em **URIs de redirecionamento autorizados**:

```text
http://127.0.0.1:8081/login/oauth2/code/house-manager
```

Use sempre o endereço `127.0.0.1` acima. Se as configurações de audiência do projeto exigirem usuários de teste, adicione a conta que fará a validação.

## Configuração local

Execute os comandos em `projetos/infra/house-manager-infra`. O build usa o backend e o frontend da pasta `projetos`. Copie `.env.example` para `.env` e preencha o Client ID. Crie a pasta `secrets` e salve somente o valor do Client Secret do Google em `secrets/google-client-secret.txt`. Salve uma senha nova do PostgreSQL em `secrets/postgres-password.txt`. Grave os dois arquivos em UTF-8 sem BOM. Para gerar a senha do PostgreSQL uma única vez no PowerShell:

```powershell
New-Item -ItemType Directory -Force secrets | Out-Null
if (-not (Test-Path -LiteralPath secrets/postgres-password.txt)) {
    [IO.File]::WriteAllText((Join-Path $PWD 'secrets/postgres-password.txt'), [Guid]::NewGuid().ToString('N'))
}
```

Execute `docker compose up --build -d` e abra `http://127.0.0.1:8081/`. Use `docker compose logs -f app` para acompanhar a inicialização. O volume guarda as contas dessa instância. O volume do Compose é separado do banco usado na demonstração local.

## Teste manual

Clique em **Entrar**, autentique no Google e confira que a saudação usa o nome da conta. Recarregue para verificar a sessão e clique em **Sair** para encerrar a sessão do House Manager. O logout deixa a sessão do Google disponível para o navegador.

## Atualizar a aplicação após cada entrega

No WSL, execute `bash atualizar-local.sh` antes de liberar a jornada para teste manual. O script baixa as imagens públicas com uma configuração temporária do Docker, reconstrói a imagem e substitui o contêiner da aplicação. Use a mesma porta 8081 e preserve o volume do PostgreSQL. Confira `/actuator/health` e o carregamento do frontend antes de entregar o link. Aguarde a validação manual antes de iniciar a próxima jornada.
# house-manager-api
# house-manager-regressao-web

## Build para Render

No Render, selecione Web Service, runtime Docker e o repositório de infra.
Use a raiz do repositório como contexto e Dockerfile.render como caminho do Dockerfile.
Defina PORT=8080 no serviço.

O build busca a branch main pública de house-manager-api e house-manager-web.
Uma alteração nesses repositórios exige iniciar um novo deploy por meio do serviço
de infra. O Compose local continua usando Dockerfile.

Configure DB_URL (JDBC com TLS), DB_USER, DB_PASSWORD, OIDC_CLIENT_ID e
OIDC_CLIENT_SECRET no painel do Render. No Google Cloud, cadastre o callback
HTTPS da URL fornecida pelo Render com o caminho /login/oauth2/code/house-manager.
