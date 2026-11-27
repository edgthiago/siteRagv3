# FluxCP em desenvolvimento (Docker)

Sobe o FluxCP + MariaDB no seu computador, já com o tema `ragnaverse` e as tabelas do rAthena.

## Passo a passo
1. Instale o **Docker Desktop** (Windows/Mac) ou Docker + Compose (Linux) e deixe-o aberto.
2. Nesta pasta (`fluxcp/dev`), rode:

       docker compose up --build

   A primeira vez demora alguns minutos (baixa o FluxCP e o SQL do rAthena e importa o banco).
   Quando aparecer "AH00558" / "Apache ... configured" nos logs, está pronto.
3. Abra **http://localhost:8081** (use `localhost`, não `127.0.0.1`: o login depende do cookie de `localhost`).
4. Instale as tabelas do FluxCP: abra **http://localhost:8081/?module=install**
   - Senha do instalador: `dev`
   - Na tela do servidor, preencha usuário `ragnarok` e senha `ragnarok` e clique em atualizar o esquema.
5. Cadastre uma conta em **Criar conta** e entre.

## Para tornar sua conta administradora
    docker compose exec db mariadb -uragnarok -pragnarok ragnarok -e "UPDATE login SET group_id=99 WHERE userid='SEU_USUARIO';"
Saia e entre de novo: aparece o menu **Admin**.

## Comandos úteis
- Parar: `Ctrl+C` (ou `docker compose down`).
- Apagar tudo e recomeçar: `docker compose down -v` (remove o banco).
- Editar o tema: os arquivos de `../themes/ragnaverse` aparecem na hora (recarregue a página).

## Observações
- Só desenvolvimento: senhas fixas (`ragnarok`/`ragnarok`), sem HTTPS.
- Sem servidor de jogo, o site mostra 0 online e "offline". É normal.
- O FluxCP baixado é o mais recente do GitHub; o SQL vem do repositório do rAthena.

## Sem instalar nada: GitHub Codespaces
1. Abra https://codespaces.new/edgthiago/siteRagv3/tree/ccr-afab7ea7-qcxxur e clique em **Create codespace** (o Codespace já vem com Docker).
2. No terminal de baixo, rode:

       cd fluxcp/dev
       export SERVER_ADDRESS="${CODESPACE_NAME}-8081.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
       export FORCE_HTTPS=true
       docker compose up --build -d

3. Na aba **Portas**, clique no endereço da porta **8081**. Depois siga os passos 4 e 5 acima (instalador em `/?module=install`, senha `dev`).
