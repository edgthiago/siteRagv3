<?php if (!defined('FLUX_ROOT')) exit; ?>
    </main>
    <footer class="footer">
        <div class="container">
            <span>&copy; <?php echo date('Y'); ?> RagnaVerse. Todos os direitos reservados.</span>
            <ul>
                <li><a href="<?php echo $this->url('account', 'create'); ?>">Cadastro</a></li>
                <li><a href="<?php echo $this->url('pages', 'content', array('path' => 'downloads')); ?>">Download</a></li>
                <li><a href="<?php echo $this->url('ranking', 'character'); ?>">Ranking</a></li>
                <li><a href="<?php echo $this->url('news'); ?>">Notícias</a></li>
            </ul>
        </div>
    </footer>
</body>
</html>
