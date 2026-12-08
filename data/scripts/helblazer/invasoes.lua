--[[
	FolgaOt - Invasoes nas cidades

	De tempos em tempos (entre 2 e 4 horas, sorteado) uma horda invade uma cidade: aviso para o servidor todo,
	3 ondas de monstros em volta do templo (fora da protection zone) e, no fim, o chefe da invasao.
	Quem ajudar a matar o chefe ganha FOC (FolgaCoins), dividido por quem causou dano. Monstros que sobrarem
	somem 30 minutos depois do inicio. So acontece com jogadores online.
	GM: /invasao [cidade] comeca uma agora (sem cidade = sorteada); /invasao parar acaba a atual.
	!invasao mostra se tem invasao acontecendo.
]]

INVASOES = {
	intervaloMin = 180, intervaloMax = 360, -- minutos entre invasoes surpresa (as da agenda ficam em agenda_eventos.lua)
	jogadoresMin = 1,                       -- precisa de pelo menos isso de jogadores online
	duracao = 30,                           -- minutos ate os monstros que sobraram sumirem
	focChefe = 10,                          -- FOC dividido entre quem bateu no chefe (minimo 1 para cada)
	cidades = {"Thais", "Venore", "Carlin", "Ab'Dendriel", "Edron", "Darashia", "Ankrahmun", "Port Hope",
		"Liberty Bay", "Svargrond", "Yalahar", "Kazordoon"},
	hordas = {
		{nome = "Horda de Orcs", ondas = {{"Orc Warrior", 8}, {"Orc Berserker", 6}, {"Orc Leader", 4}}, chefe = "Orc Warlord"},
		{nome = "Minotauros", ondas = {{"Minotaur", 8}, {"Minotaur Archer", 6}, {"Minotaur Guard", 5}}, chefe = "Minotaur Mage"},
		{nome = "Piratas", ondas = {{"Pirate Marauder", 7}, {"Pirate Cutthroat", 6}, {"Pirate Buccaneer", 5}}, chefe = "Brutus Bloodbeard"},
		{nome = "Barbaros", ondas = {{"Barbarian Skullhunter", 7}, {"Barbarian Bloodwalker", 6}, {"Barbarian Brutetamer", 5}}, chefe = "Barbarian Headsplitter"},
		{nome = "Ciclopes", ondas = {{"Cyclops", 8}, {"Cyclops Drone", 6}, {"Cyclops Smith", 5}}, chefe = "Behemoth"},
		{nome = "Mortos-vivos", ondas = {{"Ghoul", 8}, {"Vampire", 6}, {"Necromancer", 5}}, chefe = "The Count"},
		{nome = "Dragoes", ondas = {{"Dragon", 6}, {"Dragon", 6}, {"Dragon Lord", 4}}, chefe = "Demodras"},
		{nome = "Gelo Eterno", ondas = {{"Yeti", 6}, {"Ice Golem", 6}, {"Frost Giant", 6}}, chefe = "Undead Dragon"},
		{nome = "Legiao Infernal", ondas = {{"Fire Devil", 8}, {"Hellhound", 4}, {"Demon", 3}}, chefe = "Juggernaut"},
	},
}

local CFG = INVASOES
local atual = nil       -- {horda, cidade, centro, monstros = {cid}, chefe = cid, fim = os.time}
local proxima = 0

local function anunciar(texto)
	Game.broadcastMessage("[Invasao] " .. texto, MESSAGE_STATUS_WARNING)
end

local function templo(nomeCidade)
	for _, t in ipairs(Game.getTowns()) do
		if t:getName():lower() == nomeCidade:lower() then
			return t:getTemplePosition()
		end
	end
	return nil
end

-- piso livre fora da protection zone, de casas e de escadas
local function livre(p)
	local tile = Tile(p)
	if not tile or not tile:getGround() or tile:getCreatureCount() > 0 then
		return false
	end
	return not (tile:hasFlag(TILESTATE_PROTECTIONZONE) or tile:hasFlag(TILESTATE_HOUSE) or tile:hasFlag(TILESTATE_BLOCKSOLID)
		or tile:hasFlag(TILESTATE_FLOORCHANGE) or tile:hasFlag(TILESTATE_TELEPORT) or tile:hasFlag(TILESTATE_BLOCKPATH))
end

local function lugares(centro, quantos)
	local achados, tentativas = {}, 0
	while #achados < quantos and tentativas < quantos * 60 do
		tentativas = tentativas + 1
		local ang = math.random() * 2 * math.pi
		local raio = math.random(8, 22)
		local p = Position(centro.x + math.floor(math.cos(ang) * raio), centro.y + math.floor(math.sin(ang) * raio), centro.z)
		if livre(p) then
			achados[#achados + 1] = p
		end
	end
	return achados
end

local function criar(nome, pos)
	local m = Game.createMonster(nome, pos, false, true)
	if m then
		pos:sendMagicEffect(CONST_ME_TELEPORT)
		atual.monstros[#atual.monstros + 1] = m:getId()
	end
	return m
end

local function limpar()
	if not atual then
		return
	end
	for _, cid in ipairs(atual.monstros) do
		local m = Monster(cid)
		if m then
			m:getPosition():sendMagicEffect(CONST_ME_POFF)
			m:remove()
		end
	end
	for _, ev in ipairs(atual.eventos or {}) do
		stopEvent(ev)
	end
	atual = nil
end

local function onda(n)
	if not atual then
		return
	end
	local h = atual.horda
	if n <= #h.ondas then
		local nome, qtd = h.ondas[n][1], h.ondas[n][2]
		local ps = lugares(atual.centro, qtd)
		for _, p in ipairs(ps) do
			criar(nome, p)
		end
		anunciar(string.format("Onda %d de %d: %d %s em %s!", n, #h.ondas, #ps, nome, atual.cidade))
		atual.eventos[#atual.eventos + 1] = addEvent(onda, 3 * 60 * 1000, n + 1)
	else
		local ps = lugares(atual.centro, 1)
		local chefe = ps[1] and criar(h.chefe, ps[1])
		if chefe then
			chefe:registerEvent("FolgaOtInvasaoChefe")
			atual.chefe = chefe:getId()
			anunciar(string.format("O chefe da invasao, %s, apareceu em %s! Quem ajudar a derrota-lo ganha FOC.", h.chefe, atual.cidade))
		end
	end
end

local function comecar(nomeCidade)
	if atual then
		return false, "Ja tem uma invasao acontecendo."
	end
	nomeCidade = nomeCidade or CFG.cidades[math.random(#CFG.cidades)]
	local centro = templo(nomeCidade)
	if not centro then
		return false, "Cidade nao encontrada: " .. nomeCidade
	end
	local disponiveis = {}
	for _, h in ipairs(CFG.hordas) do
		if MonsterType(h.chefe) then
			disponiveis[#disponiveis + 1] = h
		end
	end
	local h = disponiveis[math.random(#disponiveis)]
	atual = {horda = h, cidade = nomeCidade, centro = centro, monstros = {}, eventos = {}, inicio = os.time()}
	anunciar(string.format("%s esta atacando %s! Defendam a cidade: a primeira onda chega em 1 minuto.", h.nome, nomeCidade))
	if folgaotAvisoDiscord then
		folgaotAvisoDiscord(string.format(":crossed_swords: **Invasao!** %s esta atacando **%s**. Entre no jogo e defenda a cidade: o chefe da FolgaCoins.", h.nome, nomeCidade))
	end
	atual.eventos[#atual.eventos + 1] = addEvent(onda, 60 * 1000, 1)
	atual.eventos[#atual.eventos + 1] = addEvent(function()
		if atual then
			anunciar(string.format("A invasao em %s acabou. Os monstros que sobraram fugiram.", atual.cidade))
			limpar()
		end
	end, CFG.duracao * 60 * 1000)
	return true, string.format("Invasao comecou: %s em %s.", h.nome, nomeCidade)
end

-- usado pela agenda de eventos (data/scripts/helblazer/agenda_eventos.lua)
function folgaotComecarInvasao(cidade)
	return comecar(cidade)
end

-- chefe morreu: FOC para quem causou dano
local chefe = CreatureEvent("FolgaOtInvasaoChefe")
function chefe.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	if not atual then
		return true
	end
	local quem = {}
	for cid, _ in pairs(creature:getDamageMap()) do
		local p = Player(cid)
		if p then
			quem[#quem + 1] = p
		end
	end
	local cada = #quem > 0 and math.max(1, math.floor(CFG.focChefe / #quem)) or 0
	for _, p in ipairs(quem) do
		Loja.addCoins(p:getAccountId(), cada)
		if folgaotDarConquista then folgaotDarConquista(p, 510) end
		if folgaotPassePontos then folgaotPassePontos(p, PASSE.pontos.invasao, "invasao") end
		p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Invasao] Voce ajudou a derrotar o %s e ganhou %d FOC!", creature:getName(), cada))
	end
	anunciar(string.format("%s foi derrotado! %s esta salva. Obrigado, herois (%d jogadores ganharam FOC).", creature:getName(), atual.cidade, #quem))
	if folgaotAvisoDiscord then
		local nomes = {}
		for _, p in ipairs(quem) do nomes[#nomes + 1] = p:getName() end
		folgaotAvisoDiscord(string.format(":shield: **%s esta salva!** %s foi derrotado por: %s.", atual.cidade, creature:getName(), #nomes > 0 and table.concat(nomes, ", ") or "ninguem"))
	end
	atual.chefe = nil
	return true
end
chefe:register()

-- agenda: sorteia a proxima invasao
local agenda = GlobalEvent("FolgaOtInvasoes")
function agenda.onThink(interval)
	local agora = os.time()
	if proxima == 0 then
		proxima = agora + math.random(CFG.intervaloMin, CFG.intervaloMax) * 60
	elseif agora >= proxima and not atual then
		proxima = agora + math.random(CFG.intervaloMin, CFG.intervaloMax) * 60
		if #Game.getPlayers() >= CFG.jogadoresMin then
			comecar()
		end
	end
	return true
end
agenda:interval(60000)
agenda:register()

local gm = TalkAction("/invasao")
function gm.onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end
	param = param:gsub("^%s+", ""):gsub("%s+$", "")
	if param:lower() == "parar" then
		if atual then
			anunciar("A invasao em " .. atual.cidade .. " foi encerrada.")
			limpar()
		end
		return false
	end
	local ok, msg = comecar(param ~= "" and param or nil)
	player:sendTextMessage(MESSAGE_INFO_DESCR, msg)
	return false
end
gm:separator(" ")
gm:register()

local info = TalkAction("!invasao")
function info.onSay(player, words, param)
	if atual then
		player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Invasao] %s esta atacando %s agora!", atual.horda.nome, atual.cidade))
	else
		local falta = math.max(0, proxima - os.time())
		player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Invasao] Nenhuma invasao agora. A proxima pode chegar em ate %d minutos, em qualquer cidade.", math.ceil(falta / 60)))
	end
	return false
end
info:register()
