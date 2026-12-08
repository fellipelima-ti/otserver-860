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
<p>O VIP é a melhor forma de evoluir no FolgaOt: mais experiência, uma cidade só sua, hunts enormes com respawn rápido, recompensa todo dia e várias facilidades. Vale para <b>todos os personagens da conta</b>.</p>
<div class="fo-cards">
	<div class="fo-card fo-card-dourado">
		<h3>VIP 30 dias</h3>
		<p class="fo-preco">30 FOC</p>
		<p>No jogo: <code>!vip comprar 30</code> ou na Store</p>
	</div>
	<div class="fo-card fo-card-dourado">
		<h3>VIP 90 dias</h3>
		<p class="fo-preco">80 FOC</p>
		<p>No jogo: <code>!vip comprar 90</code> ou na Store</p>
		<p><small>Sai mais barato: 10 dias de graça.</small></p>
	</div>
</div>

<h3>Free x VIP</h3>
<table class="fo-tabela">
	<tr><th></th><th>Free</th><th>VIP</th></tr>
	<tr><td>Experiência</td><td>70x</td><td><b>70x +30%</b> (91x) e <b>+20% a mais</b> em Rhyves e nas hunts VIP (até 105x)</td></tr>
	<tr><td>Cidade VIP (Rhyves)</td><td>-</td><td><b>Sim</b>: depot, banco, lojas VIP, 50 casas, forja e santuário de imbuement</td></tr>
	<tr><td>Hunts VIP (11 cavernas)</td><td>-</td><td><b>Sim</b>, com respawn de 30 segundos e luz própria</td></tr>
	<tr><td>Bosses VIP</td><td>-</td><td><b>Cavaleiro Caído</b> e <b>Capitão Maré Negra</b></td></tr>
	<tr><td>Quest A Lenda de Rhyves</td><td>-</td><td><b>Sim</b></td></tr>
	<tr><td>Recompensa diária VIP</td><td>-</td><td><b>20.000 gold, 30 poções e 1 coringa de prey</b> por dia; +5 FOC a cada 7 dias</td></tr>
	<tr><td>Chance de item Raro, Épico ou Lendário</td><td>normal</td><td><b>+10%</b></td></tr>
	<tr><td>Centro de Treino (480 cabines)</td><td>-</td><td><b>Sim</b>: skills e magia 50% mais rápido</td></tr>
	<tr><td>Autoloot (<code>!autoloot</code>)</td><td>-</td><td><b>Sim</b></td></tr>
	<tr><td>Bênçãos (<code>!bless</code>)</td><td>Preço normal</td><td><b>20% de desconto</b></td></tr>
	<tr><td>Refinamento (<code>!refinar</code>)</td><td>chance normal</td><td><b>+5% de chance</b></td></tr>
	<tr><td>Passe de temporada (<code>!passe</code>)</td><td>trilha grátis</td><td><b>trilha VIP também</b>: +20 FOC, o dobro de gold, coringas e poções por mês</td></tr>
	<tr><td>Montarias</td><td>-</td><td><b>Sim</b> (Ctrl+R ou <code>!montar</code>)</td></tr>
	<tr><td>Espaços de Prey</td><td>2</td><td><b>3</b></td></tr>
	<tr><td>Espaços de Tarefas de caça</td><td>2</td><td><b>3</b></td></tr>
	<tr><td>Barco do Marinheiro Folga</td><td>100 gold por viagem</td><td><b>De graça</b></td></tr>
</table>

<h3>Todas as vantagens, explicadas</h3>
<table class="fo-tabela">
	<tr><th>Vantagem</th><th>Como funciona</th></tr>
	<tr><td>Experiência</td><td>Todo mundo ganha 70x. Quem tem VIP ganha +30% de experiência de monstros em qualquer lugar e mais +20% caçando em Rhyves e nas hunts VIP (até +50% no total). Soma com o XP Boost da Store, com a criatura do dia e com o Prey.</td></tr>
	<tr><td>Rhyves, a cidade VIP</td><td>Cidade só para VIP, com depot, banco, lojas VIP, 50 casas, a <b>forja</b> (encantamento elemental da arma) e o <b>santuário de imbuement</b>. Para entrar, fale com o <b>Marinheiro VIP</b> no barco VIP do porto de Thais (só entra no barco quem tem VIP). Se o VIP acabar, o personagem é levado para Thais.</td></tr>
	<tr><td>Hunts VIP</td><td>11 cavernas enormes de 4 andares (level 200 a 1000+), em volta de Rhyves, com entrada por escada, bueiro, túmulo, baú, trono ou portal. Os monstros voltam em 30 segundos e a caverna fica iluminada. As mais fortes têm monstros do Tibia atual: cobras, falcões, true asuras, demônios do Ferumbras e Soul War.</td></tr>
	<tr><td>Bosses VIP</td><td>Cavaleiro Caído e Capitão Maré Negra, perto de Rhyves, com baú de recompensa (FOC, itens e chance de equipamento Épico ou Lendário). <a href="<?php echo getLink('bosses'); ?>">Ver bosses</a></td></tr>
	<tr><td>A Lenda de Rhyves</td><td>Quest exclusiva: fale com o Ancião Rhyvaldo, prove o seu valor nas hunts VIP, ache os 3 braseiros antigos e derrote os guardiões. Acompanhe com <code>!lenda</code>.</td></tr>
	<tr><td>Recompensa diária</td><td>Uma vez por dia por conta: <code>!vip recompensa</code>. Vem 20.000 gold no banco, 30 poções (de vida para knight, de mana para os outros) e 1 coringa de prey. A cada 7 recompensas pegas, mais 5 FolgaCoins. Ao entrar no jogo, o servidor avisa quando a recompensa está esperando.</td></tr>
	<tr><td>Raridade</td><td>+10% de chance de o loot vir como item Raro, Épico ou Lendário (com atributos extras).</td></tr>
	<tr><td>Centro de Treino VIP</td><td>Portal em Thais (na frente do Alfaiate Adalberto): 4 andares com 480 cabines e saco de pancada. Skills e magia sobem 50% mais rápido, o escudo treina junto, a mana volta mais rápido e você não é desconectado por ficar parado.</td></tr>
	<tr><td>Autoloot</td><td><code>!autoloot add &lt;item&gt;</code>: os itens da sua lista saem do corpo e caem direto na LootFOC.</td></tr>
	<tr><td>Montarias</td><td>Só quem tem VIP ativo consegue montar. As montarias compradas continuam suas: renovou o VIP, elas voltam a funcionar.</td></tr>
	<tr><td>Prey e Tarefas de caça</td><td>O 3º espaço de Prey e o 3º espaço de Tarefas de caça são só para VIP.</td></tr>
	<tr><td>Barco</td><td>Viagens com o Marinheiro Folga de graça (sem VIP, 100 gold por viagem).</td></tr>
	<tr><td>Conta inteira</td><td>O VIP vale para todos os personagens da conta. Comprar com o VIP ativo soma os dias.</td></tr>
</table>

<h3>Como comprar e usar</h3>
<ol>
	<li>Consiga <b>FolgaCoins (FOC)</b>: para comprar, fale com a equipe pela página <a href="<?php echo getLink('suporte'); ?>">Suporte</a>. Também ganha FOC jogando (bosses, recompensa VIP, eventos).</li>
	<li>No jogo, abra a <b>Store</b> do cliente FolgaOt (categoria VIP) ou digite <code>!vip comprar 30</code> (ou 90).</li>
	<li>Digite <code>!vip</code> para ver quantos dias faltam, as vantagens e os pacotes.</li>
	<li>Pegue a recompensa do dia com <code>!vip recompensa</code>.</li>
	<li>Para ir a Rhyves: barco VIP do porto de Thais, fale <b>hi</b> com o Marinheiro VIP, diga <b>rhyves</b> e depois <b>sim</b>.</li>
</ol>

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
