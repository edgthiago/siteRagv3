<?php if (!defined('FLUX_ROOT')) exit; ?>
<div class="auth-page admin-form"><h2><?php echo htmlspecialchars(Flux::message('IpbanAddHeading')) ?></h2>
<?php if (!empty($errorMessage)): ?>
	<p class="red"><?php echo htmlspecialchars($errorMessage) ?></p>
<?php endif ?>
<form action="<?php echo $this->urlWithQs ?>" method="post" class="generic-form">
	<input type="hidden" name="addipban" value="1" />
	<div class="form-card">
		<div class="field">
			<div class="label"><label for="list"><?php echo htmlspecialchars(Flux::message('IpbanIpAddressLabel')) ?></label></div>
			<div class="control"><input type="text" name="list" id="list" value="<?php echo htmlspecialchars($params->get('list') ?: '') ?>" /></div>
			<div class="control"><p><?php echo htmlspecialchars(Flux::message('IpbanIpAddressInfo')) ?></p></div>
		</div>
		<div class="field">
			<div class="label"><label for="reason"><?php echo htmlspecialchars(Flux::message('IpbanReasonLabel')) ?></label></div>
			<div class="control">
				<textarea name="reason" id="reason" class="reason"><?php echo htmlspecialchars($params->get('reason') ?: '') ?></textarea>
			</div>
			<div class="control"></div>
		</div>
		<div class="field">
			<div class="label"><label><?php echo htmlspecialchars(Flux::message('IpbanUnbanDateLabel')) ?></label></div>
			<div class="control"><?php echo $this->dateTimeField('rtime', ($rtime=$params->get('rtime')) ? $rtime : null) ?></div>
			<div class="control"></div>
		</div>
		<div class="field">
			<div class="control"></div>
			<div class="control"><input type="submit" value="<?php echo htmlspecialchars(Flux::message('IpbanAddButton')) ?>" /></div>
		</div>
	</div>
</form>
</div>
