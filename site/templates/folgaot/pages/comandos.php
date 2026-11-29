<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Comandos';
$grupos = [
	'Basico' => [
		['!diario', 'pega a recompensa diaria'],
		['!task', 'tasks de caca com recompensa'],
		['!boosted', 'criatura do dia (+50% exp e loot em dobro)'],
		['!bosses', 'bosses, salas livres e sua espera'],
	],
	'Loot' => [
		['!autoloot add <item>', 'poe um item na sua lista de autoloot'],
		['!autoloot remove <item>', 'tira um item da lista'],
		['!autoloot gold', 'liga/desliga o gold direto para o banco'],
		['!autoloot', 'mostra a lista'],
	],
	'FolgaCoins' => [
		['!store', 'o que se compra com FOC (no OTClient: botao Store)'],
		['!store comprar lootfoc', 'compra a LootFOC (450 FOC)'],
		['!vip', 'seu VIP, vantagens e pacotes'],
		['!vip comprar 30', 'compra 30 dias de VIP (ou 90)'],
		['!vip destino <cidade>', 'escolhe a cidade VIP do portal de Thais'],
	],
	'Montarias' => [
		['!montarias', 'suas montarias'],
		['!montarias loja', 'montarias a venda'],
		['!montaria comprar <nome>', 'compra uma montaria com FOC'],
		['!montar', 'monta/desmonta (ou Ctrl+R no OTClient)'],
	],
];
?>
<div class="fo-hero"><h1>Comandos</h1><p>Digite no chat do jogo.</p></div>
<?php foreach ($grupos as $nome => $lista) { ?>
<h2><?php echo $nome; ?></h2>
<table class="fo-tabela">
	<tr><th style="width:40%">Comando</th><th>O que faz</th></tr>
	<?php foreach ($lista as $c) { ?>
	<tr><td><code><?php echo htmlspecialchars($c[0]); ?></code></td><td><?php echo htmlspecialchars($c[1]); ?></td></tr>
	<?php } ?>
</table>
<?php } ?>
