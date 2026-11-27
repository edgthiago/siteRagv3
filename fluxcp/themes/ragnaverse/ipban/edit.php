<?php if (!defined('FLUX_ROOT')) exit; ?>
<div class="auth-page admin-form"><h2><?php echo htmlspecialchars(Flux::message('IpbanEditHeading')) ?></h2>
<?php if ($ipban): ?>
	<?php if (!empty($errorMessage)): ?>
		<p class="red"><?php echo htmlspecialchars($errorMessage) ?></p>
	<?php endif ?>
	<form action="<?php echo $this->urlWithQs ?>" method="post" class="generic-form">
		<input type="hidden" name="modipban" value="1" />
		<div class="form-card">
			<div class="field">
				<div class="label"><label for="list"><?php echo htmlspecialchars(Flux::message('IpbanIpAddressLabel')) ?></label></div>
				<div class="control"><input type="text" name="newlist" id="list"
						value="<?php echo htmlspecialchars(($list=$params->get('newlist')) ? $list : $ipban->list) ?>" /></div>
				<div class="control"><p><?php echo htmlspecialchars(Flux::message('IpbanIpAddressInfo')) ?></p></div>
			</div>
			<div class="field">
				<div class="label"><label for="reason"><?php echo htmlspecialchars(Flux::message('IpbanReasonLabel')) ?></label></div>
				<div class="control">
					<textarea name="reason" id="reason" class="reason"><?php
						echo htmlspecialchars(($reason=$params->get('reason')) ? $reason : $ipban->reason)
					?></textarea>
				</div>
				<div class="control"></div>
			</div>
			<div class="field">
				<div class="label"><label><?php echo htmlspecialchars(Flux::message('IpbanUnbanDateLabel')) ?></label></div>
				<div class="control"><?php echo $this->dateTimeField('rtime', ($rtime=$params->get('rtime')) ? $rtime : $ipban->rtime) ?></div>
				<div class="control"></div>
			</div>
			<div class="field">
				<div class="label"><label for="edit_reason"><?php echo htmlspecialchars(Flux::message('IpbanEditReasonLabel')) ?></label></div>
				<div class="control">
					<textarea name="edit_reason" id="edit_reason" class="edit_reason"><?php
						echo htmlspecialchars(($editReason=$params->get('edit_reason')) ? $editReason : '')
					?></textarea>
				</div>
				<div class="control"></div>
			</div>
			<div class="field">
				<div class="control"></div>
				<div class="control"><input type="submit" value="<?php echo htmlspecialchars(Flux::message('IpbanEditButton')) ?>" /></div>
			</div>
		</div>
	</form>
<?php else: ?>
<p>Bloqueio de IP não encontrado. <a href="javascript:history.go(-1)">Go back</a>.</p>
<?php endif ?>
</div>
