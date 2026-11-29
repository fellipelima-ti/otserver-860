<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Regras';
$regras = [
	'Respeite os outros jogadores. Ofensas, racismo e assedio dao banimento.',
	'Proibido usar bot, macro ou programa que jogue sozinho.',
	'Proibido usar bugs. Achou um? Avise a equipe e ganhe reconhecimento.',
	'Nomes ofensivos ou que imitem a equipe (GM, God, Admin) serao trocados ou banidos.',
	'Vender personagens, itens ou FolgaCoins por dinheiro real fora do jogo e proibido.',
	'Nunca passe sua senha para ninguem. A equipe nunca pede a sua senha.',
	'Decisoes da equipe devem ser respeitadas. Reclamacoes sao feitas com educacao.',
];
?>
<div class="fo-hero"><h1>Regras do FolgaOt</h1><p>Jogando aqui, voce concorda com estas regras.</p></div>
<table class="fo-tabela">
	<tr><th style="width:40px">#</th><th>Regra</th></tr>
	<?php foreach ($regras as $i => $r) { ?>
	<tr><td><?php echo $i + 1; ?></td><td><?php echo $r; ?></td></tr>
	<?php } ?>
</table>
