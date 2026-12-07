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
	<p>Tudo é pago com <b>FolgaCoins (FOC)</b>. No jogo, clique no botão <b>Store</b> do cliente FolgaOt.</p>
</div>

<?php if ($logged && $foc !== null) { ?>
<div class="fo-aviso">
	Sua conta tem <b><?php echo $foc; ?> FOC</b>.
	<?php echo $vipDias > 0 ? 'Você é <b>VIP</b>: faltam <b>' . $vipDias . ' dia(s)</b>.' : 'Você ainda não é VIP.'; ?>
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
	<tr><td>Hunts VIP</td><td>11 cavernas enormes de 4 andares (level 200 a 1000+), com portais em Rhyves e em volta da cidade. As 5 mais fortes têm monstros do Tibia atual: cobras, falcões, true asuras, demônios do Ferumbras e Soul War.</td></tr>
	<tr><td>Cidades VIP</td><td>Rhyves (a cidade VIP do FolgaOt, com depot, banco, lojas VIP e 50 casas), Gnomprona (Jardins Primais, Magma Bubble e The Primal Menace), Kazordoon, Farmine e Cormaya. Não tem portal: quem leva é o NPC <b>Guia VIP Valentim</b>, no barco VIP do porto de Thais (só entra no barco quem tem VIP).</td></tr>
	<tr><td>Bosses VIP</td><td>Cavaleiro Caído e Capitão Maré Negra, perto de Rhyves, com baú de recompensa. <a href="<?php echo getLink('bosses'); ?>">Ver bosses</a></td></tr>
	<tr><td>Experiência</td><td>+30% de experiência de monstros, e +20% a mais caçando nas cidades VIP e nas hunts VIP (até +50%)</td></tr>
	<tr><td>Raridade</td><td>+10% de chance de item Raro, Épico ou Lendário</td></tr>
	<tr><td>Centro de Treino</td><td>Portal em Thais (na frente do Alfaiate Adalberto): 4 andares com 480 cabines e saco de pancada; skills e magia 50% mais rápido, escudo treinando junto e mana mais rápida, sem ser desconectado por ficar parado</td></tr>
	<tr><td>Autoloot</td><td><code>!autoloot add &lt;item&gt;</code>: os itens da sua lista saem do corpo e caem direto na LootFOC</td></tr>
	<tr><td>Montarias</td><td>Só quem tem VIP ativo consegue montar (as montarias compradas continuam suas)</td></tr>
	<tr><td>Barco</td><td>Viagens com o Marinheiro Folga de graça</td></tr>
	<tr><td>Conta inteira</td><td>Vale para todos os personagens da conta. Comprar com o VIP ativo soma os dias.</td></tr>
</table>

<h2>Store</h2>
<table class="fo-tabela">
	<tr><th>Oferta</th><th>Preço</th><th>O que é</th></tr>
	<tr><td><img src="<?php echo $template_path; ?>/images/lootfoc.png" alt="" style="width:36px;vertical-align:middle;margin-right:6px;">LootFOC</td><td>450 FOC</td><td>Bolsa que não pesa, com 1.017 espaços (4 páginas). Recebe os itens do <code>!autoloot</code>.</td></tr>
	<tr><td>XP Boost</td><td>15 FOC</td><td>+30% de experiência por 1 hora (comprar de novo soma o tempo).</td></tr>
	<tr><td>Todas as bênçãos</td><td>40 FOC</td><td>As 5 bênçãos de uma vez.</td></tr>
	<tr><td>Teleporte para o templo</td><td>25 FOC</td><td>Volta na hora para o templo da sua cidade (sem battle).</td></tr>
	<tr><td>Poções</td><td>10 a 20 FOC</td><td>Pacotes de 100 poções.</td></tr>
	<tr><td>Montarias</td><td>75 a 500 FOC</td><td>Mais de 200 montarias. Para montar é preciso ter VIP ativo (Ctrl+R ou <code>!montar</code>).</td></tr>
</table>
<p>Na janela Store do cliente também dá para <b>dar FOC de presente</b> para outro personagem e ver o histórico de compras da conta. Os preços podem mudar; o valor certo é sempre o da Store no jogo.</p>
