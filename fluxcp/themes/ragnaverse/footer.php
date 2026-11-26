<?php if (!defined('FLUX_ROOT')) exit; ?>
    </main>
    <footer class="footer-expandido novo-footer">
        <div class="footer-main container">
            <div class="footer-col">
                <img src="<?php echo $this->themePath('img/emblema.png') ?>" alt="RagnaVerse" class="emblema emblema-footer">
                <p>O RagnaVerse é o servidor mais inovador do Brasil, com foco em diversão, equilíbrio e comunidade.</p>
                <div class="footer-status">
                    <span class="status-dot online"></span> Servidor Online
                </div>
            </div>
            <div class="footer-col">
                <h4>Links Rápidos</h4>
                <ul>
                    <li><a href="<?php echo $this->url('account', 'create'); ?>">Cadastro</a></li>
                    <li><a href="<?php echo $this->url('pages', 'content', array('path' => 'downloads')); ?>">Download</a></li>
                    <li><a href="<?php echo $this->url('ranking', 'character'); ?>">Ranking</a></li>
                    <li><a href="<?php echo $this->url('news'); ?>">Notícias</a></li>
                </ul>
            </div>
            <div class="footer-col">
                <h4>Redes Sociais</h4>
                <ul class="footer-social">
                    <li><a href="#"><img src="<?php echo $this->themePath('img/discord.svg') ?>" alt="Discord"></a></li>
                    <li><a href="#"><img src="<?php echo $this->themePath('img/instagram.svg') ?>" alt="Instagram"></a></li>
                    <li><a href="#"><img src="<?php echo $this->themePath('img/facebook.svg') ?>" alt="Facebook"></a></li>
                </ul>
            </div>
        </div>
        <div class="footer-copy">
            <p>&copy; <?php echo date('Y'); ?> RagnaVerse. Todos os direitos reservados.</p>
        </div>
    </footer>
    <script src="<?php echo $this->themePath('js/main.js') ?>"></script>
</body>
</html>
