# Jogar no navegador (TESTE)

Objetivo: descobrir se o RagnaVerse roda no navegador com o **roBrowserLegacy** (cliente de Ragnarok em JavaScript,
código aberto, GPL-3.0) antes de prometer isso no site. Enquanto for teste, a página fica **escondida e com senha**:
não entra no menu, no sitemap nem em nenhum texto do site.

## Como funciona

```
navegador ──https──> Caddy /jogar/         página do roBrowser (C:\ragnaverse\robrowser\www\jogar)
          ──https──> Caddy /jogar/dados/   arquivos do jogo, tirados dos GRFs pelo RemoteClient-PHP (php-cgi :9000)
          ──wss────> Caddy /jogar/ws/  ──> wsproxy 127.0.0.1:5999 ──> rAthena 127.0.0.1:6900 / 6121 / 5121
```

- O navegador não abre conexão direta com as portas do jogo. O **wsproxy** (serviço `RagnaVerse-WSProxy`) faz a ponte
  e só aceita as 3 portas do jogo na própria VPS. Ele não fica aberto a outros destinos e não abre porta nova no
  firewall: só escuta em 127.0.0.1.
- O código de terceiros fica **fora do repositório**, em `C:\ragnaverse\robrowser` (igual ao eBG e aos eventos).
  O instalador baixa versões fixas (commit conferido em 09/12/2026) direto do GitHub oficial do projeto.
- Os GRFs não são copiados: viram *hard links* para os do cliente (não ocupam espaço a mais).
- O jogo (rAthena) **não é reiniciado**. O Caddy é só recarregado (o site não cai).

## Antes de instalar

1. **Cliente do jogo** em `C:\ragnaverse-client` (a mesma pendência do `.exe`). Sem os GRFs não há o que mostrar.
2. **Node.js 22 ou mais novo** (instalador LTS de https://nodejs.org). Só ele é novo na VPS.
3. Rodar o diagnóstico, que **só lê** e diz o que falta:

```powershell
cd C:\Users\Administrator\siteRagv3\ragnarok-vps
.\install-robrowser.ps1
```

O diagnóstico confere: Node/npm/nssm, PHP com `zlib` e `mbstring` (e `gd`), Caddy e o bloco do domínio no Caddyfile,
as portas do jogo, o `PACKETVER`, a **ofuscação de pacotes** e a versão dos GRFs (precisam ser 0x200 ou 0x300).

## Instalar

```powershell
.\install-robrowser.ps1 -Instalar -Cliente C:\ragnaverse-client
```

Pede a senha da página (usuário `ragnaverse`). A senha vira hash no Caddyfile: o texto da senha não fica salvo em
lugar nenhum. Guarde-a em `C:\ragnaverse-secrets.txt`.

O que ele faz, em ordem: backup do Caddyfile em `C:\backups\robrowser-<data>`, build do roBrowser (alguns minutos),
RemoteClient-PHP + GRFs + `php doctor.php`, serviço do wsproxy, `/jogar/` no Caddyfile (via `import` de
`C:\ragnaverse\caddy-jogar.caddy`). Antes de recarregar, roda `caddy validate`; depois confere que o site responde
200 e que `/jogar/` pede senha. Se o Caddyfile der erro ou o site parar, **volta o original sozinho**.

A conferência também olha o **conteúdo** do 401: sem senha, `/jogar/` e `/jogar/Online.js` têm que voltar 401
**vazios**. Se voltarem 401 com o arquivo inteiro (achado em 14/12/2026: `Online.js` com 13 MB), a senha não protege
nada. A causa provável é o `handle_errors` do Caddyfile servir arquivos para qualquer erro, 401 incluído. Correção
(na VPS, com backup): no `handle_errors`, servir a página de erro só para 404
(`@404 expression {err.status_code} == 404`) e responder os outros códigos com `respond {err.status_code}`. Depois,
`caddy validate`, reload e rodar `.\install-robrowser.ps1` sem argumento (o diagnóstico repete essa conferência).

## Desfazer

```powershell
.\install-robrowser.ps1 -Restaurar C:\backups\robrowser-<data>
.\install-robrowser.ps1 -Restaurar C:\backups\robrowser-<data> -ApagarArquivos   # também apaga C:\ragnaverse\robrowser
```

## O que testar (anotar o resultado aqui embaixo)

Abrir `https://achadosdoethan.com.br/jogar/` no computador e no celular, com a conta de teste (não a GM `iori`):

- [ ] tela de login aparece; login e escolha de personagem
- [ ] entra em Prontera; andar, NPC, loja, inventário, equipar
- [ ] matar monstro, drop, upar; skills
- [ ] chat, grupo, guilda; o sócio no `.exe` vê quem está no navegador (e o contrário)
- [ ] NPCs nossos: Sala de Eventos, Porteiro VIP, `@eventos`, `@pontos`
- [ ] Battleground (sala e partida)
- [ ] celular: dá para jogar ou só abre?
- [ ] tempo do primeiro carregamento e consumo de banda da VPS

## Problemas conhecidos / prováveis

- **Cliente 2022.** A documentação do roBrowser diz que todas as versões funcionam, mas que **faltam mais recursos
  quanto mais nova a data**; recomenda clientes antes de 2015. O nosso é `PACKETVER 20220406`. Esperar telas
  faltando. Trocar o `PACKETVER` do servidor afetaria o `.exe` também: **não fazer sem decidir com o dono**.
- **Ofuscação de pacotes (bloqueio provável).** O roBrowser não suporta, e o rAthena vem com ela **ligada por
  padrão** para clientes de 2011 em diante (`src/config/packets.hpp`). Se o diagnóstico acusar "ofuscação ligada", o
  login falha com pacote inválido. Para desligar: em `C:\rathena-ebg\src\custom\defines_post.hpp` pôr
  `#undef PACKET_OBFUSCATION`, recompilar e trocar os `.exe`, o que **reinicia o jogo** (derruba quem está jogando):
  decisão do dono. **Atenção:** o `.exe` do cliente também precisa estar sem ofuscação (no WARP/NEMO, patch
  "Disable Packet Encryption" ou chaves iguais às do servidor), senão quem joga pelo `.exe` passa a dar erro.
  Por isso o ideal é decidir isso **junto** com a pendência do cliente `.exe`. A troca dos `.exe` do servidor é a
  mesma do VIP (`install-vip.ps1 -TrocarExecutaveis`, com backup).
  **No RagnaVerse (14/12/2026) isso não é bloqueio:** a ofuscação está ligada no código, mas o map-server sobe com
  `Packet Obfuscation: Enabled. Keys: 0x00000000, 0x00000000, 0x00000000`. Com as 3 chaves zeradas, a chave de cada
  pacote é sempre 0 (`clif.cpp`: `k0*k1+k2`) e o XOR não muda nada, ou seja, na prática os pacotes já vão sem
  ofuscação (é por isso que o `.exe` atual funciona). O diagnóstico lê essa linha do `map-server.out*.log` e não
  acusa mais. **Não recompilar por causa disso.**
- **`data.grf` do iRO com assinatura "Event Horizon".** Não é erro: o cabeçalho é igual ao comum e o `Grf.php` do
  RemoteClient aceita (`SIG_EH3`). Testado em 14/12/2026: 0x300, 320 mil arquivos, `.spr`/`.act`/`.bmp` extraídos
  certos. Só o `StartupValidator.php` (usado no `/api/validate` e no `doctor.php`) reclama; ele não bloqueia o
  carregamento.
- **Mapa não carrega (fica na tela de loading).** Achado em 14/12/2026: no console (F12) aparecia
  `Cannot read properties of null (reading '2')` em `GUIComponent.updateUI` ← `Packets.onUIOpen`. O servidor manda
  abrir a janela de Presença (ZC_UI_OPEN tipo 7) e o roBrowser não entende as datas do `System/CheckAttendance.lub`
  do iRO; o erro para o processamento dos pacotes. Correção: `enableCheckAttendance: false` no `Config.local.js`
  (o instalador já gera assim). Depois, Ctrl+F5 no navegador.
- **"Can't find file new_5-1.rsw" (mapas com apelido).** Mapas como `new_*`, `pvp_n_*`, `force_*` e `guild_vs1-*`
  não têm arquivo próprio: o `resnametable.txt` aponta para outro (`new_5-1.rsw#new_zone01.rsw#`). Achado em
  14/12/2026: o roBrowser mandava os apelidos ao carregador de mapas (outro processo do navegador) antes de ler o
  `resnametable`, e o carregador ficava sem eles. O instalador aplica um patch de 1 linha no `Online.js`
  (reenvia `CLIENT_FILES_ALIAS` quando `DB.isLoaded = true`). Backup do original: `Online.js.bak-20261214`.
- **GRF em formato antigo/criptografado.** O RemoteClient só lê 0x200/0x300 sem criptografia. Refazer com
  GRF Builder (Option > Repack type > Repack) numa cópia.
- **`/jogar/` abre a home do site.** Algum `try_files`/`rewrite` solto no bloco do site está desviando antes do
  `handle`. Mover o `import` para o começo do bloco ou pôr o `try_files` do site dentro de um `handle`.
- **Arquivos do jogo não carregam (404 em `/jogar/dados/...`).** O RemoteClient foi escrito para Apache/Nginx; aqui
  o Caddy manda para `index.php` quem não existe em disco. Ver `php doctor.php` e o log de arquivos faltando dele.
- **wsproxy antigo** (1.2.32, de 2017) em Node 22: se o serviço cair, ver `C:\ragnaverse\robrowser\wsproxy.err.log`.
- **Banda.** Cada jogador novo baixa centenas de MB. Com 2 jogadores tudo bem; repensar antes de divulgar.

## Se der certo

Só depois do teste: decidir com o dono se vira página pública (tirar a senha, botão "Jogar no navegador" na home,
lista honesta do que funciona e do que não funciona). Até lá o site **não menciona** jogar no navegador.
