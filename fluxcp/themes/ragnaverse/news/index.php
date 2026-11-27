<?php 
if (!defined('FLUX_ROOT')) exit;
?>           
<h2><?php echo htmlspecialchars(Flux::message('CMSNewsHeader')) ?></h2>
<?php if($newstype == '1'):?>
	<?php if($news): ?>
	<div class="news-feed">
		<?php foreach($news as $nrow):?>
			<h3><?php echo $nrow->title ?></h3>
			<div class="newsCont">
				<span class="newsDate"><small><?php echo date('d/m/Y',strtotime($nrow->created))?> · <?php echo htmlspecialchars($nrow->author) ?></small></span>
				<p><?php echo $nrow->body ?></p>
				<?php if($nrow->created != $nrow->modified && Flux::config('CMSDisplayModifiedBy')):?>
					<small><?php echo htmlspecialchars(Flux::message('CMSModifiedLabel')) ?> : <?php echo date('m-d-y',strtotime($nrow->modified))?></small>
				<?php endif; ?>
				<?php if($nrow->link): ?>
					<a class="news_link" href="<?php echo $nrow->link ?>"><small><?php echo htmlspecialchars(Flux::message('CMSNewsLink')) ?></small></a>
					<div class="clear"></div>
				<?php endif; ?>
			</div>
		<?php endforeach; ?> 
	</div>
	<?php else: ?>
		<p>
			<?php echo htmlspecialchars(Flux::message('CMSNewsEmpty')) ?><br/><br/>
		</p>
	<?php endif ?>



<?php elseif($newstype == '2'):?>
	<?php if(isset($xml) && isset($xml->channel)): ?>
	<div class="news-feed">
		<?php foreach($xml->channel->item as $rssItem): ?>
			<?php $i = isset($i) ? $i + 1 : 1; if($i <= $newslimit): ?>
				<h3><?php echo $rssItem->title ?></h3>
				<div class="newsCont">
					<span class="newsDate"><small><?php echo date('d/m/Y',strtotime($rssItem->pubDate))?></small></span>
					<p><?php echo $rssItem->description ?></p>
					<a class="news_link" href="<?php echo $rssItem->link ?>"><small><?php echo htmlspecialchars(Flux::message('CMSNewsLink')) ?></small></a>
					<div class="clear"></div>
				</div>
			<?php endif ?>
		<?php endforeach; ?> 
	</div>
	<?php else: ?>
		<p>
			<?php echo htmlspecialchars(Flux::message('CMSNewsRSSNotFound')) ?><br/><br/>
		</p>
	<?php endif ?>

<?php else: ?>
		<p>Notícias não configuradas.</p>

<?php endif ?>
