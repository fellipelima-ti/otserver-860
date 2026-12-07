<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Bazar de personagens';

// Bazar de personagens (como o Char Bazaar do Tibia atual), pago em FolgaCoins (FOC).
// Leiloes e lances aqui; o fim do leilao (entrega do personagem e pagamento) e no servidor:
// data/scripts/helblazer/bazar.lua (que tambem cria a tabela folgaot_bazar).
$TAXA = 10;          // % que fica com o servidor na venda
$AUMENTO = 5;        // % minimo acima do lance atual
$PRORROGAR = 600;    // lance nos ultimos 10 minutos estica para 10 minutos
$DIAS = [1, 2, 3, 5, 7];
$MIN_FOC = 10;       // lance minimo que o vendedor pode pedir
$MIN_LEVEL = 8;

$VOC = [0 => 'Sem vocação', 1 => 'Sorcerer', 2 => 'Druid', 3 => 'Paladin', 4 => 'Knight',
	5 => 'Master Sorcerer', 6 => 'Elder Druid', 7 => 'Royal Paladin', 8 => 'Elite Knight'];

if (!function_exists('fo_h')) {
	function fo_h($s) { return htmlspecialchars((string)$s, ENT_QUOTES, 'UTF-8'); }
}
function fo_bz_resta($fim) {
	$s = max(0, (int)$fim - time());
	if ($s >= 86400) { return sprintf('%dd %02dh', intdiv($s, 86400), intdiv($s % 86400, 3600)); }
	return sprintf('%dh%02d', intdiv($s, 3600), intdiv($s % 3600, 60));
}
function fo_bz_minimo($l, $aumento) {
	if ((int)$l['lance'] <= 0) { return (int)$l['minimo']; }
	return max((int)$l['lance'] + 1, (int)ceil((int)$l['lance'] * (100 + $aumento) / 100));
}

$fo_msg = '';
$fo_erro = false;
$agora = time();

$tabelaOk = true;
try {
	$db->query('SELECT 1 FROM `folgaot_bazar` LIMIT 1');
} catch (Throwable $e) {
	$tabelaOk = false;
}

$conta = 0;
$coins = 0;
$meus = [];
if ($logged && $tabelaOk) {
	$conta = (int)$account_logged->getId();
	if (empty($_SESSION['fo_bazar_token'])) {
		$_SESSION['fo_bazar_token'] = bin2hex(random_bytes(16));
	}
	$token = $_SESSION['fo_bazar_token'];

	if ($_SERVER['REQUEST_METHOD'] === 'POST' && hash_equals($token, (string)($_POST['token'] ?? ''))) {
		$acao = (string)($_POST['acao'] ?? '');

		if ($acao === 'vender') {
			$pid = (int)($_POST['personagem'] ?? 0);
			$minimo = (int)preg_replace('/\D/', '', (string)($_POST['minimo'] ?? ''));
			$dias = (int)($_POST['dias'] ?? 0);
			$desc = mb_substr(trim(strip_tags((string)($_POST['descricao'] ?? ''))), 0, 200);
			$p = $db->query('SELECT `id`, `name`, `level`, `group_id` FROM `players` WHERE `id` = ' . $pid . ' AND `account_id` = ' . $conta)->fetch();
			if (!$p) {
				$fo_msg = 'Escolha um personagem da sua conta.'; $fo_erro = true;
			} elseif ((int)$p['group_id'] > 1) {
				$fo_msg = 'Personagens da equipe não podem ser vendidos.'; $fo_erro = true;
			} elseif ((int)$p['level'] < $MIN_LEVEL) {
				$fo_msg = 'O personagem precisa ter pelo menos level ' . $MIN_LEVEL . '.'; $fo_erro = true;
			} elseif ($db->query('SELECT 1 FROM `players_online` WHERE `player_id` = ' . $pid)->fetch()) {
				$fo_msg = $p['name'] . ' está online. Saia do jogo com ele antes de colocar à venda.'; $fo_erro = true;
			} elseif ($db->query('SELECT 1 FROM `houses` WHERE `owner` = ' . $pid)->fetch()) {
				$fo_msg = $p['name'] . ' tem uma casa. Deixe a casa antes de vender o personagem.'; $fo_erro = true;
			} elseif ($db->query('SELECT 1 FROM `guilds` WHERE `ownerid` = ' . $pid)->fetch()) {
				$fo_msg = $p['name'] . ' é líder de uma guild. Passe a liderança antes de vender.'; $fo_erro = true;
			} elseif ($db->query('SELECT 1 FROM `folgaot_bazar` WHERE `player_id` = ' . $pid . ' AND `estado` = 0')->fetch()) {
				$fo_msg = $p['name'] . ' já está à venda.'; $fo_erro = true;
			} elseif ($minimo < $MIN_FOC) {
				$fo_msg = 'O lance mínimo precisa ser de pelo menos ' . $MIN_FOC . ' FOC.'; $fo_erro = true;
			} elseif (!in_array($dias, $DIAS, true)) {
				$fo_msg = 'Escolha a duração do leilão.'; $fo_erro = true;
			} else {
				$st = $db->prepare('INSERT INTO `folgaot_bazar` (`player_id`, `vendedor`, `minimo`, `inicio`, `fim`, `descricao`) VALUES (?, ?, ?, ?, ?, ?)');
				$st->execute([$pid, $conta, $minimo, $agora, $agora + $dias * 86400, $desc]);
				$fo_msg = $p['name'] . ' está à venda no Bazar por ' . $dias . ' dia(s), com lance mínimo de ' . $minimo . ' FOC. Enquanto o leilão estiver aberto ele não pode entrar no jogo.';
			}

		} elseif ($acao === 'cancelar') {
			$id = (int)($_POST['leilao'] ?? 0);
			$st = $db->prepare('UPDATE `folgaot_bazar` SET `estado` = 3 WHERE `id` = ? AND `vendedor` = ? AND `estado` = 0 AND `lance` = 0');
			$st->execute([$id, $conta]);
			if ($st->rowCount() > 0) {
				$fo_msg = 'Leilão cancelado. O personagem já pode entrar no jogo de novo.';
			} else {
				$fo_msg = 'Só dá para cancelar um leilão seu que ainda não recebeu lances.'; $fo_erro = true;
			}

		} elseif ($acao === 'lance') {
			$id = (int)($_POST['leilao'] ?? 0);
			$valor = (int)preg_replace('/\D/', '', (string)($_POST['valor'] ?? ''));
			try {
				$db->beginTransaction();
				$l = $db->query('SELECT * FROM `folgaot_bazar` WHERE `id` = ' . $id . ' FOR UPDATE')->fetch();
				$minimoLance = $l ? fo_bz_minimo($l, $AUMENTO) : 0;
				if (!$l || (int)$l['estado'] !== 0 || (int)$l['fim'] <= $agora) {
					throw new RuntimeException('Esse leilão já acabou.');
				}
				if ((int)$l['vendedor'] === $conta) {
					throw new RuntimeException('Você não pode dar lance no seu próprio personagem.');
				}
				if ((int)$l['comprador'] === $conta) {
					throw new RuntimeException('Você já tem o maior lance nesse personagem.');
				}
				if ($valor < $minimoLance) {
					throw new RuntimeException('O lance mínimo agora é ' . $minimoLance . ' FOC.');
				}
				$st = $db->prepare('UPDATE `accounts` SET `coins` = `coins` - ? WHERE `id` = ? AND `coins` >= ?');
				$st->execute([$valor, $conta, $valor]);
				if ($st->rowCount() < 1) {
					throw new RuntimeException('Você não tem ' . $valor . ' FOC na conta.');
				}
				if ((int)$l['comprador'] > 0 && (int)$l['lance'] > 0) {
					$db->prepare('UPDATE `accounts` SET `coins` = `coins` + ? WHERE `id` = ?')->execute([(int)$l['lance'], (int)$l['comprador']]);
				}
				$fim = (int)$l['fim'];
				if ($fim - $agora < $PRORROGAR) { $fim = $agora + $PRORROGAR; }
				$db->prepare('UPDATE `folgaot_bazar` SET `lance` = ?, `comprador` = ?, `fim` = ? WHERE `id` = ?')->execute([$valor, $conta, $fim, $id]);
				$db->commit();
				$fo_msg = 'Lance de ' . $valor . ' FOC dado! As FOC ficam guardadas: se alguém cobrir o seu lance, elas voltam para a sua conta na hora.';
			} catch (Throwable $e) {
				if ($db->inTransaction()) { $db->rollBack(); }
				$fo_msg = $e instanceof RuntimeException ? $e->getMessage() : 'Não foi possível dar o lance agora. Tente de novo.';
				$fo_erro = true;
			}
		}
	}

	$r = $db->query('SELECT `coins` FROM `accounts` WHERE `id` = ' . $conta)->fetch();
	$coins = $r ? (int)$r['coins'] : 0;
	$meus = $db->query('SELECT `id`, `name`, `level`, `vocation` FROM `players` WHERE `account_id` = ' . $conta . ' AND `group_id` <= 1 ORDER BY `name`')->fetchAll();
}

$abertos = [];
$vendidos = [];
if ($tabelaOk) {
	$abertos = $db->query('SELECT b.*, p.`name`, p.`level`, p.`vocation`, p.`sex`, p.`maglevel`, p.`health`, p.`healthmax`, p.`manamax`, p.`balance`,
		p.`skill_fist`, p.`skill_club`, p.`skill_sword`, p.`skill_axe`, p.`skill_dist`, p.`skill_shielding`, p.`skill_fishing`
		FROM `folgaot_bazar` b JOIN `players` p ON p.`id` = b.`player_id` WHERE b.`estado` = 0 AND b.`fim` > ' . $agora . ' ORDER BY b.`fim`')->fetchAll();
	$vendidos = $db->query('SELECT b.`lance`, b.`fim`, p.`name`, p.`level`, p.`vocation` FROM `folgaot_bazar` b JOIN `players` p ON p.`id` = b.`player_id`
		WHERE b.`estado` = 1 ORDER BY b.`fim` DESC LIMIT 15')->fetchAll();
}
?>
<div class="fo-hero">
	<h1>Bazar de personagens</h1>
	<p>Compre e venda personagens com <b>FolgaCoins (FOC)</b>, como no Char Bazaar do Tibia atual.</p>
</div>

<div class="fo-cards">
	<div class="fo-card"><h3>Vender</h3><p>Escolha um personagem seu (fora do jogo), o lance mínimo em FOC e quanto tempo o leilão dura (1 a 7 dias). Enquanto estiver à venda ele não entra no jogo.</p></div>
	<div class="fo-card"><h3>Dar lance</h3><p>As FOC do lance saem da sua conta na hora e ficam guardadas. Se alguém cobrir o seu lance, elas voltam na hora. Lance nos últimos 10 minutos estica o leilão para 10 minutos.</p></div>
	<div class="fo-card"><h3>Fim do leilão</h3><p>Quem tiver o maior lance recebe o personagem na conta (com tudo o que ele tem). O vendedor recebe o valor menos <?php echo $TAXA; ?>% de taxa. Sem lances, o personagem volta para o vendedor.</p></div>
</div>

<?php if ($fo_msg !== '') { ?>
<div class="fo-aviso" style="<?php echo $fo_erro ? 'border-color:#a33;' : ''; ?>"><?php echo fo_h($fo_msg); ?></div>
<?php } ?>

<?php if (!$tabelaOk) { ?>
<div class="fo-aviso">O Bazar abre assim que o servidor for atualizado e ligado.</div>
<?php } elseif (!$logged) { ?>
<div class="fo-aviso">Entre na sua conta para vender ou dar lances. <a href="<?php echo getLink('account/manage'); ?>">Entrar</a></div>
<?php } else { ?>
<div class="fo-aviso">Sua conta tem <b><?php echo $coins; ?> FOC</b>.</div>
<?php } ?>

<h2>Personagens à venda</h2>
<table class="fo-tabela">
	<tr><th>Personagem</th><th>Skills</th><th>Lance</th><th>Acaba em</th><?php echo $logged ? '<th></th>' : ''; ?></tr>
	<?php foreach ($abertos as $l) {
		$min = fo_bz_minimo($l, $AUMENTO);
		$ehMeu = $logged && (int)$l['vendedor'] === $conta;
		$ganhando = $logged && (int)$l['comprador'] === $conta; ?>
	<tr>
		<td><b><a href="<?php echo getLink('characters') . '/' . urlencode($l['name']); ?>"><?php echo fo_h($l['name']); ?></a></b><br>
			Level <?php echo (int)$l['level']; ?> · <?php echo fo_h($VOC[(int)$l['vocation']] ?? '-'); ?> · <?php echo (int)$l['sex'] === 1 ? 'masculino' : 'feminino'; ?><br>
			<small>Vida <?php echo (int)$l['healthmax']; ?> · Mana <?php echo (int)$l['manamax']; ?> · Banco <?php echo number_format((int)$l['balance'], 0, ',', '.'); ?> gold</small>
			<?php if ($l['descricao'] !== '') { echo '<br><small><i>' . fo_h($l['descricao']) . '</i></small>'; } ?></td>
		<td><small>Magic level <?php echo (int)$l['maglevel']; ?><br>
			Clava <?php echo (int)$l['skill_club']; ?> · Espada <?php echo (int)$l['skill_sword']; ?> · Machado <?php echo (int)$l['skill_axe']; ?><br>
			Distância <?php echo (int)$l['skill_dist']; ?> · Escudo <?php echo (int)$l['skill_shielding']; ?> · Pesca <?php echo (int)$l['skill_fishing']; ?></small></td>
		<td><?php if ((int)$l['lance'] > 0) { ?><b><?php echo (int)$l['lance']; ?> FOC</b><?php echo $ganhando ? '<br><b>(seu lance)</b>' : ''; ?>
			<?php } else { ?>mínimo <b><?php echo (int)$l['minimo']; ?> FOC</b><br><small>sem lances</small><?php } ?></td>
		<td><?php echo fo_bz_resta($l['fim']); ?></td>
		<?php if ($logged) { ?>
		<td><?php if ($ehMeu) {
				if ((int)$l['lance'] === 0) { ?>
			<form method="post" style="margin:0"><input type="hidden" name="token" value="<?php echo fo_h($token); ?>" /><input type="hidden" name="acao" value="cancelar" />
				<input type="hidden" name="leilao" value="<?php echo (int)$l['id']; ?>" /><button type="submit">Cancelar</button></form>
			<?php } else { echo '<small>Seu personagem</small>'; }
			} elseif (!$ganhando) { ?>
			<form method="post" style="display:flex;gap:4px;margin:0"><input type="hidden" name="token" value="<?php echo fo_h($token); ?>" /><input type="hidden" name="acao" value="lance" />
				<input type="hidden" name="leilao" value="<?php echo (int)$l['id']; ?>" /><input type="text" name="valor" size="6" value="<?php echo $min; ?>" /><button type="submit">Dar lance</button></form>
			<?php } ?></td>
		<?php } ?>
	</tr>
	<?php } ?>
	<?php if (!$abertos) { echo '<tr><td colspan="5">Nenhum personagem à venda no momento.</td></tr>'; } ?>
</table>

<?php if ($logged && $tabelaOk) { ?>
<h2>Vender um personagem</h2>
<?php if (!$meus) { echo '<p>Sua conta não tem personagens que possam ser vendidos.</p>'; } else { ?>
<form method="post" class="fo-card" style="max-width:560px">
	<input type="hidden" name="token" value="<?php echo fo_h($token); ?>" />
	<input type="hidden" name="acao" value="vender" />
	<p><label>Personagem<br><select name="personagem">
		<?php foreach ($meus as $p) { echo '<option value="' . (int)$p['id'] . '">' . fo_h($p['name']) . ' (level ' . (int)$p['level'] . ', ' . fo_h($VOC[(int)$p['vocation']] ?? '-') . ')</option>'; } ?>
	</select></label></p>
	<p><label>Lance mínimo (FOC, a partir de <?php echo $MIN_FOC; ?>)<br><input type="text" name="minimo" size="8" value="<?php echo $MIN_FOC; ?>" /></label></p>
	<p><label>Duração<br><select name="dias"><?php foreach ($DIAS as $d) { echo '<option value="' . $d . '"' . ($d === 3 ? ' selected' : '') . '>' . $d . ' dia(s)</option>'; } ?></select></label></p>
	<p><label>Descrição (opcional)<br><input type="text" name="descricao" maxlength="200" style="width:100%" placeholder="Ex.: todas as quests feitas, addons, montarias..." /></label></p>
	<p><small>O personagem precisa estar fora do jogo, ter level <?php echo $MIN_LEVEL; ?> ou mais, não ter casa e não ser líder de guild. Ele sai da guild ao ser vendido.
	Vai com tudo o que tem: itens, banco, skills e quests. Você recebe o lance final menos <?php echo $TAXA; ?>% de taxa.</small></p>
	<p><button type="submit">Colocar à venda</button></p>
</form>
<?php } ?>
<?php } ?>

<?php if ($vendidos) { ?>
<h2>Últimas vendas</h2>
<table class="fo-tabela">
	<tr><th>Personagem</th><th>Level</th><th>Vocação</th><th>Vendido por</th><th>Quando</th></tr>
	<?php foreach ($vendidos as $v) { ?>
	<tr><td><?php echo fo_h($v['name']); ?></td><td><?php echo (int)$v['level']; ?></td><td><?php echo fo_h($VOC[(int)$v['vocation']] ?? '-'); ?></td>
		<td><?php echo (int)$v['lance']; ?> FOC</td><td><?php echo date('d/m/Y', (int)$v['fim']); ?></td></tr>
	<?php } ?>
</table>
<?php } ?>
