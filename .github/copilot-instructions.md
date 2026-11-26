# Copilot Instructions for RagnaVerse Website (FluxCP Ready)

## Visão Geral
Este projeto é um site premium para servidor de Ragnarok, com foco em visual moderno, responsividade, SEO, acessibilidade e compatibilidade total com FluxCP. O código é modular, pronto para integração futura com FluxCP, e segue padrões premium de UI/UX.

## Estrutura Principal
- **index.html**: Página inicial, centraliza hero, slider, status/comunidade, galeria, calendário de eventos, doações, footer expandido.
- **css/style.css**: Estilos globais, responsividade, glassmorphism, gradientes, microinterações, animações.
- **js/main.js**: Slider, lightbox, timers, interatividade básica.
- **fluxcp/themes/ragnaverse/ (header.php, footer.php, main/index.php)**: Arquivos prontos para integração com FluxCP (mantêm modularidade e separação de layout).

## Padrões e Convenções
- **Sem ranking, depoimentos ou widgets quebrados**: Removidos por padrão.
- **Headers/footers padronizados**: Use os arquivos em fluxcp/themes/ragnaverse/ para garantir compatibilidade.
- **SEO e acessibilidade**: Meta tags, roles semânticas, alt detalhado, ARIA parcial.
- **Responsividade**: Grid e flex, breakpoints otimizados, lazy loading em imagens.
- **Efeitos premium**: Glassmorphism, gradientes, fade-in, hover, microinterações.
- **Links sociais e Discord**: Só adicionar URLs reais; widgets sem destino são removidos.
- **Doações**: Cards para PIX, PagSeguro, PayPal, com botão copiar e links funcionais.
- **Galeria**: Lightbox customizado, suporte a imagens e vídeo YouTube.
- **Calendário de eventos**: Cards com timers dinâmicos, datas futuras, contagem regressiva.

## Fluxo de Desenvolvimento
- **Não há build/test automatizado**: O projeto é estático, basta editar e abrir no navegador.
- **Debug**: Use DevTools para inspecionar layout, responsividade e JS.
- **Adição de páginas**: Siga o padrão modular, reaproveite header/footer e estilos.
- **Integração com FluxCP**: Mantenha separação de layout nos arquivos em fluxcp/themes/ragnaverse/. Não misture lógica do painel com o site principal.

## Exemplos de Padrão
- Para adicionar um novo card de benefício:
  ```html
  <div class="diferencial-card glass">
    <img src="assets/icon-novo.png" alt="Ícone novo" width="54" height="54" loading="lazy" />
    <h3>Novo Benefício</h3>
    <p>Descrição do benefício.</p>
  </div>
  ```
- Para criar um novo evento no calendário:
  ```html
  <div class="evento-card glass" style="...">
    <h3 style="color:#00fff7;">Novo Evento</h3>
    <p style="color:#eaf0fa;">Data e hora</p>
    <div class="evento-timer"><span>Começa em:</span><span class="timer" data-date="YYYY-MM-DDTHH:MM:SS-03:00">00:00:00</span></div>
    <p style="color:#fffbe7;">Descrição do evento.</p>
  </div>
  ```

## Integrações e Dependências
- **Google Fonts**: MedievalSharp.
- **Discord Widget**: iframe embed.
- **Nenhum framework JS/CSS externo** além do que está declarado.

## Recomendações para Agentes
- Priorize modularidade e compatibilidade com FluxCP.
- Mantenha o visual premium e responsivo.
- Remova duplicidades e elementos não utilizados.
- Siga os exemplos de padrão para novas seções.
- Não adicione widgets ou links sem destino real.

---

Seções incompletas ou dúvidas? Solicite feedback ao usuário para ajustar instruções conforme necessário.
