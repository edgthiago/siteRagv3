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
- **Ofuscação de pacotes: hoje NÃO bloqueia (conferido em 13/12/2026).** Está ligada no código
  (`src/config/packets.hpp`), mas o rAthena não tem chaves para o cliente 2022-04-06: o map-server sobe com
  `Packet Obfuscation: Enabled. Keys: 0x00000000, 0x00000000, 0x00000000` (`C:\rathena\logs\map-server.out.log`) e
  o XOR com zero deixa o pacote igual. Por isso o `.exe` de hoje funciona sem chaves e o roBrowser também deve
  passar, **sem recompilar nem reiniciar**. O que segue só vale se alguém definir chaves
  (`PACKET_OBFUSCATION_KEY1..3`) ou trocar o `PACKETVER` para uma data que tenha chaves: aí o roBrowser (que não
  suporta) quebra. O diagnóstico lê as chaves no log. Para desligar de vez: em `C:\rathena-ebg\src\custom\defines_post.hpp` pôr
  `#undef PACKET_OBFUSCATION`, recompilar e trocar os `.exe`, o que **reinicia o jogo** (derruba quem está jogando):
  decisão do dono. **Atenção:** o `.exe` do cliente também precisa estar sem ofuscação (no WARP/NEMO, patch
  "Disable Packet Encryption" ou chaves iguais às do servidor), senão quem joga pelo `.exe` passa a dar erro.
  Por isso o ideal é decidir isso **junto** com a pendência do cliente `.exe`. A troca dos `.exe` do servidor é a
  mesma do VIP (`install-vip.ps1 -TrocarExecutaveis`, com backup).
- **GRF em formato antigo/criptografado.** O RemoteClient só lê 0x200/0x300 sem criptografia (assinatura
  "Master of Magic" ou "Event Horizon", a do `data.grf` oficial novo). Refazer numa cópia, sem mexer no original:
  extrair tudo com o zextractor (`zextractor.exe --grf=<antigo.grf> --outdir=<pasta> --keepLettercase=true`) e
  montar o novo com `php ragnarok-vps\montar-grf.php <pasta> <novo.grf>` (0x200, nomes em CP949). Foi assim com o
  `house.grf` (0x103) em 13/12/2026: 1.236 arquivos, conferidos byte a byte. O GRF Builder (Option > Repack type >
  Repack) faz o mesmo pela janela.
- **`/jogar/` abre a home do site.** Algum `try_files`/`rewrite` solto no bloco do site está desviando antes do
  `handle`. Mover o `import` para o começo do bloco ou pôr o `try_files` do site dentro de um `handle`.
- **Arquivos do jogo não carregam (404 em `/jogar/dados/...`).** O RemoteClient foi escrito para Apache/Nginx; aqui
  o Caddy manda para `index.php` quem não existe em disco. Ele só entrega o arquivo se receber `REDIRECT_STATUS=404`
  (o "404 redirecionado" do Apache); sem isso responde **200 vazio** para tudo. O instalador já põe
  `env REDIRECT_STATUS 404` no `php_fastcgi` (corrigido em 13/12/2026). Ver também o log de arquivos faltando dele.
- **`php doctor.php` acusa "Invalid signature: 'Event Horizon c'" no `data.grf` da iRO.** Falso alarme: o doctor
  compara 15 bytes crus, o leitor de verdade (`Grf.php`) para no byte zero e aceita. Conferido: arquivos que só
  existem no `data.grf` (ex. `data/sprite/shadow.spr`) saem pelo `/jogar/dados/`.
- **wsproxy antigo** (1.2.32, de 2017) em Node 22: se o serviço cair, ver `C:\ragnaverse\robrowser\wsproxy.err.log`.
- **Banda.** Cada jogador novo baixa centenas de MB. Com 2 jogadores tudo bem; repensar antes de divulgar.

## Se der certo

Só depois do teste: decidir com o dono se vira página pública (tirar a senha, botão "Jogar no navegador" na home,
lista honesta do que funciona e do que não funciona). Até lá o site **não menciona** jogar no navegador.
