<?php
// FolgaOt: pagina "Confirmar conta" (menu Conta) - reenvia o e-mail com o link de confirmacao
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Confirmar conta';
require_once __DIR__ . '/../funcoes.php';

echo '<div class="fo-hero"><h1>Confirmar conta</h1><p>Confirme o seu e-mail para receber a chave de recuperação da conta (32 letras e números).</p></div>';

if (!$logged) {
	echo '<div class="fo-aviso">Entre na sua conta (no quadro "Minha conta") para receber o e-mail de confirmação.</div>';
	return;
}
if ((int)$account_logged->getCustomField('email_verified') === 1) {
	echo '<div class="fo-aviso">Sua conta já está confirmada. A chave de recuperação foi enviada para o seu e-mail quando você confirmou.</div>';
	return;
}
if (!setting('core.mail_enabled')) {
	echo '<div class="fo-aviso">O envio de e-mails está desligado no momento. Tente mais tarde ou fale com a equipe.</div>';
	return;
}
$email = htmlspecialchars($account_logged->getEMail());
if (isset($_POST['enviar'])) {
	csrfProtect();
	if (folgaotEnviarConfirmacao($account_logged)) {
		success('Enviamos o link de confirmação para <b>' . $email . '</b>. Abra o e-mail e clique no link (olhe também a caixa de spam).');
	} else {
		error('Não foi possível enviar o e-mail agora. Tente mais tarde ou fale com a equipe.');
	}
	return;
}
echo '<form method="post" style="text-align:center">' . csrf(true) .
	'<p>Vamos mandar o link de confirmação para <b>' . $email . '</b>.</p>' .
	'<button type="submit" name="enviar" value="1" class="fo-botao fo-botao-dourado">Enviar e-mail de confirmação</button></form>';
