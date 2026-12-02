<?php
// FolgaOt: e-mail com o link de confirmacao da conta
defined('MYAAC') or die('Direct access not allowed!');

use MyAAC\Models\AccountEmailVerify;

// cria (ou reaproveita) o link de confirmacao e manda para o e-mail da conta; devolve true se enviou
function folgaotEnviarConfirmacao($account)
{
	global $twig, $config;
	$ok = AccountEmailVerify::where('account_id', $account->getId())->where('sent_at', '>', time() - 30 * 24 * 60 * 60)->first();
	if ($ok) {
		$hash = $ok->hash;
		$ok->sent_at = time();
		$ok->save();
	} else {
		$hash = md5(generateRandomString(16, true, true) . $account->getId() . microtime());
		AccountEmailVerify::create(['account_id' => $account->getId(), 'hash' => $hash, 'sent_at' => time()]);
	}
	$link = getLink('account/confirm-email/' . $hash);
	$corpo = $twig->render('mail.account.verify.html.twig', [
		'account' => $account->getName(),
		'verify_url' => generateLink($link, $link, true),
	]);
	return _mail($account->getEMail(), $config['lua']['serverName'] . ' - Confirme sua conta', $corpo);
}
