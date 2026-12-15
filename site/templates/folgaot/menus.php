<?php
// Menus padrao do tema (o admin do MyAAC pode mudar depois em Menus)
return [
	MENU_CATEGORY_NEWS => [
		'Notícias' => 'news',
		'Arquivo de notícias' => 'news/archive',
		'Mudanças' => 'change-log',
	],
	7 => [
		'Sistemas do FolgaOt' => 'sistemas',
		'VIP e Store' => 'vip',
		'Bosses' => 'bosses',
		'Eventos' => 'eventos',
		'Comandos' => 'comandos',
	],
	MENU_CATEGORY_ACCOUNT => [
		'Minha conta' => 'account/manage',
		'Suporte' => 'suporte',
		'Criar conta' => 'account/create',
		'Confirmar conta' => 'confirmar',
		'Perdi minha conta' => 'account/lost',
		'Regras' => 'regras',
		'Baixar cliente' => 'baixar',
	],
	MENU_CATEGORY_COMMUNITY => [
		'Personagens' => 'characters',
		'Quem está online' => 'online',
		'Ranking' => 'highscores',
		'Rankings do FolgaOt' => 'rankings',
		'Últimas mortes' => 'last-kills',
		'Casas' => 'houses',
		'Leilão de casas' => 'leilao',
		'Bazar de personagens' => 'bazar',
		'Mercado' => 'mercado',
		'Guilds' => 'guilds',
		'Guerras de guild' => 'guerras',
		'Equipe' => 'team',
	],
	MENU_CATEGORY_LIBRARY => [
		'Monstros e loot' => 'bestiario',
		'Itens' => 'itens',
		'Magias' => 'magias',
		'Informações do servidor' => 'ots-info',
		'Estágios de experiência' => 'exp-stages',
		'Tabela de experiência' => 'exp-table',
		'Perguntas frequentes' => 'faq',
	],
];
