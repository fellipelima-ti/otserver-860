<?php
// FolgaOt: quando o jogador confirma o e-mail, a conta ganha uma chave de recuperacao de 32 caracteres
// (letras maiusculas, minusculas e numeros). Ela vale na pagina "Perdi minha conta" e e enviada por e-mail.
defined('MYAAC') or die('Direct access not allowed!');

if (!isset($account) || !$account->isLoaded()) {
	return;
}

$chaveAtual = (string)$account->getCustomField('key');
if (strlen($chaveAtual) === 32) {
	return; // ja tem a chave do FolgaOt
}

$letras = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789'; // sem 0/O, 1/l/I (nao confundir)
$chave = '';
for ($i = 0; $i < 32; $i++) {
	$chave .= $letras[random_int(0, strlen($letras) - 1)];
}
$account->setCustomField('key', $chave);
$account->logAction('Chave de recuperacao gerada ao confirmar o e-mail.');

$enviado = false;
if (setting('core.mail_enabled')) {
	$corpo = $twig->render('mail.folgaot.chave.html.twig', [
		'chave' => $chave,
		'conta' => $account->getName(),
	]);
	$enviado = _mail($account->getEMail(), $config['lua']['serverName'] . ' - Sua chave de recuperacao', $corpo);
}

success('<b>Sua chave de recuperacao:</b><br/><span style="font-size:20px;letter-spacing:1px;font-family:monospace">' . $chave . '</span><br/>'
	. 'Guarde em um lugar seguro. Com ela voce recupera a conta na pagina <a href="' . getLink('account/lost') . '">Perdi minha conta</a>, mesmo sem acesso ao e-mail.'
	. ($enviado ? '<br/><small>Tambem enviamos a chave para <b>' . htmlspecialchars($account->getEMail()) . '</b>.</small>' : ''));
