<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Guerras de guild';

// Guerras de guild: o lider declara aqui, o lider da outra guild aceita; o servidor comeca, conta e termina
// (data/scripts/helblazer/guerras_guild.lua). Tabelas: guild_wars, guildwar_kills (do TFS) e folgaot_guerras.
// status: 0 convite, 1 ativa, 2 recusada, 3 cancelada, 4 terminada

function fo_h($s) {
	return htmlspecialchars((string)$s, ENT_QUOTES, 'UTF-8');
}

$fo_msg = '';
$fo_erro = false;
$agora = time();
$pronto = false;
try {
	$pronto = (bool)$db->query("SHOW TABLES LIKE 'folgaot_guerras'")->fetch();
} catch (Throwable $e) {
}
if (!$pronto) {
	echo '<div class="fo-aviso">As guerras ainda não estão prontas: ligue o servidor uma vez para criar as tabelas.</div>';
	return;
}

function fo_placar($db, $w) {
	$a = $b = 0;
	foreach ($db->query('SELECT `killerguild`, COUNT(*) AS n FROM `guildwar_kills` WHERE `warid` = ' . (int)$w['id'] . ' GROUP BY `killerguild`') as $r) {
		if ((int)$r['killerguild'] === (int)$w['guild1']) { $a = (int)$r['n']; }
		elseif ((int)$r['killerguild'] === (int)$w['guild2']) { $b = (int)$r['n']; }
	}
	return [$a, $b];
}
function fo_guild_link($nome) {
	return '<a href="' . getLink('guilds') . '/' . urlencode($nome) . '">' . fo_h($nome) . '</a>';
}

// guilds que a conta lidera (dono ou cargo de lider)
$minhas = [];
if ($logged) {
	$conta = (int)$account_logged->getId();
	$q = $db->query('SELECT DISTINCT g.`id`, g.`name` FROM `guilds` g
		LEFT JOIN `guild_membership` m ON m.`guild_id` = g.`id`
		LEFT JOIN `guild_ranks` r ON r.`id` = m.`rank_id`
		LEFT JOIN `players` p ON p.`id` = m.`player_id`
		LEFT JOIN `players` o ON o.`id` = g.`ownerid`
		WHERE o.`account_id` = ' . $conta . ' OR (p.`account_id` = ' . $conta . ' AND r.`level` >= 3)');
	foreach ($q as $g) {
		$minhas[(int)$g['id']] = $g['name'];
	}
	if (empty($_SESSION['fo_guerra_token'])) {
		$_SESSION['fo_guerra_token'] = bin2hex(random_bytes(16));
	}
	$token = $_SESSION['fo_guerra_token'];

	if ($minhas && $_SERVER['REQUEST_METHOD'] === 'POST' && hash_equals($token, (string)($_POST['token'] ?? ''))) {
		$acao = $_POST['acao'] ?? '';
		if ($acao === 'declarar') {
			$g1 = (int)($_POST['minha'] ?? 0);
			$g2 = (int)($_POST['inimiga'] ?? 0);
			$arena = ($_POST['tipo'] ?? '') === 'arena';
			$frags = $arena ? max(5, min(100, (int)($_POST['frags'] ?? 20))) : max(10, min(500, (int)($_POST['frags'] ?? 50)));
			$dias = max(1, min(30, (int)($_POST['dias'] ?? 7)));
			$minutos = max(10, min(60, (int)($_POST['minutos'] ?? 30)));
			$inimiga = $db->query('SELECT `id`, `name` FROM `guilds` WHERE `id` = ' . $g2)->fetch();
			if (!isset($minhas[$g1])) {
				$fo_msg = 'Você não é líder dessa guild.'; $fo_erro = true;
			} elseif (!$inimiga || $g1 === $g2) {
				$fo_msg = 'Escolha a guild inimiga.'; $fo_erro = true;
			} elseif ($db->query("SELECT `id` FROM `guild_wars` WHERE `status` IN (0, 1) AND ((`guild1` = $g1 AND `guild2` = $g2) OR (`guild1` = $g2 AND `guild2` = $g1))")->fetch()) {
				$fo_msg = 'Já existe uma guerra ou um convite entre essas guilds.'; $fo_erro = true;
			} else {
				$db->query('INSERT INTO `guild_wars` (`guild1`, `guild2`, `name1`, `name2`, `status`, `started`, `ended`) VALUES ('
					. "$g1, $g2, " . $db->quote($minhas[$g1]) . ', ' . $db->quote($inimiga['name']) . ", 0, $agora, 0)");
				$id = (int)$db->lastInsertId();
				$db->query("INSERT INTO `folgaot_guerras` (`war_id`, `frags`, `dias`, `avisada`, `tipo`, `minutos`) VALUES ($id, $frags, $dias, 0, "
					. ($arena ? "'arena', $minutos" : "'aberta', 0") . ")");
				$fo_msg = ($arena ? 'City War' : 'Guerra') . ' declarada contra ' . $inimiga['name'] . '! Agora o líder deles precisa aceitar nesta página (o convite vale 3 dias).';
			}
		} elseif (in_array($acao, ['aceitar', 'recusar', 'cancelar'], true)) {
			$w = $db->query('SELECT * FROM `guild_wars` WHERE `status` = 0 AND `id` = ' . (int)($_POST['id'] ?? 0))->fetch();
			if (!$w) {
				$fo_msg = 'Convite não encontrado.'; $fo_erro = true;
			} elseif ($acao === 'cancelar' && isset($minhas[(int)$w['guild1']])) {
				$db->query("UPDATE `guild_wars` SET `status` = 3, `ended` = $agora WHERE `id` = " . (int)$w['id']);
				$fo_msg = 'Convite cancelado.';
			} elseif ($acao !== 'cancelar' && isset($minhas[(int)$w['guild2']])) {
				if ($acao === 'aceitar') {
					$tipo = $db->query('SELECT `tipo` FROM `folgaot_guerras` WHERE `war_id` = ' . (int)$w['id'])->fetch();
					$ehArena = $tipo && $tipo['tipo'] === 'arena';
					if ($ehArena && $db->query("SELECT w.`id` FROM `guild_wars` w JOIN `folgaot_guerras` f ON f.`war_id` = w.`id` WHERE w.`status` = 1 AND w.`ended` = 0 AND f.`tipo` = 'arena'")->fetch()) {
						$fo_msg = 'A arena está ocupada com outra City War. Tente de novo quando ela acabar.'; $fo_erro = true;
					} elseif ($db->query('SELECT `id` FROM `guild_wars` WHERE `status` = 1 AND ((`guild1` = ' . (int)$w['guild1'] . ' AND `guild2` = ' . (int)$w['guild2'] . ') OR (`guild1` = ' . (int)$w['guild2'] . ' AND `guild2` = ' . (int)$w['guild1'] . '))')->fetch()) {
						$fo_msg = 'Essas guilds já estão em guerra.'; $fo_erro = true;
					} else {
						$db->query("UPDATE `guild_wars` SET `status` = 1, `started` = $agora WHERE `id` = " . (int)$w['id']);
						$fo_msg = $ehArena ? 'City War aceita! Em até 20 segundos os membros podem entrar na arena com !citywar.' : 'Guerra aceita! Ela começa no jogo em até 20 segundos.';
					}
				} else {
					$db->query("UPDATE `guild_wars` SET `status` = 2, `ended` = $agora WHERE `id` = " . (int)$w['id']);
					$fo_msg = 'Convite recusado.';
				}
			} else {
				$fo_msg = 'Só o líder da guild pode fazer isso.'; $fo_erro = true;
			}
		}
	}
}

$sql = 'SELECT w.*, COALESCE(f.`frags`, 50) AS frags, COALESCE(f.`dias`, 7) AS dias, COALESCE(f.`tipo`, \'aberta\') AS tipo, COALESCE(f.`minutos`, 0) AS minutos FROM `guild_wars` w LEFT JOIN `folgaot_guerras` f ON f.`war_id` = w.`id`';
$ativas = $db->query("$sql WHERE w.`status` = 1 AND w.`ended` = 0 ORDER BY w.`started` DESC")->fetchAll();
$convites = $db->query("$sql WHERE w.`status` = 0 AND w.`started` > " . ($agora - 3 * 86400) . ' ORDER BY w.`started` DESC')->fetchAll();
$terminadas = $db->query("$sql WHERE w.`status` = 4 ORDER BY w.`ended` DESC LIMIT 20")->fetchAll();
$ver = isset($_GET['ver']) ? $db->query("$sql WHERE w.`id` = " . (int)$_GET['ver'])->fetch() : null;
?>
<div class="fo-hero">
	<h1>Guerras de guild</h1>
	<p>O líder declara guerra contra outra guild escolhendo o limite de mortes e o prazo; o líder da outra guild aceita aqui.
	Na guerra, os membros das duas guilds podem se matar sem pegar skull, e cada morte conta no placar. Vence quem chegar
	primeiro ao limite (ou quem tiver mais mortes no fim do prazo). No jogo: <code>!guerra</code>.</p>
	<p><b>City War:</b> a guerra acontece numa arena fechada (entre com <code>!citywar</code>), dura de 10 a 60 minutos e ninguém
	perde nada ao morrer: quem cai volta para o seu lado da arena. Uma City War por vez.</p>
</div>

<?php if ($fo_msg !== '') { ?>
<div class="fo-aviso" style="<?php echo $fo_erro ? 'border-color:#a33;' : ''; ?>"><?php echo fo_h($fo_msg); ?></div>
<?php } ?>

<h2>Guerras em andamento</h2>
<table class="fo-tabela">
	<tr><th>Guilds</th><th>Placar</th><th>Limite</th><th>Termina em</th><th></th></tr>
	<?php foreach ($ativas as $w) {
		[$a, $b] = fo_placar($db, $w);
		$fim = $w['tipo'] === 'arena' ? (int)$w['started'] + (int)$w['minutos'] * 60 : (int)$w['started'] + (int)$w['dias'] * 86400; ?>
	<tr>
		<td><?php echo fo_guild_link($w['name1']); ?> x <?php echo fo_guild_link($w['name2']); ?><?php echo $w['tipo'] === 'arena' ? ' <b>(City War)</b>' : ''; ?></td>
		<td><b><?php echo $a; ?> x <?php echo $b; ?></b></td>
		<td><?php echo (int)$w['frags']; ?> mortes</td>
		<td><?php echo date('d/m/Y H:i', $fim); ?></td>
		<td><a href="<?php echo getLink('guerras'); ?>?ver=<?php echo (int)$w['id']; ?>">mortes</a></td>
	</tr>
	<?php } ?>
	<?php if (!$ativas) { echo '<tr><td colspan="5">Nenhuma guerra no momento.</td></tr>'; } ?>
</table>

<?php if ($ver) {
	[$a, $b] = fo_placar($db, $ver);
	$mortes = $db->query('SELECT * FROM `guildwar_kills` WHERE `warid` = ' . (int)$ver['id'] . ' ORDER BY `time` DESC LIMIT 100')->fetchAll(); ?>
<h2><?php echo fo_h($ver['name1']); ?> <?php echo $a; ?> x <?php echo $b; ?> <?php echo fo_h($ver['name2']); ?></h2>
<table class="fo-tabela">
	<tr><th>Quando</th><th>Matador</th><th>Vítima</th></tr>
	<?php foreach ($mortes as $m) {
		$g = (int)$m['killerguild'] === (int)$ver['guild1'] ? $ver['name1'] : $ver['name2']; ?>
	<tr>
		<td><?php echo date('d/m/Y H:i', (int)$m['time']); ?></td>
		<td><a href="<?php echo getLink('characters'); ?>/<?php echo urlencode($m['killer']); ?>"><?php echo fo_h($m['killer']); ?></a> (<?php echo fo_h($g); ?>)</td>
		<td><a href="<?php echo getLink('characters'); ?>/<?php echo urlencode($m['target']); ?>"><?php echo fo_h($m['target']); ?></a></td>
	</tr>
	<?php } ?>
	<?php if (!$mortes) { echo '<tr><td colspan="3">Nenhuma morte ainda.</td></tr>'; } ?>
</table>
<?php } ?>

<?php if ($convites) { ?>
<h2>Convites de guerra</h2>
<table class="fo-tabela">
	<tr><th>Quem declarou</th><th>Contra</th><th>Limite</th><th>Prazo</th><th></th></tr>
	<?php foreach ($convites as $w) { ?>
	<tr>
		<td><?php echo fo_guild_link($w['name1']); ?></td>
		<td><?php echo fo_guild_link($w['name2']); ?></td>
		<td><?php echo (int)$w['frags']; ?> mortes</td>
		<td><?php echo $w['tipo'] === 'arena' ? (int)$w['minutos'] . ' min (City War)' : (int)$w['dias'] . ' dias'; ?></td>
		<td>
		<?php if ($logged && isset($minhas[(int)$w['guild2']])) { ?>
			<form method="post" style="margin:0;display:inline"><input type="hidden" name="token" value="<?php echo fo_h($token); ?>" /><input type="hidden" name="id" value="<?php echo (int)$w['id']; ?>" />
			<button type="submit" name="acao" value="aceitar">Aceitar</button> <button type="submit" name="acao" value="recusar">Recusar</button></form>
		<?php } elseif ($logged && isset($minhas[(int)$w['guild1']])) { ?>
			<form method="post" style="margin:0;display:inline"><input type="hidden" name="token" value="<?php echo fo_h($token); ?>" /><input type="hidden" name="id" value="<?php echo (int)$w['id']; ?>" />
			<button type="submit" name="acao" value="cancelar">Cancelar</button></form>
		<?php } else { echo 'esperando o líder'; } ?>
		</td>
	</tr>
	<?php } ?>
</table>
<?php } ?>

<?php if ($logged && $minhas) {
	$todas = $db->query('SELECT `id`, `name` FROM `guilds` ORDER BY `name`')->fetchAll(); ?>
<h2>Declarar guerra</h2>
<form method="post">
	<input type="hidden" name="token" value="<?php echo fo_h($token); ?>" />
	<p>A sua guild: <select name="minha"><?php foreach ($minhas as $id => $nome) { echo '<option value="' . $id . '">' . fo_h($nome) . '</option>'; } ?></select>
	contra: <select name="inimiga"><?php foreach ($todas as $g) { if (!isset($minhas[(int)$g['id']])) { echo '<option value="' . (int)$g['id'] . '">' . fo_h($g['name']) . '</option>'; } } ?></select></p>
	<p>Tipo: <label><input type="radio" name="tipo" value="aberta" checked /> Guerra aberta (no mapa todo, morte normal)</label>
	&nbsp; <label><input type="radio" name="tipo" value="arena" /> City War (numa arena fechada, ninguém perde nada ao morrer)</label></p>
	<p>Vence quem chegar a <input type="number" name="frags" value="50" min="5" max="500" style="width:70px" /> mortes
	(City War: 5 a 100), com prazo de <input type="number" name="dias" value="7" min="1" max="30" style="width:60px" /> dias
	(guerra aberta) ou <input type="number" name="minutos" value="30" min="10" max="60" style="width:60px" /> minutos (City War).</p>
	<button type="submit" name="acao" value="declarar">Declarar guerra</button>
</form>
<?php } elseif ($logged) { ?>
<p>Só o líder de uma guild pode declarar guerra.</p>
<?php } else { ?>
<div class="fo-aviso">Líder de guild? <a href="<?php echo getLink('account/manage'); ?>">Entre na sua conta</a> para declarar ou aceitar guerras.</div>
<?php } ?>

<?php
$ranking = [];
try {
	$ranking = $db->query('SELECT g.`name`, l.`nivel`, l.`pontos` FROM `folgaot_guild_level` l JOIN `guilds` g ON g.`id` = l.`guild_id` ORDER BY l.`pontos` DESC LIMIT 15')->fetchAll();
} catch (Throwable $e) {
}
if ($ranking) { ?>
<h2>Ranking de guilds (nível)</h2>
<p>A guild ganha pontos com cada monstro que os membros matam e sobe de nível (até 10): cada nível dá +1% de experiência para todos os membros. No jogo: <code>!guild</code>.</p>
<table class="fo-tabela">
	<tr><th>#</th><th>Guild</th><th>Nível</th><th>Pontos</th></tr>
	<?php foreach ($ranking as $i => $g) { ?>
	<tr><td><?php echo $i + 1; ?></td><td><?php echo fo_guild_link($g['name']); ?></td><td><?php echo (int)$g['nivel']; ?></td><td><?php echo number_format((int)$g['pontos'], 0, ',', '.'); ?></td></tr>
	<?php } ?>
</table>
<?php } ?>

<h2>Últimas guerras</h2>
<table class="fo-tabela">
	<tr><th>Guilds</th><th>Placar</th><th>Resultado</th><th>Terminou</th><th></th></tr>
	<?php foreach ($terminadas as $w) {
		[$a, $b] = fo_placar($db, $w);
		$res = $a === $b ? 'empate' : 'vitória de ' . fo_h($a > $b ? $w['name1'] : $w['name2']); ?>
	<tr>
		<td><?php echo fo_guild_link($w['name1']); ?> x <?php echo fo_guild_link($w['name2']); ?></td>
		<td><?php echo $a; ?> x <?php echo $b; ?></td>
		<td><?php echo $res; ?></td>
		<td><?php echo date('d/m/Y', (int)$w['ended']); ?></td>
		<td><a href="<?php echo getLink('guerras'); ?>?ver=<?php echo (int)$w['id']; ?>">mortes</a></td>
	</tr>
	<?php } ?>
	<?php if (!$terminadas) { echo '<tr><td colspan="5">Nenhuma guerra terminada ainda.</td></tr>'; } ?>
</table>
