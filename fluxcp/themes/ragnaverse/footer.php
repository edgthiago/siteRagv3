<?php if (!defined("FLUX_ROOT")) exit; /* FOOTER.PHP - Template para FluxCP */ ?>
    </main>
    <footer class="footer-expandido novo-footer">
        <div class="footer-main container">
            <div class="footer-col">
                <img src="<?php echo $this->themePath; ?>/img/logo.png" alt="RagnaVerse Logo" class="footer-logo">
                <p>O RagnaVerse é o servidor mais inovador do Brasil, com foco em diversão, equilíbrio e comunidade.</p>
                <div class="footer-status">
                    <span class="status-dot online"></span> Servidor Online
                </div>
            </div>
            <div class="footer-col">
                <h4>Links Rápidos</h4>
                <ul>
                    <li><a href="<?php echo $this->url('register'); ?>">Cadastro</a></li>
                    <li><a href="<?php echo $this->url('download'); ?>">Download</a></li>
                    <li><a href="<?php echo $this->url('ranking'); ?>">Ranking</a></li>
                    <li><a href="<?php echo $this->url('support'); ?>">Suporte</a></li>
                </ul>
            </div>
            <div class="footer-col">
                <h4>Redes Sociais</h4>
                <ul class="footer-social">
                    <li><a href="#"><img src="<?php echo $this->themePath; ?>/img/discord.png" alt="Discord"></a></li>
                    <li><a href="#"><img src="<?php echo $this->themePath; ?>/img/instagram.png" alt="Instagram"></a></li>
                    <li><a href="#"><img src="<?php echo $this->themePath; ?>/img/facebook.png" alt="Facebook"></a></li>
                </ul>
            </div>
        </div>
        <div class="footer-copy">
            <p>&copy; <?php echo date('Y'); ?> RagnaVerse. Todos os direitos reservados.</p>
        </div>
    </footer>
    <script src="<?php echo $this->themePath; ?>/js/main.js"></script>
</body>
</html>
