<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Eventos';

// Agenda de eventos: o servidor grava os proximos 7 dias na tabela folgaot_agenda (data/scripts/helblazer/agenda_eventos.lua).
if (!function_exists('fo_h')) {
	function fo_h($s) { return htmlspecialchars((string)$s, ENT_QUOTES, 'UTF-8'); }
}
$DIAS = ['domingo', 'segunda', 'terça', 'quarta', 'quinta', 'sexta', 'sábado'];
$proximos = [];
try {
	$proximos = $db->query('SELECT `inicio`, `nome`, `descricao` FROM `folgaot_agenda` WHERE `inicio` > ' . time() . ' ORDER BY `inicio` LIMIT 20')->fetchAll();
} catch (Throwable $e) {
}
?>
<div class="fo-hero">
	<h1>Eventos</h1>
	<p>Eventos com dia e hora marcados, eventos do dia e as surpresas. No jogo: <code>!agenda</code>, <code>!eventos</code>, <code>!invasao</code> e <code>!boosted</code>.</p>
</div>

<h2>Próximos eventos</h2>
<table class="fo-tabela">
	<tr><th>Quando</th><th>Evento</th><th>O que acontece</th></tr>
	<?php foreach ($proximos as $p) { $t = (int)$p['inicio']; ?>
	<tr>
		<td><b><?php echo $DIAS[(int)date('w', $t)] . ' ' . date('d/m', $t) . ' às ' . date('H:i', $t); ?></b></td>
		<td><?php echo fo_h($p['nome']); ?></td>
		<td><small><?php echo fo_h($p['descricao']); ?></small></td>
	</tr>
	<?php } ?>
	<?php if (!$proximos) { echo '<tr><td colspan="3">A agenda aparece aqui assim que o servidor for atualizado e ligado.</td></tr>'; } ?>
</table>
<p><small>O jogo avisa todo mundo 15 e 5 minutos antes de cada evento.</small></p>

<h2>Eventos fixos</h2>
<div class="fo-cards">
	<div class="fo-card fo-card-dourado"><h3>Invasão nas cidades</h3><p>Todo dia às <b>15:00</b> e às <b>21:00</b>. Uma horda ataca uma cidade sorteada: 3 ondas de monstros em volta do templo e, no fim, o chefe da invasão. Quem ajudar a matar o chefe ganha FolgaCoins.</p></div>
	<div class="fo-card fo-card-dourado"><h3>Torneio da arena</h3><p>Sábado às <b>20:00</b>. Mata-mata de duelos 1x1 entre os inscritos (<code>!torneio entrar</code> durante a semana; precisa estar online). Ninguém perde nada. Campeão ganha <b>50 FolgaCoins</b>, vice 20.</p></div>
	<div class="fo-card fo-card-dourado"><h3>Noite da Lua Vermelha</h3><p>Sexta e sábado às <b>22:00</b>. O céu fica vermelho, os monstros ficam mais fortes, <b>+50% de experiência</b>, 3x mais itens raros e o Senhor da Lua Vermelha aparece numa hunt e dá FolgaCoins.</p></div>
</div>

<?php
$campeoes = [];
try {
	$campeoes = $db->query('SELECT c.`quando`, c.`participantes`, p.`name` AS campeao, v.`name` AS vice FROM `folgaot_torneio_campeoes` c
		JOIN `players` p ON p.`id` = c.`campeao` LEFT JOIN `players` v ON v.`id` = c.`vice` ORDER BY c.`quando` DESC LIMIT 10')->fetchAll();
} catch (Throwable $e) {
}
if ($campeoes) { ?>
<h2>Campeões do torneio da arena</h2>
<table class="fo-tabela">
	<tr><th>Data</th><th>Campeão</th><th>Vice</th><th>Lutadores</th></tr>
	<?php foreach ($campeoes as $c) { ?>
	<tr><td><?php echo date('d/m/Y', (int)$c['quando']); ?></td><td><b><?php echo fo_h($c['campeao']); ?></b></td><td><?php echo fo_h($c['vice'] ?? '-'); ?></td><td><?php echo (int)$c['participantes']; ?></td></tr>
	<?php } ?>
</table>
<?php } ?>

<h2>Eventos do dia</h2>
<table class="fo-tabela">
	<tr><th>Dia</th><th>Evento (o dia todo)</th></tr>
	<tr><td>Sábado e domingo</td><td><b>XP em dobro</b></td></tr>
	<tr><td>Quarta-feira</td><td><b>Loot em dobro</b></td></tr>
	<tr><td>Sexta-feira</td><td><b>Skills e magic level 2x mais rápido</b></td></tr>
	<tr><td>Todo dia</td><td><b>Criatura do dia</b> (+50% de experiência e loot em dobro) e <b>boss do dia</b> (recompensa em dobro): <code>!boosted</code></td></tr>
</table>

<h2>Surpresas</h2>
<p>Além da agenda, de tempos em tempos acontece uma <b>invasão surpresa</b>, e em qualquer noite do jogo pode vir uma <b>Lua Vermelha</b> (25% de chance). Também chove de vez em quando, e a neve não para nas terras geladas.</p>
