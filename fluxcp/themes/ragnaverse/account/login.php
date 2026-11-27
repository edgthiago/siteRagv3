<?php if (!defined('FLUX_ROOT')) exit; ?>
<div class="auth-page"><h2><?php echo htmlspecialchars(Flux::message('LoginHeading')) ?></h2>
<?php if (isset($errorMessage)): ?>
<p class="red"><?php echo htmlspecialchars($errorMessage) ?></p>
<?php else: ?>

<?php if ($auth->actionAllowed('account', 'create')): ?>
<p><?php printf(Flux::message('LoginPageMakeAccount'), $this->url('account', 'create')); ?></p>
<?php endif ?>

<?php endif ?>
<form action="<?php echo $this->url('account', 'login', array('return_url' => $params->get('return_url'))) ?>" method="post" class="generic-form">
	<?php if (count($serverNames) === 1): ?>
	<input type="hidden" name="server" value="<?php echo htmlspecialchars($session->loginAthenaGroup->serverName) ?>">
	<?php endif ?>
	<div class="form-card">
		<div class="field">
			<div class="label"><label for="login_username"><?php echo htmlspecialchars(Flux::message('AccountUsernameLabel')) ?></label></div>
			<div class="control"><input type="text" name="username" id="login_username" value="<?php echo htmlspecialchars($params->get('username') ?: '') ?>" /></div>
		</div>
		<div class="field">
			<div class="label"><label for="login_password"><?php echo htmlspecialchars(Flux::message('AccountPasswordLabel')) ?></label></div>
			<div class="control"><input type="password" name="password" id="login_password" /></div>
		</div>
		<?php if (count($serverNames) > 1): ?>
		<div class="field">
			<div class="label"><label for="login_server"><?php echo htmlspecialchars(Flux::message('AccountServerLabel')) ?></label></div>
			<div class="control">
				<select name="server" id="login_server"<?php if (count($serverNames) === 1) echo ' disabled="disabled"' ?>>
					<?php foreach ($serverNames as $serverName): ?>
					<option value="<?php echo htmlspecialchars($serverName) ?>"><?php echo htmlspecialchars($serverName) ?></option>
					<?php endforeach ?>
				</select>
			</div>
		</div>
		<?php endif ?>
		<?php if (Flux::config('UseLoginCaptcha')): ?>
		<div class="field">
			<?php if (Flux::config('EnableReCaptcha')): ?>
			<div class="label"><label for="register_security_code"><?php echo htmlspecialchars(Flux::message('AccountSecurityLabel')) ?></label></div>
			<div class="control"><div class="g-recaptcha" data-theme = "<?php echo $theme;?>" data-sitekey="<?php echo $recaptcha ?>"></div></div>
			<?php else: ?>
			<div class="label"><label for="register_security_code"><?php echo htmlspecialchars(Flux::message('AccountSecurityLabel')) ?></label></div>
			<div class="control">
				<div class="security-code">
					<img src="<?php echo $this->url('captcha') ?>" />
				</div>
				<input type="text" name="security_code" id="register_security_code" />
				<div style="font-size: smaller;" class="action">
					<strong><a href="javascript:refreshSecurityCode('.security-code img')"><?php echo htmlspecialchars(Flux::message('RefreshSecurityCode')) ?></a></strong>
				</div>
			</div>
			<?php endif ?>
		</div>
		<?php endif ?>
		<div class="field field-actions"><div class="control">
				<input type="submit" value="<?php echo htmlspecialchars(Flux::message('LoginButton')) ?>" />
			</div>
		</div>
	</div>
</form>
</div>
