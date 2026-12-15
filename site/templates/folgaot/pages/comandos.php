<?php
defined('MYAAC') or die('Direct access not allowed!');
$title = 'Comandos';
$grupos = [
	'Básico' => [
		['!diario', 'pega a recompensa diária'],
		['!diario info', 'sequência da recompensa diária, prêmio de cada dia e bônus da área de descanso'],
		['!task', 'tasks de caça com recompensa'],
		['!boosted', 'criatura do dia (+50% exp e loot em dobro)'],
		['!bosses', 'bosses, salas livres e o seu tempo de espera'],
	],
	'Loot (só VIP)' => [
		['!autoloot add <item>', 'põe um item na sua lista de autoloot'],
		['!autoloot remove <item>', 'tira um item da lista'],
		['!autoloot gold', 'liga/desliga o gold direto para o banco'],
		['!autoloot', 'mostra a lista'],
	],
	'FolgaCoins' => [
		['!store', 'o que se compra com FOC (no OTClient: botão Store)'],
		['!store comprar lootfoc', 'compra a LootFOC (450 FOC)'],
		['!bestiario', 'seu bestiario (ou !bestiario <monstro>); !charms e !charm para os charms'],
		['!prey', 'seus espaços de prey: bônus de dano, defesa, XP ou loot contra um monstro (no OTClient: botão Prey)'],
		['!ticket', 'abre um chamado de suporte com a staff (ou use o botão Suporte do cliente / a página Suporte do site); !tickets mostra os seus'],
		['!embrulhar', 'guarda de novo no kit um móvel da Store montado na sua casa (olhe para o móvel)'],
		['!nome', 'troca o nome do personagem (depois de comprar a Troca de nome na Store)'],
		['!lenda', 'o seu progresso na quest A Lenda de Rhyves (cidade VIP)'],
		['!quests', 'os baús de quest que você já abriu (Annihilator, Demon Helmet, Banshee, Pits of Inferno...)'],
		['!hazard', 'seu nível de hazard nos Jardins Primais (ou !hazard <nível> para escolher)'],
		['!forja', 'encanta a arma com um elemento na forja da cidade VIP (ou use a forja com o OTClient FolgaOt)'],
		['!imbuir', 'imbuements no santuario da cidade VIP (ou use o santuario com o OTClient FolgaOt)'],
		['!eventos', 'mostra os eventos da semana (XP, loot e skills em dobro)'],
		['!invasao', 'mostra se tem invasao acontecendo'],
		['!mercado', 'abre o Mercado (no depot): compre e venda itens com outros jogadores'],
		['!torneio entrar', 'inscreve no torneio semanal da arena (sábado 20:00); !torneio mostra a situação'],
		['!duelo <nome>', 'desafia um jogador para um duelo na arena (ninguém perde nada); !duelo aceitar / recusar'],
		['!missao', 'a missão do dia (experiência, gold e coringa de prey); !missao coletar / trocar'],
		['!conquistas', 'suas conquistas e pontos'],
		['!agenda', 'próximos eventos (invasões e Lua Vermelha)'],
		['!guild', 'nível da guild; !guild banco mostra o cofre da guild, !guild depositar 100k e !guild sacar 100k (líder e vice-líderes)'],
		['!castelo', 'dono do castelo e próxima guerra (domingo 19:00); !castelo entrar / !castelo sair durante a guerra'],
		['!poi', 'seu progresso na The Pits of Inferno: tronos, alavancas e qual dos Ruthless Seven está acordado'],
		['!bounty', 'mais procurados; !bounty nome, valor põe a cabeça de alguém a prêmio (mínimo 50.000 gold, taxa de 10%)'],
		['!passe', 'passe de temporada do mês: 30 níveis com recompensas grátis e VIP; !passe coletar'],
		['!refinar', 'refina o equipamento de +1 até +10 (só em protection zone, paga em gold); !refinar arma, escudo, elmo, armadura, calca ou bota; acrescente "protegido" para usar a pedra de proteção'],
		['!transferir', 'passa o refino e a raridade de um item velho da mochila para o novo equipado (!transferir armadura etc.; gasta 1 pergaminho)'],
		['!bless', 'mostra as suas bênçãos e onde comprar: cada uma no NPC dela; as 5 de uma vez só no Henricus (Thais), para quem terminou The Inquisition; !bless twist compra a Twist of Fate'],
		['!guia', 'guia do jogador novo'],
		['!bosses semana', 'ranking semanal de bosses: o Boosted Boss e o Boss do dia valem 3 pontos; os 3 primeiros ganham FolgaCoins na segunda'],
		['!proficiencia', 'proficiência da arma na mão: 7 níveis, em cada um você escolhe uma vantagem (!proficiencia escolher <nível> <1/2>, trocar, lista)'],
		['!cyclopedia', 'Cyclopedia do personagem: status, skills, conquistas, mortes e recordes (no cliente: botão Cyclopedia ou Ctrl+Shift+C)'],
		['!tutorial', 'tutorial do cliente: barra de ações, magias, viagem, loot e sistemas (prêmio no fim)'],
		['!sazonal', 'evento sazonal atual (Halloween, Natal, Páscoa, Orcsoberfest) e o próximo'],
		['!vip', 'seu VIP, as vantagens e os pacotes'],
		['!vip comprar 30', 'compra 30 dias de VIP (ou 90)'],
	],
	'Montarias' => [
		['!montarias', 'suas montarias'],
		['!montarias loja', 'montarias à venda'],
		['!montaria comprar <nome>', 'compra uma montaria com FOC'],
		['!montar', 'monta/desmonta (só com VIP; ou Ctrl+R no OTClient)'],
	],
];
?>
<div class="fo-hero"><h1>Comandos</h1><p>Digite no chat do jogo.</p></div>
<?php foreach ($grupos as $nome => $lista) { ?>
<h2><?php echo $nome; ?></h2>
<table class="fo-tabela">
	<tr><th style="width:40%">Comando</th><th>O que faz</th></tr>
	<?php foreach ($lista as $c) { ?>
	<tr><td><code><?php echo htmlspecialchars($c[0]); ?></code></td><td><?php echo htmlspecialchars($c[1]); ?></td></tr>
	<?php } ?>
</table>
<?php } ?>
