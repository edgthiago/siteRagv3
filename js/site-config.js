/* RagnaVerse - configuracao UNICA do site (editar so aqui).
 * Carregada antes do js/v2.js em todas as paginas. Sem segredos: este arquivo e publico. */
window.RV_CONFIG = {
  // Link de convite do Discord. Vazio = todos os botoes/textos de Discord ficam escondidos.
  discord: '',

  // Meta de contas mostrada na home ("N / meta contas"). 0 = esconde a barra.
  accountGoal: 10,

  // Fuso do horario exibido no rodape.
  timezone: 'America/Sao_Paulo',

  // Dominio/URL e e-mail de contato. HOJE so documentam o que o HTML estatico usa
  // (canonical, og:url, sitemap.xml, robots.txt, config/config.php e o mailto do rodape).
  // Ao trocar de dominio, altere estes valores e depois os arquivos listados em
  // ragnarok-vps/windows-rathena.md (secao "Dominio").
  siteUrl: 'https://achadosdoethan.com.br',
  contactEmail: '' // vazio ate o dominio definitivo ter e-mail
};
