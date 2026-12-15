<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Rankings';

// Rankings do FolgaOt: dados das tabelas do servidor (bosstiario, bestiario, tarefas de caca e level de guild).
if (!function_exists('fo_h')) {
	function fo_h($s) { return htmlspecialchars((string)$s, ENT_QUOTES, 'UTF-8'); }
}
$VOC = [0 => 'Sem vocação', 1 => 'Sorcerer', 2 => 'Druid', 3 => 'Paladin', 4 => 'Knight',
	5 => 'Master Sorcerer', 6 => 'Elder Druid', 7 => 'Royal Paladin', 8 => 'Elite Knight'];
$TIPOS = [
	'bosses' => 'Caçadores de bosses',
	'bosses_semana' => 'Bosses da semana',
	'bestiario' => 'Bestiário',
	'tarefas' => 'Tarefas de caça',
	'conquistas' => 'Conquistas',
	'arena' => 'Arena (duelos)',
	'passe' => 'Passe do mês',
	'procurados' => 'Procurados (bounty)',
	'guilds' => 'Guilds (nível)',
	'guilds_media' => 'Guilds (level médio)',
	'guilds_bosses' => 'Guilds (bosses)',
];
$tipo = (string)($_GET['tipo'] ?? 'bosses');
if (!isset($TIPOS[$tipo])) { $tipo = 'bosses'; }
$ehGuild = strpos($tipo, 'guilds') === 0;

$linhas = [];
$colunas = [];
try {
	if ($tipo === 'bosses') {
		$colunas = ['Bosses mortos', 'Bosses diferentes'];
		$linhas = $db->query('SELECT p.`name`, p.`level`, p.`vocation`, SUM(b.`mortes`) AS a, COUNT(*) AS b
			FROM `folgaot_bosstiario` b JOIN `players` p ON p.`id` = b.`player_id`
			WHERE p.`group_id` <= 1 GROUP BY b.`player_id` ORDER BY a DESC, b DESC LIMIT 50')->fetchAll();
	} elseif ($tipo === 'bosses_semana') {
		// mesma semana do servidor: os.date('%Y%W') (segunda a domingo; data/scripts/helblazer/boss_boosted.lua)
		$semana = (int)(date('Y') . sprintf('%02d', intdiv((int)date('z') + 7 - (((int)date('w') + 6) % 7), 7)));
		$colunas = ['Pontos', 'Bosses mortos'];
		$linhas = $db->query('SELECT p.`name`, p.`level`, p.`vocation`, s.`pontos` AS a, s.`mortes` AS b
			FROM `folgaot_boss_semana` s JOIN `players` p ON p.`id` = s.`player_id`
			WHERE s.`semana` = ' . $semana . ' AND p.`group_id` <= 1 ORDER BY a DESC, b DESC LIMIT 50')->fetchAll();
	} elseif ($tipo === 'bestiario') {
		$colunas = ['Monstros descobertos', 'Monstros mortos'];
		$linhas = $db->query('SELECT p.`name`, p.`level`, p.`vocation`, COUNT(*) AS a, SUM(b.`mortes`) AS b
			FROM `folgaot_bestiario` b JOIN `players` p ON p.`id` = b.`player_id`
			WHERE p.`group_id` <= 1 GROUP BY b.`player_id` ORDER BY a DESC, b DESC LIMIT 50')->fetchAll();
	} elseif ($tipo === 'tarefas') {
		$colunas = ['Pontos de tarefa'];
		$linhas = $db->query('SELECT p.`name`, p.`level`, p.`vocation`, s.`value` AS a
			FROM `player_storage` s JOIN `players` p ON p.`id` = s.`player_id`
			WHERE s.`key` = 48320 AND s.`value` > 0 AND p.`group_id` <= 1 ORDER BY a DESC LIMIT 50')->fetchAll();
	} elseif ($tipo === 'arena') {
		$colunas = ['Vitórias', 'Derrotas'];
		$linhas = $db->query('SELECT p.`name`, p.`level`, p.`vocation`, d.`vitorias` AS a, d.`derrotas` AS b
			FROM `folgaot_duelos` d JOIN `players` p ON p.`id` = d.`player_id`
			WHERE p.`group_id` <= 1 AND (d.`vitorias` + d.`derrotas`) > 0 ORDER BY a DESC, b ASC LIMIT 50')->fetchAll();
	} elseif ($tipo === 'passe') {
		$colunas = ['Nível do passe', 'Pontos'];
		$linhas = $db->query('SELECT p.`name`, p.`level`, p.`vocation`, LEAST(30, FLOOR(x.`pontos` / 100)) AS a, x.`pontos` AS b
			FROM `folgaot_passe` x JOIN `players` p ON p.`id` = x.`player_id`
			WHERE x.`temporada` = ' . (int)date('Ym') . ' AND p.`group_id` <= 1 ORDER BY b DESC LIMIT 50')->fetchAll();
	} elseif ($tipo === 'procurados') {
		$colunas = ['Prêmio (gold)'];
		$linhas = $db->query('SELECT p.`name`, p.`level`, p.`vocation`, SUM(b.`valor`) AS a
			FROM `folgaot_bounty` b JOIN `players` p ON p.`id` = b.`alvo`
			GROUP BY b.`alvo` ORDER BY a DESC LIMIT 50')->fetchAll();
	} elseif ($tipo === 'conquistas') {
		$colunas = ['Conquistas'];
		$linhas = $db->query('SELECT p.`name`, p.`level`, p.`vocation`, COUNT(*) AS a
			FROM `player_storage` s JOIN `players` p ON p.`id` = s.`player_id`
			WHERE s.`key` BETWEEN 300001 AND 300999 AND s.`value` > 0 AND p.`group_id` <= 1
			GROUP BY s.`player_id` ORDER BY a DESC LIMIT 50')->fetchAll();
	} elseif ($tipo === 'guilds_media') {
		$colunas = ['Level médio', 'Membros'];
		$linhas = $db->query('SELECT g.`name`, ROUND(AVG(p.`level`)) AS a, COUNT(*) AS b
			FROM `guild_membership` m JOIN `guilds` g ON g.`id` = m.`guild_id` JOIN `players` p ON p.`id` = m.`player_id`
			WHERE p.`group_id` <= 1 GROUP BY m.`guild_id` ORDER BY a DESC, b DESC LIMIT 50')->fetchAll();
	} elseif ($tipo === 'guilds_bosses') {
		$colunas = ['Bosses mortos', 'Membros caçadores'];
		$linhas = $db->query('SELECT g.`name`, SUM(b.`mortes`) AS a, COUNT(DISTINCT b.`player_id`) AS b
			FROM `folgaot_bosstiario` b JOIN `guild_membership` m ON m.`player_id` = b.`player_id` JOIN `guilds` g ON g.`id` = m.`guild_id`
			GROUP BY m.`guild_id` ORDER BY a DESC LIMIT 50')->fetchAll();
	} else {
		$colunas = ['Level da guild', 'Pontos'];
		$linhas = $db->query('SELECT g.`name`, gl.`nivel` AS a, gl.`pontos` AS b
			FROM `folgaot_guild_level` gl JOIN `guilds` g ON g.`id` = gl.`guild_id` ORDER BY gl.`nivel` DESC, gl.`pontos` DESC LIMIT 50')->fetchAll();
	}
} catch (Throwable $e) {
	$linhas = [];
}
?>
<div class="fo-hero">
	<h1>Rankings</h1>
	<p>Quem mais caça bosses, completa o bestiário, faz tarefas de caça e vence duelos na arena (<code>!duelo &lt;nome&gt;</code>), e as guilds mais fortes. O ranking de level e skills fica em <a href="<?php echo getLink('highscores'); ?>">Ranking</a>.</p>
</div>

<p class="fo-cidades">
	<?php foreach ($TIPOS as $k => $nome) {
		$ativa = $k === $tipo ? ' style="font-weight:bold;color:var(--dourado)"' : '';
		echo '<a href="' . getLink('rankings') . '?tipo=' . $k . '"' . $ativa . '>' . fo_h($nome) . '</a> &nbsp; ';
	} ?>
</p>

<h2><?php echo fo_h($TIPOS[$tipo]); ?></h2>
<table class="fo-tabela">
	<tr><th>#</th><th><?php echo $ehGuild ? 'Guild' : 'Personagem'; ?></th>
		<?php foreach ($colunas as $c) { echo '<th>' . fo_h($c) . '</th>'; } ?></tr>
	<?php foreach ($linhas as $i => $l) { ?>
	<tr>
		<td><?php echo $i + 1; ?></td>
		<?php if ($ehGuild) { ?>
		<td><b><a href="<?php echo getLink('guilds') . '/' . urlencode($l['name']); ?>"><?php echo fo_h($l['name']); ?></a></b></td>
		<?php } else { ?>
		<td><b><a href="<?php echo getLink('characters') . '/' . urlencode($l['name']); ?>"><?php echo fo_h($l['name']); ?></a></b>
			<small>(level <?php echo (int)$l['level']; ?>, <?php echo fo_h($VOC[(int)$l['vocation']] ?? '-'); ?>)</small></td>
		<?php } ?>
		<td><?php echo number_format((int)$l['a'], 0, ',', '.'); ?></td>
		<?php if (count($colunas) > 1) { echo '<td>' . number_format((int)$l['b'], 0, ',', '.') . '</td>'; } ?>
	</tr>
	<?php } ?>
	<?php if (!$linhas) { echo '<tr><td colspan="4">Ainda não tem ninguém neste ranking.</td></tr>'; } ?>
</table>
