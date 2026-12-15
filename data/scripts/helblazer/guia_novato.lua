--[[
	FolgaOt - guia do jogador novo
	  - primeiro login: janela com o essencial (viagens, hunts, Assistente, Prey/Tarefas, comandos e VIP);
	  - !guia: abre a janela de novo;
	  - dicas ao subir de level (8, 20, 50, 100, 200, 300 e 450): hunts boas para o level e o que libera.
]]

local function huntsPara(level)
	local t = {}
	for _, d in ipairs(HELBLAZER_DESTINOS or {}) do
		if d.level <= level and d.level >= level * 0.4 then
			t[#t + 1] = d.nome
		end
	end
	if #t == 0 then
		for _, d in ipairs(HELBLAZER_DESTINOS or {}) do
			if d.level <= level then
				t[#t + 1] = d.nome
			end
		end
	end
	return table.concat(t, ", ")
end

local function textoGuia(player)
	return table.concat({
		"Bem-vindo ao FolgaOt, " .. player:getName() .. "!",
		"",
		"VIAJAR",
		"  - Marinheiro Folga: no porto e no templo das cidades. Diga 'hi' e o nome da cidade.",
		"  - !tp: teleporte para as hunts (so dentro de protection zone, sem battle).",
		"",
		"CACAR E EVOLUIR",
		"  - Hunts por level: " .. huntsPara(math.max(8, player:getLevel())) .. " (veja todas com !tp e no Guia de hunts do site).",
		"  - Prey e Tarefas de caca: botao Prey no cliente. Mais experiencia e pontos para a loja.",
		"  - Bestiario e Charms: !bestiario. Criatura e boss do dia: !boosted.",
		"  - Recompensa diaria: !diario.",
		"  - Missao do dia: !missao (experiencia, gold e coringa; 7 dias seguidos dao FolgaCoins).",
		"",
		"AJUDA NO CLIENTE",
		"  - Assistente (Ctrl+J): cura, magias, alvo, cavebot e mais, sem precisar de bot.",
		"  - Analisador de hunt: experiencia e lucro por hora.",
		"  - Ticket de suporte: fale com a equipe pelo botao Suporte.",
		"",
		"VIP (FolgaCoins)",
		"  - +30% de experiencia (ate +50% em Rhyves e nas hunts VIP), cidade VIP Rhyves, hunts e bosses VIP,",
		"    recompensa VIP todo dia, montarias, autoloot e mais. Veja com !vip.",
		"",
		"Tutorial da barra de acoes, magias e sistemas: !tutorial.",
		"Comandos: !comandos. Abrir este guia de novo: !guia.",
		"Boa caca!",
	}, "\n")
end

local DICAS = {
	[8] = "Voce ja pode escolher a vocacao e cacar trolls e rotworms (!tp). Use o Assistente (Ctrl+J) para curar sozinho.",
	[20] = "Comece a fazer Prey e Tarefas de caca (botao Prey): rendem experiencia extra e pontos para a loja de tarefas.",
	[50] = "Bom level para quests! Veja as quests no Quest Log e !quests. Faca os Charms do bestiario (!bestiario).",
	[100] = "Os bosses de cidade e as invasoes ja valem a pena. Veja !bosses e !boosted (boss do dia rende o dobro).",
	[200] = "As hunts VIP comecam no level 200 (cidade VIP Rhyves). Imbuements e forja ficam la. Veja !vip.",
	[300] = "Magias avancadas (avatares e outras do Tibia atual) liberam no level 300. Veja a lista de magias no site.",
	[450] = "Voce liberou as magias exclusivas do FolgaOt (level 450): dano alto e areas grandes. Veja a pagina Magias no site.",
}

local avanco = CreatureEvent("FolgaOtGuiaAvanco")
function avanco.onAdvance(player, skill, oldLevel, newLevel)
	if skill ~= SKILL_LEVEL then
		return true
	end
	for nivel, dica in pairs(DICAS) do
		if oldLevel < nivel and newLevel >= nivel then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Guia] Level %d! %s", nivel, dica))
			player:sendTextMessage(MESSAGE_INFO_DESCR, "[Guia] Hunts boas para o seu level: " .. huntsPara(newLevel) .. " (!tp).")
		end
	end
	return true
end
avanco:register()

local login = CreatureEvent("FolgaOtGuiaLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtGuiaAvanco")
	if player:getLastLoginSaved() <= 0 then
		addEvent(function(cid)
			local p = Player(cid)
			if p then
				p:showTextDialog(1950, textoGuia(p)) -- livro
			end
		end, 4000, player:getId())
	end
	return true
end
login:register()

local cmd = TalkAction("!guia")
function cmd.onSay(player, words, param)
	player:showTextDialog(1950, textoGuia(player))
	return false
end
cmd:register()

-- !comandos: lista dos comandos do jogo (a mesma da pagina Comandos do site)
local COMANDOS = {
	"Comandos do FolgaOt:",
	"  !tp - teleporte para as hunts (so em protection zone)",
	"  !tarefa - tarefas de caca (ou o botao Prey, aba Tarefas)",
	"  !diario - pega a recompensa diaria",
	"  !task - tasks de caca com recompensa",
	"  !boosted - criatura do dia (+50% exp e loot em dobro)",
	"  !bosses - bosses, salas livres e o seu tempo de espera; !bosses semana - ranking semanal de bosses (premio em FOC)",
	"  !autoloot add <item> - poe um item na sua lista de autoloot",
	"  !autoloot remove <item> - tira um item da lista",
	"  !autoloot gold - liga/desliga o gold direto para o banco",
	"  !autoloot - mostra a lista",
	"  !store - o que se compra com FOC (no OTClient: botao Store)",
	"  !store comprar lootfoc - compra a LootFOC (450 FOC)",
	"  !bestiario - seu bestiario (ou !bestiario <monstro>); !charms e !charm para os charms",
	"  !prey - seus espacos de prey: bonus de dano, defesa, XP ou loot contra um monstro (no OTClient: botao Prey)",
	"  !ticket - abre um chamado de suporte com a staff (ou use o botao Suporte do cliente / a pagina Suporte do site); !tickets mostra os seus",
	"  !embrulhar - guarda de novo no kit um movel da Store montado na sua casa (olhe para o movel)",
	"  !nome - troca o nome do personagem (depois de comprar a Troca de nome na Store)",
	"  !lenda - o seu progresso na quest A Lenda de Rhyves (cidade VIP)",
	"  !quests - os baus de quest que voce ja abriu (Annihilator, Demon Helmet, Banshee, Pits of Inferno...)",
	"  !hazard - seu nivel de hazard nos Jardins Primais (ou !hazard <nivel> para escolher)",
	"  !forja - encanta a arma com um elemento na forja da cidade VIP (ou use a forja com o OTClient FolgaOt)",
	"  !imbuir - imbuements no santuario da cidade VIP (ou use o santuario com o OTClient FolgaOt)",
	"  !eventos - mostra os eventos da semana (XP, loot e skills em dobro)",
	"  !invasao - mostra se tem invasao acontecendo",
	"  !mercado - abre o Mercado (no depot): compre e venda itens com outros jogadores",
	"  !duelo <nome> - desafia um jogador para um duelo na arena (ninguem perde nada); !duelo aceitar / recusar",
	"  !missao - a missao do dia (experiencia, gold e coringa de prey); !missao coletar / trocar",
	"  !conquistas - suas conquistas e pontos",
	"  !proficiencia - proficiencia da arma na mao (niveis e vantagens); !proficiencia escolher <nivel> <1/2>, trocar, lista",
	"  !cyclopedia - Cyclopedia do personagem: status, conquistas, mortes e recordes (no cliente: botao Cyclopedia ou Ctrl+Shift+C)",
	"  !agenda - proximos eventos (invasoes e Lua Vermelha)",
	"  !guild - nivel da guild; !guild banco / depositar <valor> / sacar <valor> (lider e vices)",
	"  !castelo - dono do castelo e guerra de domingo 19:00; !castelo entrar / sair",
	"  !poi - progresso na Pits of Inferno (tronos, alavancas e chefes)",
	"  !bounty - mais procurados; !bounty nome, valor poe a cabeca de alguem a premio (minimo 50k, taxa 10%)",
	"  !passe - passe de temporada do mes (30 niveis, trilha gratis e VIP); !passe coletar",
	"  !refinar - refina o equipamento de +1 ate +10 (arma, escudo, elmo, armadura, calca, bota); !refinar arma protegido usa a pedra de protecao",
	"  !transferir <parte> - passa o refino e a raridade do item velho (mochila) para o novo equipado",
	"  !bless - suas bencaos e onde comprar (cada uma no NPC dela; todas de uma vez no Henricus, em Thais, depois da The Inquisition); !bless twist",
	"  !guia - guia do jogador novo",
	"  !tutorial - tutorial do cliente: barra de acoes, magias, viagem, loot e sistemas (premio no fim)",
	"  !sazonal - evento sazonal atual (Halloween, Natal, Pascoa, Orcsoberfest) e o proximo",
	"  !diario info - sequencia da recompensa diaria e bonus da area de descanso",
	"  (site) Guia de hunts: level, monstros, loot e experiencia/lucro por hora de cada hunt",
	"  !vip - seu VIP, as vantagens e os pacotes",
	"  !vip comprar 30 - compra 30 dias de VIP (ou 90)",
	"  !montarias - suas montarias",
	"  !montarias loja - montarias a venda",
	"  !montaria comprar <nome> - compra uma montaria com FOC",
	"  !montar - monta/desmonta (so com VIP; ou Ctrl+R no OTClient)",
}
local cmdLista = TalkAction("!comandos")
function cmdLista.onSay(player, words, param)
	player:showTextDialog(1950, table.concat(COMANDOS, "\n"))
	return false
end
cmdLista:register()
