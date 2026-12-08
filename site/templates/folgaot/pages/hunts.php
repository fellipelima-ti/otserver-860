<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Hunts';

// Guia de hunts: lista (folgaot_hunts, gravada pelo servidor ao ligar) e medicoes reais dos ultimos 30 dias
// (folgaot_hunts_stats: experiencia, lucro do loot e tempo cacando, data/scripts/helblazer/guia_hunts.lua).
if (!function_exists('fo_h')) {
	function fo_h($s) { return htmlspecialchars((string)$s, ENT_QUOTES, 'UTF-8'); }
}
function fo_kk($n) {
	if ($n >= 1000000) return number_format($n / 1000000, 1, ',', '.') . 'kk';
	if ($n >= 1000) return number_format($n / 1000, 0, ',', '.') . 'k';
	return number_format($n, 0, ',', '.');
}

$tipo = (string)($_GET['tipo'] ?? 'todas');
if (!in_array($tipo, ['todas', 'tp', 'vip'], true)) { $tipo = 'todas'; }
$level = max(0, (int)($_GET['level'] ?? 0));

$hunts = [];
$medidas = [];
try {
	$hunts = $db->query('SELECT * FROM `folgaot_hunts` ORDER BY `level`, `ordem`')->fetchAll();
	$desde = (int)date('Ymd', time() - 30 * 86400);
	foreach ($db->query('SELECT `hunt`, SUM(`exp`) AS exp, SUM(`lucro`) AS lucro, SUM(`segundos`) AS seg, SUM(`mortes`) AS mortes, SUM(`jogadores`) AS jog
		FROM `folgaot_hunts_stats` WHERE `dia` >= ' . $desde . ' GROUP BY `hunt`')->fetchAll() as $m) {
		$medidas[$m['hunt']] = $m;
	}
} catch (Throwable $e) {
}
?>
<div class="fo-hero">
	<h1>Guia de hunts</h1>
	<p>Onde caçar no FolgaOt: level indicado, monstros, o loot que mais vale e a <b>experiência e o lucro por hora medidos de verdade</b>
	nas caçadas dos jogadores nos últimos 30 dias (o lucro conta o loot pelo preço do Mercador de Loot, sem descontar poções).
	No jogo: <code>!tp</code> leva às hunts comuns; as hunts VIP ficam nos portais em volta de Rhyves.</p>
</div>

<form method="get" action="<?php echo getLink('hunts'); ?>" class="fo-cidades" style="margin-bottom:10px">
	<?php foreach (['todas' => 'Todas', 'tp' => 'Hunts comuns (!tp)', 'vip' => 'Hunts VIP'] as $k => $n) {
		$ativa = $k === $tipo ? ' style="font-weight:bold;color:var(--dourado)"' : '';
		echo '<a href="' . getLink('hunts') . '?tipo=' . $k . ($level ? '&level=' . $level : '') . '"' . $ativa . '>' . fo_h($n) . '</a> &nbsp; ';
	} ?>
	&nbsp; Seu level: <input type="number" name="level" min="1" max="5000" value="<?php echo $level ?: ''; ?>" style="width:80px">
	<input type="hidden" name="tipo" value="<?php echo fo_h($tipo); ?>">
	<button type="submit">Ver as boas para mim</button>
</form>

<?php if (!$hunts) { ?>
<div class="fo-aviso">O guia aparece depois que o servidor ligar uma vez com a versão nova.</div>
<?php } ?>

<table class="fo-tabela">
	<tr><th>Hunt</th><th>Level</th><th>Monstros</th><th>Loot que mais vale</th><th>Exp/hora</th><th>Lucro/hora</th><th>Como chegar</th></tr>
	<?php foreach ($hunts as $h) {
		if ($tipo !== 'todas' && $h['tipo'] !== $tipo) { continue; }
		$boa = $level && $h['level'] <= $level && $h['level'] >= $level * 0.4;
		if ($level && $h['level'] > $level) { continue; }
		$m = $medidas[$h['nome']] ?? null;
		$horas = $m ? $m['seg'] / 3600 : 0;
		$temDados = $horas >= 0.25; // pelo menos 15 minutos de caca medidos
	?>
	<tr<?php echo $boa ? ' style="background:rgba(212,175,55,.12)"' : ''; ?>>
		<td><b><?php echo fo_h($h['nome']); ?></b><?php echo $h['tipo'] === 'vip' ? ' <small style="color:var(--dourado)">VIP</small>' : ''; ?></td>
		<td><?php echo (int)$h['level']; ?>+</td>
		<td><small><?php echo fo_h($h['monstros']); ?></small></td>
		<td><small><?php echo fo_h($h['loot'] ?: '-'); ?></small></td>
		<td><?php echo $temDados ? fo_kk($m['exp'] / $horas) : '<small>sem dados ainda</small>'; ?></td>
		<td><?php echo $temDados ? fo_kk($m['lucro'] / $horas) . ' gp' : '<small>-</small>'; ?></td>
		<td><small><?php echo fo_h($h['como']); ?></small></td>
	</tr>
	<?php } ?>
</table>
<p><small>Exp/hora já conta os bônus de quem caçou (VIP, eventos, prey...). Os números se atualizam a cada 5 minutos.
<?php if ($level) { echo 'Em destaque: hunts boas para o level ' . $level . '. '; } ?>
Veja também o <a href="<?php echo getLink('bestiario'); ?>">Bestiário</a> e os <a href="<?php echo getLink('bosses'); ?>">Bosses</a>.</small></p>
