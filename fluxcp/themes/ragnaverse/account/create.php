<?php if (!defined('FLUX_ROOT')) exit; ?>
<div class="auth-page"><h2><?php echo htmlspecialchars(Flux::message('AccountCreateHeading')) ?></h2>
<p><?php printf(htmlspecialchars(Flux::message('AccountCreateInfo')), '<a href="'.$this->url('service', 'tos').'">'.Flux::message('AccountCreateTerms').'</a>') ?></p>
<?php if (Flux::config('RequireEmailConfirm')): ?>
<p><strong>Nota:</strong> Informe um e-mail válido: você precisará confirmar a conta antes de entrar.</p>
<?php endif ?>
<p><strong>Nota:</strong> <?php echo sprintf("Sua senha deve ter entre %d e %d caracteres.", Flux::config('MinPasswordLength'), Flux::config('MaxPasswordLength')) ?></p>
<?php if (Flux::config('PasswordMinUpper') > 0): ?>
<p><strong>Nota:</strong> <?php echo sprintf(Flux::message('PasswordNeedUpper'), Flux::config('PasswordMinUpper')) ?></p>
<?php endif ?>
<?php if (Flux::config('PasswordMinLower') > 0): ?>
<p><strong>Nota:</strong> <?php echo sprintf(Flux::message('PasswordNeedLower'), Flux::config('PasswordMinLower')) ?></p>
<?php endif ?>
<?php if (Flux::config('PasswordMinNumber') > 0): ?>
<p><strong>Nota:</strong> <?php echo sprintf(Flux::message('PasswordNeedNumber'), Flux::config('PasswordMinNumber')) ?></p>
<?php endif ?>
<?php if (Flux::config('PasswordMinSymbol') > 0): ?>
<p><strong>Nota:</strong> <?php echo sprintf(Flux::message('PasswordNeedSymbol'), Flux::config('PasswordMinSymbol')) ?></p>
<?php endif ?>
<?php if (!Flux::config('AllowUserInPassword')): ?>
<p><strong>Nota:</strong> <?php echo Flux::message('PasswordContainsUser') ?></p>
<?php endif ?>
<?php if (isset($errorMessage)): ?>
<p class="red" style="font-weight: bold"><?php echo htmlspecialchars($errorMessage) ?></p>
<?php endif ?>
<form action="<?php echo $this->url ?>" method="post" class="generic-form">
	<?php if (count($serverNames) === 1): ?>
	<input type="hidden" name="server" value="<?php echo htmlspecialchars($session->loginAthenaGroup->serverName) ?>">
	<?php endif ?>
	<div class="form-card">
		<?php if (count($serverNames) > 1): ?>
		<div class="field">
			<div class="label"><label for="register_server"><?php echo htmlspecialchars(Flux::message('AccountServerLabel')) ?></label></div>
			<div class="control">
				<select name="server" id="register_server"<?php if (count($serverNames) === 1) echo ' disabled="disabled"' ?>>
				<?php foreach ($serverNames as $serverName): ?>
					<option value="<?php echo htmlspecialchars($serverName) ?>"<?php if ($params->get('server') == $serverName) echo ' selected="selected"' ?>><?php echo htmlspecialchars($serverName) ?></option>
				<?php endforeach ?>
				</select>
			</div>
		</div>
		<?php endif ?>

		<div class="field">
			<div class="label"><label for="register_username"><?php echo htmlspecialchars(Flux::message('AccountUsernameLabel')) ?></label></div>
			<div class="control"><input type="text" name="username" id="register_username" value="<?php echo htmlspecialchars($params->get('username') ?: '') ?>" /></div>
		</div>

		<div class="field">
			<div class="label"><label for="register_password"><?php echo htmlspecialchars(Flux::message('AccountPasswordLabel')) ?></label></div>
			<div class="control"><input type="password" name="password" id="register_password" /></div>
		</div>

		<div class="field">
			<div class="label"><label for="register_confirm_password"><?php echo htmlspecialchars(Flux::message('AccountPassConfirmLabel')) ?></label></div>
			<div class="control"><input type="password" name="confirm_password" id="register_confirm_password" /></div>
		</div>

		<div class="field">
			<div class="label"><label for="register_email_address"><?php echo htmlspecialchars(Flux::message('AccountEmailLabel')) ?></label></div>
			<div class="control"><input type="text" name="email_address" id="register_email_address" value="<?php echo htmlspecialchars($params->get('email_address') ?: '') ?>" /></div>
		</div>

		<div class="field">
			<div class="label"><label for="register_email_address"><?php echo htmlspecialchars(Flux::message('AccountEmailLabel2')) ?></label></div>
			<div class="control"><input type="text" name="email_address2" id="register_email_address2" value="<?php echo htmlspecialchars($params->get('email_address2') ?: '') ?>" /></div>
		</div>

		<div class="field">
			<div class="label"><label><?php echo htmlspecialchars(Flux::message('AccountGenderLabel')) ?></label></div>
			<div class="control">
				<p>
					<label><input type="radio" name="gender" id="register_gender_m" value="M"<?php if ($params->get('gender') === 'M') echo ' checked="checked"' ?> /> <?php echo $this->genderText('M') ?></label>
					<label><input type="radio" name="gender" id="register_gender_f" value="F"<?php if ($params->get('gender') === 'F') echo ' checked="checked"' ?> /> <?php echo $this->genderText('F') ?></label>
					<strong title="<?php echo htmlspecialchars(Flux::message('AccountCreateGenderInfo')) ?>">?</strong>
				</p>
			</div>
		</div>

		<div class="field">
			<div class="label"><label><?php echo htmlspecialchars(Flux::message('AccountBirthdateLabel')) ?></label></div>
			<div class="control"><?php echo $this->dateField('birthdate',null,0) ?></div>
		</div>

		<?php if (Flux::config('UseCaptcha')): ?>
		<div class="field">
			<?php if (Flux::config('ReCaptchaPublicKey') === '...' || Flux::config('ReCaptchaPrivateKey') === '...'): ?>
            <div class="label"><label for="register_security_code"><?php echo htmlspecialchars(Flux::message('AccountSecurityLabel')) ?></label></div>
			<div class="control"><div class="no-recaptcha" style="color: red"><?php echo htmlspecialchars(Flux::message('AccountRecaptchaKey')) ?></div></div>
			<?php else: ?>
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
			<?php endif ?>
		</div>
		<?php endif ?>

		<div class="field field-actions"><div class="control">
				<div style="margin-bottom: 5px">
					<?php printf(htmlspecialchars(Flux::message('AccountCreateInfo2')), '<a href="'.$this->url('service', 'tos').'">'.Flux::message('AccountCreateTerms').'</a>') ?>
				</div>
				<div>
					<button type="submit"><strong><?php echo htmlspecialchars(Flux::message('AccountCreateButton')) ?></strong></button>
				</div>
			</div>
		</div>
	</div>
</form>
</div>
