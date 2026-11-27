<?php if (!defined('FLUX_ROOT')) exit; ?>
<?php $rv = include dirname(__FILE__) . '/server.php'; ?>
    </main>
    <footer class="footer">
        <div class="container">
            <span>&copy; <?php echo date('Y'); ?> RagnaVerse. Todos os direitos reservados.</span>
            <ul>
                <li><a href="<?php echo $this->url('account', 'create'); ?>">Cadastro</a></li>
                <li><a href="<?php echo $this->url('pages', 'content', array('path' => 'downloads')); ?>">Download</a></li>
                <li><a href="<?php echo $this->url('ranking', 'character'); ?>">Ranking</a></li>
                <li><a href="<?php echo $this->url('news'); ?>">Notícias</a></li>
                <?php if ($rv['link_discord']): ?><li><a href="<?php echo htmlspecialchars($rv['link_discord']); ?>" target="_blank" rel="noopener noreferrer">Discord</a></li><?php endif; ?>
            </ul>
        </div>
    </footer>
</body>
</html>
