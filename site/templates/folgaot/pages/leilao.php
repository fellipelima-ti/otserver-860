<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Leilão de casas';

// Leilao de casas: lances aqui, fim e entrega no servidor (data/scripts/helblazer/leilao_casas.lua).
// Colunas do TFS na tabela houses: bid, bid_end, last_bid, highest_bidder.
$HORAS = 24;          // duracao do leilao a partir do 1o lance
$PRORROGAR = 600;     // lance nos ultimos 10 minutos estica para 10 minutos
$AUMENTO = 5;         // % minimo acima do lance atual
$precoSqm = (int)($config['lua']['housePriceEachSQM'] ?? 1000);
if ($precoSqm < 1) { $precoSqm = 1000; }

function fo_h($s) {
	return htmlspecialchars((string)$s, ENT_QUOTES, 'UTF-8');
}
function fo_gold($n) {
	return number_format((int)$n, 0, ',', '.');
}
function fo_resta($fim) {
	$s = max(0, (int)$fim - time());
	return sprintf('%dh%02d', intdiv($s, 3600), intdiv($s % 3600, 60));
}
function fo_minimo($casa, $precoSqm, $aumento) {
	$preco = max(1, (int)$casa['size']) * $precoSqm;
	if ((int)$casa['bid'] <= 0) {
		return $preco;
	}
	return max((int)$casa['bid'] + 1, (int)ceil((int)$casa['bid'] * (100 + $aumento) / 100));
}

$fo_msg = '';
$fo_erro = false;
$agora = time();

$cidades = [];
foreach ($db->query('SELECT `id`, `name` FROM `towns` ORDER BY `name`') as $t) {
	$cidades[(int)$t['id']] = $t['name'];
}

$personagens = [];
if ($logged) {
	$conta = (int)$account_logged->getId();
	foreach ($db->query('SELECT `id`, `name`, `balance` FROM `players` WHERE `account_id` = ' . $conta . ' ORDER BY `name`') as $p) {
		$personagens[(int)$p['id']] = $p;
	}
	if (empty($_SESSION['fo_leilao_token'])) {
		$_SESSION['fo_leilao_token'] = bin2hex(random_bytes(16));
	}
	$token = $_SESSION['fo_leilao_token'];

	if ($_SERVER['REQUEST_METHOD'] === 'POST' && hash_equals($token, (string)($_POST['token'] ?? ''))) {
		$casaId = (int)($_POST['casa'] ?? 0);
		$pid = (int)($_POST['personagem'] ?? 0);
		$valor = (int)preg_replace('/\D/', '', (string)($_POST['valor'] ?? ''));
		$casa = $db->query('SELECT * FROM `houses` WHERE `id` = ' . $casaId)->fetch();
		$minimo = $casa ? fo_minimo($casa, $precoSqm, $AUMENTO) : 0;
		if (!$casa || (int)$casa['owner'] !== 0) {
			$fo_msg = 'Essa casa não está livre.'; $fo_erro = true;
		} elseif ((int)$casa['bid_end'] > 0 && (int)$casa['bid_end'] <= $agora) {
			$fo_msg = 'O leilão dessa casa já acabou. O servidor está entregando a casa ao vencedor.'; $fo_erro = true;
		} elseif (!isset($personagens[$pid])) {
			$fo_msg = 'Escolha um personagem da sua conta.'; $fo_erro = true;
		} elseif ($db->query('SELECT `id` FROM `houses` WHERE `owner` = ' . $pid)->fetch()) {
			$fo_msg = 'Esse personagem já tem uma casa.'; $fo_erro = true;
		} elseif ($db->query('SELECT `id` FROM `houses` WHERE `highest_bidder` = ' . $pid . ' AND `id` <> ' . $casaId . ' AND `owner` = 0 AND `bid_end` > ' . $agora)->fetch()) {
			$fo_msg = 'Esse personagem já está ganhando o leilão de outra casa.'; $fo_erro = true;
		} elseif ($valor < $minimo) {
			$fo_msg = 'O lance mínimo para essa casa é ' . fo_gold($minimo) . ' gold.'; $fo_erro = true;
		} elseif ((int)$personagens[$pid]['balance'] < $valor) {
			$fo_msg = $personagens[$pid]['name'] . ' tem só ' . fo_gold($personagens[$pid]['balance']) . ' gold no banco. Deposite antes de dar o lance (o valor sai do banco quando o leilão acabar).'; $fo_erro = true;
		} else {
			// so grava se ninguem deu um lance maior nesse meio tempo
			$st = $db->prepare('UPDATE `houses` SET `last_bid` = `bid`, `bid` = :v, `highest_bidder` = :p,
				`bid_end` = IF(`bid_end` = 0, :fim, IF(`bid_end` - :agora < :prorrogar, :agora2 + :prorrogar2, `bid_end`))
				WHERE `id` = :id AND `owner` = 0 AND `bid` < :v2 AND (`bid_end` = 0 OR `bid_end` > :agora3)');
			$st->execute([':v' => $valor, ':p' => $pid, ':fim' => $agora + $HORAS * 3600, ':agora' => $agora, ':prorrogar' => $PRORROGAR,
				':agora2' => $agora, ':prorrogar2' => $PRORROGAR, ':id' => $casaId, ':v2' => $valor, ':agora3' => $agora]);
			if ($st->rowCount() > 0) {
				$fo_msg = 'Lance de ' . fo_gold($valor) . ' gold dado na casa ' . $casa['name'] . ' com ' . $personagens[$pid]['name'] . '. Boa sorte!';
			} else {
				$fo_msg = 'Alguém deu um lance maior antes de você. Veja o novo valor e tente de novo.'; $fo_erro = true;
			}
		}
		$_GET['cidade'] = $casa ? (int)$casa['town_id'] : ($_GET['cidade'] ?? 0);
	}
}

$abertos = $db->query('SELECT h.*, p.`name` AS `lider` FROM `houses` h LEFT JOIN `players` p ON p.`id` = h.`highest_bidder`
	WHERE h.`owner` = 0 AND h.`bid_end` > ' . $agora . ' ORDER BY h.`bid_end`')->fetchAll();
$cidade = (int)($_GET['cidade'] ?? 0);
$livres = [];
if ($cidade > 0) {
	$livres = $db->query('SELECT * FROM `houses` WHERE `owner` = 0 AND `town_id` = ' . $cidade . ' ORDER BY `name` LIMIT 300')->fetchAll();
}
$porCidade = [];
foreach ($db->query('SELECT `town_id`, COUNT(*) AS n FROM `houses` WHERE `owner` = 0 GROUP BY `town_id`') as $r) {
	$porCidade[(int)$r['town_id']] = (int)$r['n'];
}

function fo_form_lance($casa, $personagens, $token, $precoSqm, $aumento) {
	if (!$personagens) {
		return '';
	}
	$min = fo_minimo($casa, $precoSqm, $aumento);
	$s = '<form method="post" style="display:flex;gap:4px;flex-wrap:wrap;margin:0">'
		. '<input type="hidden" name="token" value="' . fo_h($token) . '" />'
		. '<input type="hidden" name="casa" value="' . (int)$casa['id'] . '" />'
		. '<select name="personagem">';
	foreach ($personagens as $pid => $p) {
		$s .= '<option value="' . $pid . '">' . fo_h($p['name']) . ' (' . fo_gold($p['balance']) . ')</option>';
	}
	return $s . '</select><input type="text" name="valor" size="10" value="' . $min . '" /><button type="submit">Dar lance</button></form>';
}
?>
<div class="fo-hero">
	<h1>Leilão de casas</h1>
	<p>Dê lances nas casas livres com o dinheiro do <b>banco</b> do seu personagem. O primeiro lance abre o leilão por <?php echo $HORAS; ?> horas;
	quem tiver o maior lance no fim leva a casa (o valor sai do banco na hora). Um lance nos últimos 10 minutos estica o leilão para 10 minutos.</p>
	<p>Lance mínimo: o preço da casa (<?php echo fo_gold($precoSqm); ?> gold por metro) e depois <?php echo $AUMENTO; ?>% acima do lance atual.
	O personagem não pode ter casa nem estar ganhando outro leilão. No jogo: <code>!leilao</code>.</p>
</div>

<?php if ($fo_msg !== '') { ?>
<div class="fo-aviso" style="<?php echo $fo_erro ? 'border-color:#a33;' : ''; ?>"><?php echo fo_h($fo_msg); ?></div>
<?php } ?>
<?php if (!$logged) { ?>
<div class="fo-aviso">Entre na sua conta para dar lances. <a href="<?php echo getLink('account/manage'); ?>">Entrar</a></div>
<?php } ?>

<h2>Leilões abertos</h2>
<table class="fo-tabela">
	<tr><th>Casa</th><th>Cidade</th><th>Metros</th><th>Lance atual</th><th>Ganhando</th><th>Acaba em</th><?php echo $logged ? '<th>Seu lance</th>' : ''; ?></tr>
	<?php foreach ($abertos as $c) { ?>
	<tr>
		<td><?php echo fo_h($c['name']); ?></td>
		<td><?php echo fo_h($cidades[(int)$c['town_id']] ?? '-'); ?></td>
		<td><?php echo (int)$c['size']; ?></td>
		<td><b><?php echo fo_gold($c['bid']); ?></b></td>
		<td><?php echo fo_h($c['lider'] ?? '-'); ?><?php echo isset($personagens[(int)$c['highest_bidder']]) ? ' <b>(você)</b>' : ''; ?></td>
		<td><?php echo fo_resta($c['bid_end']); ?></td>
		<?php echo $logged ? '<td>' . fo_form_lance($c, $personagens, $token, $precoSqm, $AUMENTO) . '</td>' : ''; ?>
	</tr>
	<?php } ?>
	<?php if (!$abertos) { echo '<tr><td colspan="7">Nenhum leilão aberto. Escolha uma cidade abaixo e dê o primeiro lance!</td></tr>'; } ?>
</table>

<h2>Casas livres</h2>
<p class="fo-cidades">
	<?php foreach ($cidades as $id => $nome) {
		if (empty($porCidade[$id])) { continue; }
		$ativa = $id === $cidade ? ' style="font-weight:bold;color:var(--dourado)"' : '';
		echo '<a href="' . getLink('leilao') . '?cidade=' . $id . '"' . $ativa . '>' . fo_h($nome) . ' (' . $porCidade[$id] . ')</a> &nbsp; ';
	} ?>
</p>
<?php if ($cidade <= 0) { echo '<p>Escolha uma cidade para ver as casas livres.</p>'; } ?>
<?php if ($cidade > 0) { ?>
<table class="fo-tabela">
	<tr><th>Casa</th><th>Metros</th><th>Camas</th><th>Aluguel</th><th>Lance mínimo</th><?php echo $logged ? '<th>Lance</th>' : ''; ?></tr>
	<?php foreach ($livres as $c) {
		$emLeilao = (int)$c['bid_end'] > $agora; ?>
	<tr>
		<td><?php echo fo_h($c['name']); ?><?php echo $emLeilao ? ' <b>(em leilão)</b>' : ''; ?></td>
		<td><?php echo (int)$c['size']; ?></td>
		<td><?php echo (int)$c['beds']; ?></td>
		<td><?php echo fo_gold($c['rent']); ?></td>
		<td><?php echo fo_gold(fo_minimo($c, $precoSqm, $AUMENTO)); ?></td>
		<?php echo $logged ? '<td>' . fo_form_lance($c, $personagens, $token, $precoSqm, $AUMENTO) . '</td>' : ''; ?>
	</tr>
	<?php } ?>
	<?php if (!$livres) { echo '<tr><td colspan="6">Nenhuma casa livre nesta cidade.</td></tr>'; } ?>
</table>
<?php } ?>
