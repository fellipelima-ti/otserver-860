<?php
// FolgaOt: pagina "Confirmar conta" (menu Conta) - reenvia o e-mail com o link de confirmacao
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Confirmar conta';
require_once __DIR__ . '/../funcoes.php';

echo '<div class="fo-hero"><h1>Confirmar conta</h1><p>Confirme o seu e-mail para receber a chave de recuperacao da conta (32 letras e numeros).</p></div>';

if (!$logged) {
	echo '<div class="fo-aviso">Entre na sua conta (no quadro "Minha conta") para receber o e-mail de confirmacao.</div>';
	return;
}
if ((int)$account_logged->getCustomField('email_verified') === 1) {
	echo '<div class="fo-aviso">Sua conta ja esta confirmada. A chave de recuperacao foi enviada para o seu e-mail quando voce confirmou.</div>';
	return;
}
if (!setting('core.mail_enabled')) {
	echo '<div class="fo-aviso">O envio de e-mails esta desligado no momento. Tente mais tarde ou fale com a equipe.</div>';
	return;
}
$email = htmlspecialchars($account_logged->getEMail());
if (isset($_POST['enviar'])) {
	csrfProtect();
	if (folgaotEnviarConfirmacao($account_logged)) {
		success('Enviamos o link de confirmacao para <b>' . $email . '</b>. Abra o e-mail e clique no link (olhe tambem a caixa de spam).');
	} else {
		error('Nao foi possivel enviar o e-mail agora. Tente mais tarde ou fale com a equipe.');
	}
	return;
}
echo '<form method="post" style="text-align:center">' . csrf(true) .
	'<p>Vamos mandar o link de confirmacao para <b>' . $email . '</b>.</p>' .
	'<button type="submit" name="enviar" value="1" class="fo-botao fo-botao-dourado">Enviar e-mail de confirmacao</button></form>';
