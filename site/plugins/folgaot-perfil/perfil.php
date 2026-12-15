<?php
// FolgaOt - estatisticas do personagem (bloco na pagina do personagem, antes das mortes).
// Dados das tabelas do servidor: conquistas (storages 300001+), folgaot_bosstiario, folgaot_bestiario,
// folgaot_duelos, folgaot_torneio_campeoes, pontos de tarefa (storage 48320) e missao diaria (storage 48455).
defined('MYAAC') or die('Direct access not allowed!');

global $db;
$fo_player = $context['player'] ?? null;
if (!$fo_player || !method_exists($fo_player, 'getId')) {
	return;
}
$fo_id = (int)$fo_player->getId();
$fo_h = function ($s) { return htmlspecialchars((string)$s, ENT_QUOTES, 'UTF-8'); };
$fo_n = function ($n) { return number_format((int)$n, 0, ',', '.'); };
$fo_um = function ($sql) use ($db) {
	try {
		$r = $db->query($sql);
		return $r ? $r->fetch() : null;
	} catch (Throwable $e) {
		return null;
	}
};
$fo_varios = function ($sql) use ($db) {
	try {
		$r = $db->query($sql);
		return $r ? $r->fetchAll() : [];
	} catch (Throwable $e) {
		return [];
	}
};

$FO_CONQUISTAS = [
	501 => 'Primeiros Passos', 502 => 'Veterano do FolgaOt', 503 => 'Lenda Viva', 504 => 'Imortal',
	505 => 'Caçador de Bosses', 506 => 'Matador de Lendas', 507 => 'Pesadelo dos Bosses', 508 => 'Naturalista',
	509 => 'Enciclopédia Viva', 510 => 'Defensor das Cidades', 511 => 'Herói da Lua Vermelha', 512 => 'Bênção de Rhyves',
	513 => 'Campeão da Arena', 514 => 'Fiel ao FolgaOt', 515 => 'Rotina de Ferro', 516 => 'Aprendiz Atento',
	517 => 'Comerciante', 518 => 'Magnata do Mercado', 519 => 'Espírito Festivo', 520 => 'Explorador do Bosstiary',
];

$conq = $fo_um("SELECT COUNT(*) AS n FROM `player_storage` WHERE `player_id` = $fo_id AND `key` BETWEEN 300001 AND 300999 AND `value` > 0");
$nossas = [];
foreach ($fo_varios("SELECT `key` FROM `player_storage` WHERE `player_id` = $fo_id AND `key` BETWEEN 300501 AND 300599 AND `value` > 0 ORDER BY `key`") as $r) {
	$id = (int)$r['key'] - 300000;
	if (isset($FO_CONQUISTAS[$id])) {
		$nossas[] = $FO_CONQUISTAS[$id];
	}
}
$bosses = $fo_um("SELECT COALESCE(SUM(`mortes`), 0) AS total, COUNT(*) AS tipos FROM `folgaot_bosstiario` WHERE `player_id` = $fo_id");
$topBosses = $fo_varios("SELECT `boss`, `mortes` FROM `folgaot_bosstiario` WHERE `player_id` = $fo_id ORDER BY `mortes` DESC LIMIT 5");
$best = $fo_um("SELECT COUNT(*) AS tipos, COALESCE(SUM(`mortes`), 0) AS total FROM `folgaot_bestiario` WHERE `player_id` = $fo_id");
$duelos = $fo_um("SELECT `vitorias`, `derrotas`, `empates` FROM `folgaot_duelos` WHERE `player_id` = $fo_id");
$titulos = $fo_um("SELECT COUNT(*) AS n FROM `folgaot_torneio_campeoes` WHERE `campeao` = $fo_id");
$tarefas = $fo_um("SELECT `value` FROM `player_storage` WHERE `player_id` = $fo_id AND `key` = 48320");
$missao = $fo_um("SELECT `value` FROM `player_storage` WHERE `player_id` = $fo_id AND `key` = 48455");

$linhas = [];
$linhas[] = ['Conquistas', $fo_n($conq['n'] ?? 0) . ($nossas ? ' <small>(do FolgaOt: ' . $fo_h(implode(', ', $nossas)) . ')</small>' : '')];
$bossTxt = $fo_n($bosses['total'] ?? 0) . ' mortes de ' . $fo_n($bosses['tipos'] ?? 0) . ' bosses diferentes';
if ($topBosses) {
	$t = [];
	foreach ($topBosses as $b) {
		$t[] = $fo_h(ucwords($b['boss'])) . ' (' . $fo_n($b['mortes']) . ')';
	}
	$bossTxt .= '<br><small>Mais mortos: ' . implode(', ', $t) . '</small>';
}
$linhas[] = ['Bosses', $bossTxt];
$linhas[] = ['Bestiário', $fo_n($best['tipos'] ?? 0) . ' tipos de monstro, ' . $fo_n($best['total'] ?? 0) . ' mortos'];
$linhas[] = ['Arena', $duelos ? ($fo_n($duelos['vitorias']) . ' vitórias, ' . $fo_n($duelos['derrotas']) . ' derrotas, ' . $fo_n($duelos['empates']) . ' empates') : 'nenhum duelo ainda'];
if ((int)($titulos['n'] ?? 0) > 0) {
	$linhas[] = ['Torneios', '&#127942; Campeão ' . $fo_n($titulos['n']) . ' vez(es)'];
}
$linhas[] = ['Tarefas de caça', $fo_n(max(0, (int)($tarefas['value'] ?? 0))) . ' pontos'];
if ((int)($missao['value'] ?? 0) > 0) {
	$linhas[] = ['Missão diária', $fo_n($missao['value']) . ' dia(s) seguidos'];
}
?>
<table class="fo-tabela" style="margin-top:12px">
	<tr><th colspan="2">No FolgaOt</th></tr>
	<?php foreach ($linhas as $l) { ?>
	<tr><td style="width:30%"><b><?php echo $l[0]; ?></b></td><td><?php echo $l[1]; ?></td></tr>
	<?php } ?>
</table>
