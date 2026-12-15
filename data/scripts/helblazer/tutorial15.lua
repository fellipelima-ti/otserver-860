--[[
	FolgaOt - tutorial do cliente com graficos do Tibia 15 (barra de acoes, magias, viagem, loot e sistemas)
	  !tutorial        abre a pagina em que o jogador parou (ou a 1)
	  !tutorial <n>    abre a pagina n;  !tutorial proximo / anterior
	Ao ler a ultima pagina pela primeira vez o jogador ganha um premio pequeno (TUTORIAL15.premio).
	No primeiro login aparece o aviso para abrir o tutorial (depois do guia do !guia).
]]

TUTORIAL15 = {
	storagePagina = 47090,  -- ultima pagina lida
	storagePremio = 47091,  -- 1 = ja ganhou o premio
	premio = {gold = 20000, pocoes = 50},
}

local PAGINAS = {
	{"Barra de acoes",
		"A barra de acoes fica embaixo da tela do jogo, como no Tibia atual.",
		"",
		"  - Barra 1: teclas F1 a F12 e Shift+F1 a Shift+F12.",
		"  - Barra 2: Ctrl+F1 a Ctrl+F12.",
		"  - Funciona com o chat ligado ou desligado.",
		"",
		"Para por algo num espaco: clique com o botao direito nele e escolha magia, item (pocao, runa,",
		"comida) ou texto. Tambem da para arrastar um item da mochila para a barra.",
		"",
		"Ligar/desligar barras: Opcoes > Interface. Voltar as teclas ao padrao: Opcoes > Hotkeys."},
	{"Magias",
		"As magias sao as do Tibia atual (2025) para as 4 vocacoes.",
		"",
		"  - Cada magia tem a sua recarga e a do grupo (ataque, cura, suporte...). A barra mostra o tempo",
		"    que falta em cima do icone.",
		"  - Aqui a recarga e mais rapida que no Tibia e o personagem anda mais rapido.",
		"  - A lista de magias de cada vocacao, com level e mana, esta na pagina Magias do site.",
		"  - Magias exclusivas do FolgaOt liberam no level 450.",
		"",
		"Dica: ponha a cura em F1/F2 e os ataques em F3 em diante."},
	{"Andar e viajar",
		"  - Ande com as setas ou WASD (com o chat desligado) ou clicando no mapa.",
		"  - Ctrl+setas: vira o personagem sem andar.",
		"  - Marinheiro Folga: no porto e no templo das cidades. Diga 'hi' e o nome da cidade.",
		"  - !tp: teleporte para as hunts. So dentro de protection zone e sem battle; o gold sai da mochila.",
		"  - O Guia de hunts do site mostra level, monstros, loot e lucro por hora de cada hunt.",
		"  - Montaria: Ctrl+R (com VIP)."},
	{"Loot e itens",
		"  - Os corpos somem em cerca de 3,5 minutos: pegue o loot logo.",
		"  - Autoloot: !autoloot add <item> e o item vai direto para a mochila. !autoloot gold manda o gold para o banco.",
		"  - LootFOC (Store): pega o loot de todos os corpos em volta.",
		"  - Olhe um item (Shift + clique) para ver atributos, raridade e refino.",
		"  - Mercado: !mercado no depot, para comprar e vender com outros jogadores."},
	{"Hunts e sistemas",
		"  - Prey (botao Prey): bonus de dano, defesa, experiencia ou loot contra um monstro.",
		"  - Tarefas de caca (aba Tarefas do Prey) e !task: pontos e premios.",
		"  - Bestiario e Charms: !bestiario. Bosstiary: bosses mortos dao pontos e bonus.",
		"  - Criatura e boss do dia: !boosted.",
		"  - Analisador de hunt: experiencia e lucro por hora.",
		"  - Assistente (Ctrl+J): cura, magias, alvo e cavebot, sem bot.",
		"  - Cyclopedia (botao Cyclopedia ou Ctrl+Shift+C): seu personagem, conquistas, mortes e recordes.",
		"  - Proficiencia de arma: cada arma evolui com as mortes e libera vantagens. Veja !proficiencia."},
	{"Todo dia",
		"  - !diario: recompensa diaria. Dias seguidos dao mais e liberam bonus na protection zone",
		"    (vida, mana, stamina e soul). Veja !diario info.",
		"  - !missao: missao do dia.",
		"  - !passe: passe de temporada do mes.",
		"  - !eventos e !agenda: eventos da semana, invasoes e Lua Vermelha.",
		"  - !sazonal: Halloween, Natal, Pascoa e Orcsoberfest (drops e hordas nas cidades).",
		"",
		"Quest log: botao Quests no cliente. Conquistas: !conquistas."},
	{"Pronto!",
		"Voce terminou o tutorial.",
		"",
		"Mais ajuda: !guia (resumo), !comandos (todos os comandos) e o botao Suporte do cliente.",
		"",
		"Boa caca!"},
}

local function abrir(player, n)
	n = math.max(1, math.min(#PAGINAS, n))
	local p = PAGINAS[n]
	local linhas = {string.format("Tutorial %d/%d - %s", n, #PAGINAS, p[1]), ""}
	for i = 2, #p do
		linhas[#linhas + 1] = p[i]
	end
	linhas[#linhas + 1] = ""
	if n < #PAGINAS then
		linhas[#linhas + 1] = string.format("Proxima pagina: !tutorial proximo (ou !tutorial %d).", n + 1)
	end
	player:showTextDialog(1950, table.concat(linhas, "\n"))
	player:setStorageValue(TUTORIAL15.storagePagina, n)

	if n == #PAGINAS and player:getStorageValue(TUTORIAL15.storagePremio) ~= 1 then
		player:setStorageValue(TUTORIAL15.storagePremio, 1)
		local pr = TUTORIAL15.premio
		local texto = player:helblazerRecompensa(0, pr.gold, nil, pr.pocoes)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Tutorial] Concluido! Premio: " .. texto .. ".")
		player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
		if folgaotDarConquista then folgaotDarConquista(player, 516) end
	end
end

local cmd = TalkAction("!tutorial")
function cmd.onSay(player, words, param)
	param = (param or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
	local atual = math.max(0, player:getStorageValue(TUTORIAL15.storagePagina))
	local n
	if param == "proximo" or param == "próximo" or param == "+" then
		n = atual + 1
	elseif param == "anterior" or param == "-" then
		n = atual - 1
	else
		n = tonumber(param) or math.max(1, atual)
	end
	abrir(player, n)
	return false
end
cmd:separator(" ")
cmd:register()

local login = CreatureEvent("FolgaOtTutorial15Login")
function login.onLogin(player)
	if player:getStorageValue(TUTORIAL15.storagePremio) ~= 1 then
		addEvent(function(cid)
			local p = Player(cid)
			if p then
				p:sendTextMessage(MESSAGE_INFO_DESCR, string.format(
					"[Tutorial] Aprenda a barra de acoes, as magias e os sistemas do FolgaOt: digite !tutorial (premio de %d gold no fim).",
					TUTORIAL15.premio.gold))
			end
		end, 8000, player:getId())
	end
	return true
end
login:register()
