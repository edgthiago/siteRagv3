# RagnaVerse — FluxCP com tema pronto

Este pacote é o **FluxCP** (painel do rAthena) com o tema **ragnaverse** já instalado e configurado em português.
Ele cuida só do **site** (cadastro, login, ranking, loja, doações, conta). O servidor de jogo é outra parte.

## O que você precisa no servidor
- Hospedagem ou VPS com **PHP 7.3 ou mais novo** (recomendado 8.x) e as extensões: `pdo_mysql`, `mysqli`, `curl`, `xml`, `xmlreader` (e `gd` para o captcha).
- **MariaDB/MySQL** (um banco vazio e um usuário com acesso a ele).
- Um subdomínio apontando para a pasta do site. Sugestão: `ragna.achadosdoethan.com.br`.

## Passo a passo
1. **Suba os arquivos.** Envie este .zip para a pasta pública do subdomínio (por exemplo `public_html/ragna`) e extraia. A pasta deve ficar com `index.php`, `config/`, `themes/` etc. direto na raiz do subdomínio (não dentro de outra pasta).
2. **Crie o banco** e um usuário (no painel da hospedagem ou com o comando do MySQL). Anote nome, usuário e senha.
3. **Importe as tabelas do rAthena** no banco, da pasta `sql-files` do repositório do rAthena (https://github.com/rathena/rathena). Pelo phpMyAdmin: Importar, escolha o arquivo, Executar. Importe **todos** estes:
   - `main.sql` e `logs.sql`
   - todos os `item_db*.sql` (`item_db.sql`, `item_db_re.sql`, `item_db2.sql`, `item_db2_re.sql` e os `item_db*_equip/etc/usable.sql`)
   - todos os `mob_db*.sql` e `mob_skill_db*.sql`
   Sem as tabelas de itens e monstros, telas como **Minha conta** dão erro. Se você já tem o servidor de jogo, use o **mesmo banco** dele.
4. **Edite `config/servers.php`:**
   - Em `DbConfig`, `LogsDbConfig` e `WebDbConfig`: `Hostname`, `Username`, `Password` (hoje está `TROQUE_ESTA_SENHA`) e `Database`.
   - `ServerName` e os endereços/portas de `LoginServer`, `CharServer` e `MapServer` (padrão 6900, 6121 e 5121). Sem o servidor de jogo ligado, o site mostra "offline", e isso é normal.
5. **Confira `config/application.php`:** `ServerAddress` está como `ragna.achadosdoethan.com.br`. Troque se usar outro endereço. `ForceHTTPS` está ligado (use HTTPS, por exemplo via Cloudflare).
6. **Permissões de escrita** nestas pastas (755 ou 775, dono do usuário do PHP): `data/logs`, `data/itemshop`, `data/captcha`, `data/emblem`, `data/items`, `data/monsters`, `data/jobs`, `data/homun`.
7. **Rode o instalador** abrindo no navegador: `https://SEU-SUBDOMINIO/?module=install`
   Senha do instalador: `$PW`
   Ele cria as tabelas próprias do FluxCP (`cp_*`) e verifica os requisitos.
8. **Depois de instalar**, troque ou apague a `InstallerPassword` em `config/application.php` para que ninguém rode o instalador de novo.
9. **Ajuste o conteúdo do tema** em `themes/ragnaverse/`:
   - `server.php`: tipo do servidor, taxas, nível máximo, episódio e **links de download** do client.
   - `donation.php`: chave PIX e links de PagSeguro, PayPal e Discord.
   - `pages/downloads.php`: texto da página de download.
   - `img/`: imagens (banner, brasão, classes, evento).

## Avisos do PHP na tela
Se aparecerem textos como "Warning" ou "Deprecated" no topo das páginas, desligue a exibição de erros no PHP da hospedagem (`display_errors = Off`). Em hospedagem compartilhada isso fica no painel ("Selecionar versão do PHP" / opções do PHP) ou em um arquivo `.user.ini` na raiz do site com `display_errors=0`.

## Cloudflare
- No DNS, crie o registro do subdomínio apontando para o IP (ou domínio) da hospedagem, com a nuvem laranja (proxy) ligada.
- Em SSL/TLS, use o modo **Full** (ou **Full (strict)** se o servidor tiver certificado).
- As portas do jogo (6900, 6121, 5121) **não** passam pelo proxy: se for usar o servidor de jogo, o registro dele deve ficar em "somente DNS" (nuvem cinza).

## Segurança
- Troque a senha do banco (`TROQUE_ESTA_SENHA`) por uma forte e nunca reutilize a de outros serviços.
- Não deixe o instalador acessível depois do uso.
- Faça backup do banco com frequência.
- Use o primeiro usuário do site para criar a conta de administração e dê permissão de admin pelo banco (campo `group_id` da tabela `login`) só para quem for da equipe.

## Problemas comuns
- **"Table ... item_db ... doesn't exist":** faltou importar os `item_db*.sql` / `mob_db*.sql` (passo 3).
- **Tela branca ou erro 500:** veja o log de erros do PHP da hospedagem. Quase sempre é extensão faltando ou pasta sem permissão de escrita.
- **"Não foi possível conectar ao banco":** confira host, usuário, senha e nome do banco em `config/servers.php`.
- **Imagens do tema não aparecem:** confira se a pasta `themes/ragnaverse/img/` foi enviada inteira.
- **Textos em inglês:** o idioma está em português (`pt_br`). Algumas telas administrativas ainda têm trechos em inglês, que vêm do próprio FluxCP.

Tema e instruções: repositório `siteRagv3`, pasta `fluxcp/`.
