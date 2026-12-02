<?php
// Menus padrao do tema (o admin do MyAAC pode mudar depois em Menus)
return [
	MENU_CATEGORY_NEWS => [
		'Noticias' => 'news',
		'Arquivo de noticias' => 'news/archive',
		'Mudancas' => 'change-log',
	],
	7 => [
		'Sistemas do FolgaOt' => 'sistemas',
		'VIP e Store' => 'vip',
		'Bosses' => 'bosses',
		'Comandos' => 'comandos',
	],
	MENU_CATEGORY_ACCOUNT => [
		'Minha conta' => 'account/manage',
		'Criar conta' => 'account/create',
		'Confirmar conta' => 'confirmar',
		'Perdi minha conta' => 'account/lost',
		'Regras' => 'regras',
		'Baixar cliente' => 'baixar',
	],
	MENU_CATEGORY_COMMUNITY => [
		'Personagens' => 'characters',
		'Quem esta online' => 'online',
		'Ranking' => 'highscores',
		'Ultimas mortes' => 'last-kills',
		'Casas' => 'houses',
		'Guilds' => 'guilds',
		'Equipe' => 'team',
	],
	MENU_CATEGORY_LIBRARY => [
		'Monstros e loot' => 'bestiario',
		'Magias' => 'spells',
		'Informacoes do servidor' => 'ots-info',
		'Estagios de experiencia' => 'exp-stages',
		'Tabela de experiencia' => 'exp-table',
		'Perguntas frequentes' => 'faq',
	],
];
