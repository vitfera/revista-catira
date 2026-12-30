# Catira

Tema de blocos para a revista Catira. O tema instalável está em [`theme/catira/`](theme/catira/).

## Ambiente local

```sh
docker compose up -d
docker compose logs setup
```

- [Revista](http://localhost:3022)
- [Painel do WordPress](http://localhost:3022/wp-admin/)

O contêiner `setup` instala o WordPress, gera a senha inicial do usuário `catira` e ativa o tema. A linha `Admin password` no log apresenta a senha gerada na primeira instalação.

O comando abaixo gera uma nova senha local.

```sh
docker compose run --rm --no-deps --entrypoint wp setup user reset-password catira --skip-email --show-password
```

As edições nos arquivos do tema aparecem diretamente no site. Personalizações salvas em **Aparência → Editor** ficam no banco de dados e podem sobrepor os templates do repositório.

Para instalar o tema em outro WordPress, compacte a pasta `theme/catira` em um ZIP e envie em **Aparência → Temas → Adicionar tema**.

`docker compose down` encerra o ambiente e preserva o banco de dados e os uploads.

## Staging com a cópia do site

A variante de staging usa volumes próprios e importa o banco na primeira inicialização do MariaDB. A cópia acompanha os uploads e a tradução do WordPress. Para gerar uma cópia atualizada a partir do ambiente local em execução:

```sh
bash scripts/export-staging.sh
```

Transfira a pasta `staging-data/` junto com o projeto. Se estiver usando o pacote `staging-data.tar.gz`, extraia-o na raiz do projeto com `tar -xzf staging-data.tar.gz`. Os dados e o arquivo de credenciais de staging ficam fora do Git.

Copie `.env.stg.example` para `.env.stg`. Preencha `CATIRA_STG_URL` com o endereço pelo qual o site será acessado e `CATIRA_STG_DB_PASSWORD` com uma senha nova para o banco. `openssl rand -hex 24` gera uma senha adequada ao formato do arquivo.

```sh
docker compose --env-file .env.stg -f compose.yaml -f compose.stg.yaml up -d
docker compose --env-file .env.stg -f compose.yaml -f compose.stg.yaml wait setup
docker compose --env-file .env.stg -f compose.yaml -f compose.stg.yaml logs setup
```

A porta publicada é `127.0.0.1:3022` por padrão, para acesso pelo host ou por um proxy reverso no mesmo servidor. Use `CATIRA_HTTP_BIND` e `CATIRA_HTTP_PORT` se o servidor precisar de outro endereço ou porta. Em um proxy HTTPS, encaminhe o cabeçalho `X-Forwarded-Proto`.

O serviço `setup` adapta os links do WordPress ao endereço de staging e restaura a mídia. Use o usuário `catira` e a senha nova exibida no log para entrar em `/wp-admin/`. A importação é inicial e os reinícios preservam o banco de staging.
