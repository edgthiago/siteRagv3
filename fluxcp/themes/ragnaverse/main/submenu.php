<?php
$subMenuLabels = array(
	'Game Logins'=>'Logins no jogo','CP Logins'=>'Logins no site','E-Mail Changes'=>'Trocas de e-mail','Password Changes'=>'Trocas de senha','Password Resets'=>'Redefinições de senha',
	'List Accounts'=>'Listar contas','View Account'=>'Ver conta','Change Password'=>'Trocar senha','Change E-mail'=>'Trocar e-mail','Change Gender'=>'Trocar gênero',
	'Transfer Credits'=>'Transferir créditos','Credit Transfer History'=>'Histórico de créditos','Go to Shopping Cart'=>'Ir ao carrinho',
	'Login'=>'Entrar','Register'=>'Cadastro','Reset Password'=>'Redefinir senha','Resend E-mail Confirmation'=>'Reenviar confirmação de e-mail',
	'List Guilds'=>'Listar guilds','Export Guild Emblems'=>'Exportar emblemas','View Status'=>'Ver status','View Status as XML'=>'Ver status em XML',
	'Characters'=>'Personagens','Chat Messages'=>'Mensagens de chat','Commands'=>'Comandos','Interactions'=>'Interações','Item Picks'=>'Itens pegos','Logins'=>'Logins',
	'PayPal Transactions'=>'Transações PayPal','Account Registrations'=>'Cadastros de contas','Account Bans'=>'Banimentos','IP Bans'=>'Bloqueios de IP',
	'Shop'=>'Loja','Go to Cart'=>'Ir ao carrinho','Checkout'=>'Pagamento','Empty Cart'=>'Esvaziar carrinho'
);
?>
<?php if (!defined('FLUX_ROOT')) exit; ?>
<?php $subMenuItems = $this->getSubMenuItems(); $menus = array() ?>
<?php if (!empty($subMenuItems)): ?>
	<div id="submenu">Menu:
	<?php foreach ($subMenuItems as $menuItem): ?>
		<?php $menus[] = sprintf('<a href="%s" class="sub-menu-item%s">%s</a>',
			$this->url($menuItem['module'], $menuItem['action']),
			$params->get('module') == $menuItem['module'] && $params->get('action') == $menuItem['action'] ? ' current-sub-menu' : '',
			htmlspecialchars(isset($subMenuLabels[$menuItem['name']]) ? $subMenuLabels[$menuItem['name']] : $menuItem['name'])) ?>
	<?php endforeach ?>
	<?php echo implode(' / ', $menus) ?>
	</div>
<?php endif ?>
