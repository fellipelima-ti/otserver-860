<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Baixar cliente';
$ip = htmlspecialchars($config['lua']['ip'] ?? '127.0.0.1');
?>
<div class="fo-hero"><h1>Baixar cliente</h1><p>Para jogar voce precisa do cliente Tibia 8.60. O recomendado e o OTClient FolgaOt.</p></div>

<div class="fo-cards">
	<div class="fo-card fo-card-dourado">
		<h3>OTClient FolgaOt (recomendado)</h3>
		<p>Graficos melhores, montarias, efeitos das magias exclusivas e a janela Store.</p>
		<p>Peca o pacote do cliente para a equipe, ou monte com o script <code>cliente/montar-cliente.sh</code> do servidor.</p>
	</div>
	<div class="fo-card">
		<h3>Tibia 8.60 original</h3>
		<p>Tambem funciona, mas sem montarias, sem os efeitos novos e sem a janela Store (use <code>!store</code>).</p>
		<p>Use um IP changer com o IP abaixo.</p>
	</div>
</div>

<table class="fo-tabela">
	<tr><th>Dado</th><th>Valor</th></tr>
	<tr><td>IP</td><td><code><?php echo $ip; ?></code></td></tr>
	<tr><td>Porta</td><td><code>7171</code></td></tr>
	<tr><td>Versao</td><td><code>8.60</code></td></tr>
</table>
