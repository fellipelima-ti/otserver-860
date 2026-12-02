<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'VIP e Store';

$foc = null;
$vipDias = 0;
if ($logged) {
	try {
		$r = $db->query('SELECT `coins`, `vip_ate` FROM `accounts` WHERE `id` = ' . (int)$account_logged->getId())->fetch();
		if ($r) {
			$foc = (int)$r['coins'];
			$vipDias = max(0, (int)ceil(((int)$r['vip_ate'] - time()) / 86400));
		}
	} catch (Throwable $e) {
	}
}
?>
<div class="fo-hero">
	<img src="<?php echo $template_path; ?>/images/moeda_foc.png" alt="FolgaCoin" width="96" height="96" />
	<h1>VIP e Store</h1>
	<p>Tudo e pago com <b>FolgaCoins (FOC)</b>. No jogo, clique no botao <b>Store</b> do cliente FolgaOt.</p>
</div>

<?php if ($logged && $foc !== null) { ?>
<div class="fo-aviso">
	Sua conta tem <b><?php echo $foc; ?> FOC</b>.
	<?php echo $vipDias > 0 ? 'Voce e <b>VIP</b>: faltam <b>' . $vipDias . ' dia(s)</b>.' : 'Voce ainda nao e VIP.'; ?>
</div>
<?php } ?>

<h2>VIP</h2>
<div class="fo-cards">
	<div class="fo-card fo-card-dourado">
		<h3>VIP 30 dias</h3>
		<p class="fo-preco">30 FOC</p>
		<p>No jogo: <code>!vip comprar 30</code></p>
	</div>
	<div class="fo-card fo-card-dourado">
		<h3>VIP 90 dias</h3>
		<p class="fo-preco">80 FOC</p>
		<p>No jogo: <code>!vip comprar 90</code></p>
	</div>
</div>
<table class="fo-tabela">
	<tr><th>Vantagem do VIP</th><th>Como funciona</th></tr>
	<tr><td>Hunts VIP</td><td>6 cavernas enormes de 4 andares (level 200 a 450+), com portais espalhados em volta de Rhyves.</td></tr>
	<tr><td>Rhyves, a cidade VIP</td><td>Cidade so para VIP com depot, banco, lojas VIP e 50 casas. A entrada e pelo portal do templo de Thais, no andar de cima.</td></tr>
	<tr><td>Bosses VIP</td><td>Cavaleiro Caido e Capitao Mare Negra, perto de Rhyves, com bau de recompensa. <a href="<?php echo getLink('bosses'); ?>">Ver bosses</a></td></tr>
	<tr><td>Experiencia</td><td>+10% de experiencia de monstros</td></tr>
	<tr><td>Raridade</td><td>+10% de chance de item Raro, Epico ou Lendario</td></tr>
	<tr><td>Barco</td><td>Viagens com o Marinheiro Folga de graca</td></tr>
	<tr><td>Conta inteira</td><td>Vale para todos os personagens da conta. Comprar com o VIP ativo soma os dias.</td></tr>
</table>

<h2>Store</h2>
<table class="fo-tabela">
	<tr><th>Oferta</th><th>Preco</th><th>O que e</th></tr>
	<tr><td>LootFOC</td><td>450 FOC</td><td>Bolsa que nao pesa, com 1.017 espacos (4 paginas). Recebe os itens do <code>!autoloot</code>.</td></tr>
	<tr><td>XP Boost</td><td>15 FOC</td><td>+30% de experiencia por 1 hora (comprar de novo soma o tempo).</td></tr>
	<tr><td>Todas as bencaos</td><td>15 FOC</td><td>As 5 bencaos de uma vez.</td></tr>
	<tr><td>Teleporte para o templo</td><td>3 FOC</td><td>Volta na hora para o templo da sua cidade (sem battle).</td></tr>
	<tr><td>Pocoes</td><td>4 a 10 FOC</td><td>Pacotes de 100 pocoes.</td></tr>
	<tr><td>Montarias</td><td>15 a 120 FOC</td><td>Mais de 200 montarias. Monte com Ctrl+R ou <code>!montar</code>.</td></tr>
</table>
<p>Na janela Store do cliente tambem da para <b>dar FOC de presente</b> para outro personagem e ver o historico de compras da conta.</p>
