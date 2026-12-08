<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Painel da equipe';

// Painel da equipe: so para contas da staff (tipo 3+ ou admin do site). Tudo vem das tabelas do servidor.
if (!function_exists('fo_h')) {
	function fo_h($s) { return htmlspecialchars((string)$s, ENT_QUOTES, 'UTF-8'); }
}
function fo_num($n) { return number_format((float)$n, 0, ',', '.'); }
function fo_quando($t) { return $t ? date('d/m H:i', (int)$t) : '-'; }
function fo_q($db, $sql) {
	try { return $db->query($sql)->fetchAll(); } catch (Throwable $e) { return []; }
}
function fo_v($db, $sql) {
	try { $r = $db->query($sql)->fetch(PDO::FETCH_NUM); return $r ? $r[0] : 0; } catch (Throwable $e) { return 0; }
}

$staff = false;
if ($logged) {
	$tipo = (int)fo_v($db, 'SELECT `type` FROM `accounts` WHERE `id` = ' . (int)$account_logged->getId());
	$staff = $tipo >= 3 || (function_exists('admin') && admin());
}
if (!$staff) {
	echo '<div class="fo-hero"><h1>Painel da equipe</h1><p>Esta página é só para a equipe do FolgaOt.</p></div>';
	if (!$logged) {
		echo '<div class="fo-aviso"><a href="' . getLink('account/manage') . '">Entre na sua conta</a>.</div>';
	}
	return;
}

$VOC = [0 => 'Sem vocação', 1 => 'Sorcerer', 2 => 'Druid', 3 => 'Paladin', 4 => 'Knight',
	5 => 'Master Sorcerer', 6 => 'Elder Druid', 7 => 'Royal Paladin', 8 => 'Elite Knight'];
$agora = time();

$online = fo_q($db, 'SELECT p.`name`, p.`level`, p.`vocation`, p.`group_id` FROM `players_online` o JOIN `players` p ON p.`id` = o.`player_id` ORDER BY p.`level` DESC');
$ticketsAbertos = (int)fo_v($db, "SELECT COUNT(*) FROM `folgaot_tickets` WHERE `estado` <> 'fechado'");
$ticketsNovos = (int)fo_v($db, "SELECT COUNT(*) FROM `folgaot_tickets` WHERE `estado` <> 'fechado' AND `lido_staff` = 0");
$tickets = fo_q($db, "SELECT `id`, `player_name`, `assunto`, `estado`, `atualizado`, `lido_staff` FROM `folgaot_tickets` WHERE `estado` <> 'fechado' ORDER BY `lido_staff` ASC, `atualizado` DESC LIMIT 15");
$bans = fo_q($db, 'SELECT a.`name` AS conta, b.`reason`, b.`banned_at`, b.`expires_at`, p.`name` AS por,
	(SELECT GROUP_CONCAT(x.`name` SEPARATOR ", ") FROM `players` x WHERE x.`account_id` = b.`account_id`) AS personagens
	FROM `account_bans` b JOIN `accounts` a ON a.`id` = b.`account_id` LEFT JOIN `players` p ON p.`id` = b.`banned_by` ORDER BY b.`banned_at` DESC LIMIT 20');
$raros = fo_q($db, 'SELECT r.`quando`, r.`item`, r.`raridade`, r.`monstro`, p.`name` FROM `folgaot_raros` r LEFT JOIN `players` p ON p.`id` = r.`player_id` ORDER BY r.`id` DESC LIMIT 25');
$store = fo_q($db, 'SELECT h.`data`, h.`titulo`, h.`preco`, p.`name` FROM `folgaot_store_historico` h LEFT JOIN `players` p ON p.`id` = h.`player_id` ORDER BY h.`id` DESC LIMIT 15');
$focSemana = (int)fo_v($db, 'SELECT COALESCE(SUM(-`preco`), 0) FROM `folgaot_store_historico` WHERE `preco` < 0 AND `data` > ' . ($agora - 7 * 86400));
$ricos = fo_q($db, 'SELECT `name`, `level`, `balance` FROM `players` WHERE `group_id` <= 1 ORDER BY `balance` DESC LIMIT 10');
$ouroBanco = fo_v($db, 'SELECT COALESCE(SUM(`balance`), 0) FROM `players` WHERE `group_id` <= 1');
$bounties = fo_q($db, 'SELECT b.`quando`, b.`valor`, a.`name` AS alvo, c.`name` AS cacador FROM `folgaot_bounty_pagos` b
	LEFT JOIN `players` a ON a.`id` = b.`alvo` LEFT JOIN `players` c ON c.`id` = b.`cacador` ORDER BY b.`id` DESC LIMIT 10');
$contas = (int)fo_v($db, 'SELECT COUNT(*) FROM `accounts`');
$novos = (int)fo_v($db, 'SELECT COUNT(*) FROM `players` WHERE `created` > ' . ($agora - 86400));
$vips = (int)fo_v($db, 'SELECT COUNT(*) FROM `accounts` WHERE `vip_ate` > ' . $agora);
$suspeitas = fo_q($db, 'SELECT s.`quando`, s.`tipo`, s.`detalhe`, p.`name` FROM `folgaot_suspeitas` s LEFT JOIN `players` p ON p.`id` = s.`player_id` ORDER BY s.`id` DESC LIMIT 25');
$suspeitasDia = (int)fo_v($db, 'SELECT COUNT(*) FROM `folgaot_suspeitas` WHERE `quando` > ' . ($agora - 86400));
$castelo = fo_v($db, "SELECT `valor` FROM `folgaot_hoje` WHERE `chave` = 'castelo'");
?>
<div class="fo-hero">
	<h1>Painel da equipe</h1>
	<p>Visão rápida do servidor. Os chamados se respondem na página <a href="<?php echo getLink('suporte'); ?>">Suporte</a>; banimentos e comandos de GM ficam no jogo (<code>/ban</code>, <code>/kick</code>...).</p>
</div>

<div class="fo-cards" style="display:flex;flex-wrap:wrap;gap:12px;margin-bottom:16px">
	<?php foreach ([
		['Online agora', count($online)],
		['Chamados abertos', $ticketsAbertos . ($ticketsNovos ? " ($ticketsNovos novos)" : '')],
		['Contas', fo_num($contas)],
		['Personagens novos (24h)', $novos],
		['Contas VIP', $vips],
		['FOC gastos na Store (7 dias)', fo_num($focSemana)],
		['Gold nos bancos', fo_num($ouroBanco)],
		['Dona do castelo', $castelo ?: '-'],
		['Suspeitas de bot (24h)', $suspeitasDia],
	] as $c) { ?>
	<div style="flex:1 1 160px;padding:10px 12px;border:1px solid var(--borda, #6b5a3a);border-radius:6px">
		<small><?php echo fo_h($c[0]); ?></small><br><b style="font-size:1.3em"><?php echo fo_h($c[1]); ?></b>
	</div>
	<?php } ?>
</div>

<h2>Chamados abertos</h2>
<table class="fo-tabela">
	<tr><th>#</th><th>Jogador</th><th>Assunto</th><th>Situação</th><th>Atualizado</th></tr>
	<?php foreach ($tickets as $t) { ?>
	<tr<?php echo (int)$t['lido_staff'] === 0 ? ' style="font-weight:bold"' : ''; ?>>
		<td><a href="<?php echo getLink('suporte') . '?ver=' . (int)$t['id']; ?>"><?php echo (int)$t['id']; ?></a></td>
		<td><?php echo fo_h($t['player_name']); ?></td><td><?php echo fo_h($t['assunto']); ?></td>
		<td><?php echo fo_h($t['estado']); ?></td><td><?php echo fo_quando($t['atualizado']); ?></td>
	</tr>
	<?php } if (!$tickets) { echo '<tr><td colspan="5">Nenhum chamado aberto.</td></tr>'; } ?>
</table>

<h2>Suspeitas do anti-bot</h2>
<p><small>Só avisos: confira no jogo antes de punir (<code>/suspeitas</code> mostra as mesmas). Caça sem nenhuma pausa por horas ou muitos personagens no mesmo IP.</small></p>
<table class="fo-tabela">
	<tr><th>Quando</th><th>Personagem</th><th>Tipo</th><th>Detalhe</th></tr>
	<?php foreach ($suspeitas as $s) { ?>
	<tr><td><?php echo fo_quando($s['quando']); ?></td><td><?php echo fo_h($s['name'] ?? '-'); ?></td><td><?php echo fo_h($s['tipo']); ?></td><td><?php echo fo_h($s['detalhe']); ?></td></tr>
	<?php } if (!$suspeitas) { echo '<tr><td colspan="4">Nenhuma suspeita.</td></tr>'; } ?>
</table>

<h2>Jogadores online (<?php echo count($online); ?>)</h2>
<table class="fo-tabela">
	<tr><th>Personagem</th><th>Level</th><th>Vocação</th></tr>
	<?php foreach ($online as $p) { ?>
	<tr><td><a href="<?php echo getLink('characters') . '/' . urlencode($p['name']); ?>"><?php echo fo_h($p['name']); ?></a><?php echo (int)$p['group_id'] > 1 ? ' <small>(staff)</small>' : ''; ?></td>
		<td><?php echo (int)$p['level']; ?></td><td><?php echo fo_h($VOC[(int)$p['vocation']] ?? '?'); ?></td></tr>
	<?php } if (!$online) { echo '<tr><td colspan="3">Ninguém online.</td></tr>'; } ?>
</table>

<h2>Itens Épicos e Lendários que caíram</h2>
<table class="fo-tabela">
	<tr><th>Quando</th><th>Personagem</th><th>Item</th><th>Raridade</th><th>Monstro</th></tr>
	<?php foreach ($raros as $r) { ?>
	<tr><td><?php echo fo_quando($r['quando']); ?></td><td><?php echo fo_h($r['name'] ?? '-'); ?></td><td><?php echo fo_h($r['item']); ?></td>
		<td><?php echo fo_h($r['raridade']); ?></td><td><?php echo fo_h($r['monstro']); ?></td></tr>
	<?php } if (!$raros) { echo '<tr><td colspan="5">Nenhum ainda.</td></tr>'; } ?>
</table>

<h2>Banimentos</h2>
<table class="fo-tabela">
	<tr><th>Conta</th><th>Personagens</th><th>Motivo</th><th>Quando</th><th>Até</th><th>Por</th></tr>
	<?php foreach ($bans as $b) { ?>
	<tr><td><?php echo fo_h($b['conta']); ?></td><td><?php echo fo_h($b['personagens']); ?></td><td><?php echo fo_h($b['reason']); ?></td>
		<td><?php echo fo_quando($b['banned_at']); ?></td><td><?php echo (int)$b['expires_at'] <= 0 ? 'para sempre' : fo_quando($b['expires_at']); ?></td>
		<td><?php echo fo_h($b['por'] ?? '-'); ?></td></tr>
	<?php } if (!$bans) { echo '<tr><td colspan="6">Nenhuma conta banida.</td></tr>'; } ?>
</table>

<h2>Últimas compras na Store</h2>
<table class="fo-tabela">
	<tr><th>Quando</th><th>Personagem</th><th>Oferta</th><th>FOC</th></tr>
	<?php foreach ($store as $s) { ?>
	<tr><td><?php echo fo_quando($s['data']); ?></td><td><?php echo fo_h($s['name'] ?? '-'); ?></td><td><?php echo fo_h($s['titulo']); ?></td><td><?php echo fo_num(abs((int)$s['preco'])); ?></td></tr>
	<?php } if (!$store) { echo '<tr><td colspan="4">Nenhuma compra ainda.</td></tr>'; } ?>
</table>

<h2>Mais ricos (banco)</h2>
<table class="fo-tabela">
	<tr><th>Personagem</th><th>Level</th><th>Banco</th></tr>
	<?php foreach ($ricos as $r) { ?>
	<tr><td><?php echo fo_h($r['name']); ?></td><td><?php echo (int)$r['level']; ?></td><td><?php echo fo_num($r['balance']); ?></td></tr>
	<?php } ?>
</table>

<h2>Bounties pagos</h2>
<table class="fo-tabela">
	<tr><th>Quando</th><th>Caçador</th><th>Procurado</th><th>Prêmio</th></tr>
	<?php foreach ($bounties as $b) { ?>
	<tr><td><?php echo fo_quando($b['quando']); ?></td><td><?php echo fo_h($b['cacador'] ?? '-'); ?></td><td><?php echo fo_h($b['alvo'] ?? '-'); ?></td><td><?php echo fo_num($b['valor']); ?></td></tr>
	<?php } if (!$bounties) { echo '<tr><td colspan="4">Nenhum ainda.</td></tr>'; } ?>
</table>
