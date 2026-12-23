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
