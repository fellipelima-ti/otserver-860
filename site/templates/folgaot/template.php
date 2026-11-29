<?php
defined('MYAAC') or die('Direct access not allowed!');

// FolgaOt - layout do site
$menus = get_template_menus();
if (empty($menus) && is_array(config('menus'))) {
	// primeira vez com este tema: cria os menus padrao (menus.php) no banco
	\MyAAC\Plugins::installMenus('folgaot', config('menus'));
	$folgaCache = \MyAAC\Cache\Cache::getInstance();
	if ($folgaCache->enabled() && method_exists($folgaCache, 'delete')) {
		$folgaCache->delete('template_menus_folgaot');
	}
	$menus = get_template_menus();
}

// Top 5 por level (sem GMs e sem os personagens-modelo do site)
$folgaTop = [];
try {
	$q = $db->query("SELECT `name`, `level`, `vocation` FROM `players` WHERE `group_id` = 1 AND `name` NOT LIKE '% Sample' ORDER BY `level` DESC, `experience` DESC LIMIT 5");
	if ($q) {
		foreach ($q->fetchAll() as $r) {
			$folgaTop[] = $r;
		}
	}
} catch (Throwable $e) {
}

$folgaVocacoes = config('vocations') ?? [];
$folgaUri = trim(explode('?', URI)[0] ?? '', '/');
?>
<!DOCTYPE html>
<html lang="pt-br">
<head>
	<?php echo template_place_holder('head_start'); ?>
	<meta name="viewport" content="width=device-width, initial-scale=1" />
	<link rel="preconnect" href="https://fonts.googleapis.com" />
	<link href="https://fonts.googleapis.com/css2?family=Cinzel:wght@600;800&family=Open+Sans:wght@400;600;700&display=swap" rel="stylesheet" />
	<link rel="stylesheet" href="<?php echo $template_path; ?>/style.css" type="text/css" />
	<script type="text/javascript" src="tools/basic.js"></script>
	<?php echo template_place_holder('head_end'); ?>
</head>
<body>
<?php echo template_place_holder('body_start'); ?>

<header class="fo-topo">
	<a href="<?php echo getLink('news'); ?>" class="fo-topo-arte" style="background-image:url(<?php echo $template_path; ?>/images/topo.jpg)" aria-label="<?php echo htmlspecialchars($config['lua']['serverName']); ?>"></a>
	<div class="fo-topo-botoes">
		<a class="fo-botao fo-botao-vermelho" href="<?php echo getLink('account/create'); ?>">Criar conta</a>
		<a class="fo-botao fo-botao-dourado" href="<?php echo getLink('baixar'); ?>">Baixar cliente</a>
	</div>
</header>

<nav class="fo-menu">
	<input type="checkbox" id="fo-menu-abrir" class="fo-menu-abrir" />
	<label for="fo-menu-abrir" class="fo-menu-icone">&#9776; Menu</label>
	<ul>
	<?php foreach ($config['menu_categories'] as $id => $cat) {
		if (empty($menus[$id])) {
			continue;
		}
		$ativo = false;
		foreach ($menus[$id] as $link) {
			if ($link['link'] !== '' && $folgaUri !== '' && strpos($folgaUri, trim($link['link'], '/')) === 0) {
				$ativo = true;
			}
		}
		if ($id == MENU_CATEGORY_NEWS && $folgaUri === '') {
			$ativo = true;
		}
		?>
		<li class="<?php echo $ativo ? 'ativo' : ''; ?>">
			<span><?php echo htmlspecialchars($cat['name']); ?></span>
			<div class="fo-submenu">
			<?php foreach ($menus[$id] as $link) { ?>
				<a href="<?php echo $link['link_full']; ?>" <?php echo $link['target_blank']; ?>><?php echo $link['name']; ?></a>
			<?php } ?>
			</div>
		</li>
	<?php } ?>
	</ul>
</nav>

<div class="fo-corpo">
	<aside class="fo-lateral">
		<section class="fo-caixa">
			<h3>Minha conta</h3>
			<?php if ($logged) { ?>
				<p class="fo-ola">Ola, <b><?php echo htmlspecialchars($account_logged->getName() ?: $account_logged->getEmail()); ?></b>!</p>
				<a class="fo-link" href="<?php echo getLink('account/manage'); ?>">Gerenciar conta</a>
				<a class="fo-link" href="<?php echo getLink('account/character/create'); ?>">Criar personagem</a>
				<a class="fo-link" href="<?php echo getLink('account/password'); ?>">Trocar senha</a>
				<a class="fo-link" href="<?php echo getLink('account/logout'); ?>">Sair</a>
			<?php } else { ?>
				<form action="<?php echo getLink('account/manage'); ?>" method="post" class="fo-login">
					<?php echo csrf(true); ?>
					<input type="text" name="account_login" placeholder="Conta" maxlength="30" />
					<input type="password" name="password_login" placeholder="Senha" maxlength="29" />
					<button type="submit" class="fo-botao fo-botao-vermelho">Entrar</button>
				</form>
				<a class="fo-link" href="<?php echo getLink('account/create'); ?>">Criar conta gratis</a>
				<a class="fo-link" href="<?php echo getLink('account/lost'); ?>">Esqueci a senha</a>
			<?php } ?>
		</section>

		<section class="fo-caixa">
			<h3>Servidor</h3>
			<?php if ($status['online']) { ?>
				<p class="fo-status fo-online">&#9679; Online</p>
				<p><b><?php echo (int)$status['players']; ?></b> jogadores online</p>
				<?php if (!empty($status['uptimeReadable'])) { ?><p>Ligado ha <?php echo $status['uptimeReadable']; ?></p><?php } ?>
			<?php } else { ?>
				<p class="fo-status fo-offline">&#9679; Offline</p>
			<?php } ?>
			<p class="fo-ip">IP: <b><?php echo htmlspecialchars($config['lua']['ip'] ?? '127.0.0.1'); ?></b> &middot; Versao 8.60</p>
		</section>
	</aside>

	<main class="fo-conteudo">
		<div class="fo-trilha"><a href="<?php echo getLink('news'); ?>"><?php echo htmlspecialchars($config['lua']['serverName']); ?></a> &raquo; <?php echo $title; ?></div>
		<div class="fo-pagina">
			<?php echo tickers() . template_place_holder('center_top') . $content; ?>
		</div>
	</main>

	<aside class="fo-lateral">
		<section class="fo-caixa">
			<h3>Top 5 level</h3>
			<?php if (count($folgaTop) == 0) { ?>
				<p>Ninguem no ranking ainda.</p>
			<?php } else { ?>
				<ol class="fo-top">
				<?php foreach ($folgaTop as $i => $p) { ?>
					<li><a href="<?php echo getPlayerLink($p['name'], false); ?>"><?php echo htmlspecialchars($p['name']); ?></a>
						<span><?php echo (int)$p['level']; ?> &middot; <?php echo htmlspecialchars($folgaVocacoes[$p['vocation']] ?? ''); ?></span></li>
				<?php } ?>
				</ol>
				<a class="fo-link" href="<?php echo getLink('highscores'); ?>">Ranking completo</a>
			<?php } ?>
		</section>

		<section class="fo-caixa fo-destaque">
			<h3>So no FolgaOt</h3>
			<a class="fo-link" href="<?php echo getLink('vip'); ?>">&#9813; VIP e Store (FolgaCoins)</a>
			<a class="fo-link" href="<?php echo getLink('bosses'); ?>">&#9760; Bosses com bau de recompensa</a>
			<a class="fo-link" href="<?php echo getLink('sistemas'); ?>">&#9790; Noite da Lua Vermelha</a>
			<a class="fo-link" href="<?php echo getLink('sistemas'); ?>">&#9733; Itens Raros, Epicos e Lendarios</a>
			<a class="fo-link" href="<?php echo getLink('comandos'); ?>">&#10148; Todos os comandos</a>
		</section>
	</aside>
</div>

<footer class="fo-rodape">
	<p><?php echo template_footer(); ?></p>
	<?php if ($config['template_allow_change']) {
		echo '<div class="fo-trocar-tema">Tema: ' . template_form() . '</div>';
	} ?>
</footer>

<?php echo template_place_holder('body_end'); ?>
</body>
</html>
