--[[
	FolgaOt - baus de quest do Tibia atual (Annihilator, Demon Helmet, Banshee, Pits of Inferno...)

	A lista (posicao, recompensa, storage) fica em data/lib/core/helblazer_baus.lua, gerada do Canary
	por tools/gerar_baus_quest.py. Ao ligar, o servidor poe o action id em cada bau (e cria o bau se o
	nosso mapa nao tiver um no lugar). Cada personagem pega cada recompensa uma vez; baus da mesma quest
	que dividem o storage sao "escolha um". Baus com horas (Secret Library) voltam depois desse tempo.

	Tambem aqui: a alavanca do Annihilator (4 jogadores level 100+, 6 demons).

	!quests   quantos baus de quest voce ja abriu
]]

local AID_BAU = 47990
local AID_ANNI = 47991
local BAUS_CONHECIDOS = {1738, 1739, 1740, 1741, 1746, 1747, 1748, 1749, 1770, 2472, 2473, 2480, 2481, 2482, 2483}

local porPos = {}

local function chave(pos)
	return pos.x .. "," .. pos.y .. "," .. pos.z
end

local function acharBau(tile, b)
	local item = tile:getItemById(b.bau)
	if item then
		return item
	end
	for _, id in ipairs(BAUS_CONHECIDOS) do
		item = tile:getItemById(id)
		if item then
			return item
		end
	end
	for _, it in ipairs(tile:getItems() or {}) do
		if it:getType():isContainer() and not it:getType():isMovable() then
			return it
		end
	end
	return nil
end

-- baus que o mapa antigo ja tinha em dois lugares com o mesmo unique id: o TFS so liga o primeiro (o outro ficava
-- vazio). A copia vira bau daqui, com o mesmo storage do unique id (quem ja pegou num nao pega no outro).
local COPIAS_UID = {
	{pos = Position(32007, 30700, 3), bau = 1740, storage = 2187, quest = "Wand of Inferno", premio = {{2187, 1}}},
}
for _, b in ipairs(HELBLAZER_BAUS.copiasUid and {} or COPIAS_UID) do
	HELBLAZER_BAUS[#HELBLAZER_BAUS + 1] = b
end
HELBLAZER_BAUS.copiasUid = true

local iniciar = GlobalEvent("FolgaOtBausQuest")
function iniciar.onStartup()
	local ok, criados, sem = 0, 0, 0
	for i, b in ipairs(HELBLAZER_BAUS) do
		local tile = Tile(b.pos)
		if tile and tile:getGround() then
			local item = acharBau(tile, b)
			if not item then
				item = Game.createItem(b.bau, 1, b.pos)
				criados = criados + 1
			end
			if item then
				item:setActionId(AID_BAU)
				porPos[chave(b.pos)] = i
				ok = ok + 1
			end
		else
			sem = sem + 1
		end
	end
	print(string.format(">> [Quests] %d baus de quest prontos (%d criados; %d sem piso no mapa)", ok, criados, sem))
	-- portas trancadas sem chave (o mapa perdeu a fechadura) que prendiam baus de quest:
	-- viram porta fechada comum (achadas pela revisao de quests; a do Annihilator separava a sala dos demons dos baus)
	local destrancar = {
		Position(33225, 31659, 13), -- The Annihilator
		Position(32067, 31896, 3), Position(32600, 31926, 6), -- baus de chave
		Position(32605, 31754, 9), -- Power Ring
		Position(32307, 32179, 5), -- Secret Service
	}
	local paraFechada = {}
	for _, id in ipairs(lockedDoors) do
		if table.contains(closedDoors, id + 1) then
			paraFechada[id] = id + 1
		end
	end
	for _, pos in ipairs(destrancar) do
		local t = Tile(pos)
		for _, it in ipairs(t and t:getItems() or {}) do
			if paraFechada[it:getId()] and it:getActionId() == 0 then
				it:transform(paraFechada[it:getId()])
			end
		end
	end

	-- alavanca do Annihilator
	local tile = Tile(ANNIHILATOR.alavanca)
	local alavanca = tile and (tile:getItemById(1945) or tile:getItemById(1946))
	if alavanca then
		alavanca:setActionId(AID_ANNI)
	end
	return true
end
iniciar:register()

local function nomeItem(id, qtd)
	local t = ItemType(id)
	if qtd > 1 then
		return qtd .. " " .. t:getPluralName()
	end
	return (t:getArticle() ~= "" and (t:getArticle() .. " ") or "") .. t:getName()
end

local bau = Action()
function bau.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local i = porPos[chave(item:getPosition())]
	local b = i and HELBLAZER_BAUS[i]
	if not b then
		return false
	end
	local valor = player:getStorageValue(b.storage)
	if b.horas then
		if valor > os.time() then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Esta vazio. Volte em %d min.", math.ceil((valor - os.time()) / 60)))
			return true
		end
	elseif valor >= 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Esta vazio.")
		return true
	end

	local lista = {}
	for _, p in ipairs(b.premio or {}) do
		lista[#lista + 1] = p
	end
	if b.sorteio then
		lista[#lista + 1] = b.sorteio[math.random(#b.sorteio)]
	end

	local function criar(id, qtd)
		local novo = Game.createItem(id, qtd)
		if novo and b.chave and table.contains(keys or {}, id) then
			novo:setActionId(b.chave)
		end
		return novo
	end

	local entregar, texto = {}, {}
	if b.recipiente then
		local caixa = Game.createItem(b.recipiente, 1)
		if not caixa then
			return true
		end
		for _, p in ipairs(lista) do
			local novo = criar(p[1], p[2])
			if novo then
				caixa:addItemEx(novo)
			end
		end
		entregar[1] = caixa
		texto[1] = nomeItem(b.recipiente, 1)
	else
		for _, p in ipairs(lista) do
			local novo = criar(p[1], p[2])
			if novo then
				entregar[#entregar + 1] = novo
				texto[#texto + 1] = nomeItem(p[1], p[2])
			end
		end
	end

	local peso = 0
	for _, it in ipairs(entregar) do
		peso = peso + it:getWeight()
	end
	if player:getFreeCapacity() < peso then
		for _, it in ipairs(entregar) do it:remove() end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Voce encontrou %s, mas pesa %.2f oz e e pesado demais para voce.", table.concat(texto, ", "), peso / 100))
		return true
	end
	for n, it in ipairs(entregar) do
		if player:addItemEx(it) ~= RETURNVALUE_NOERROR then
			for m = n, #entregar do entregar[m]:remove() end
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Voce nao tem espaco na mochila. Libere espaco e abra de novo.")
			return true
		end
	end
	player:setStorageValue(b.storage, b.horas and (os.time() + b.horas * 3600) or 1)
	local log = HELBLAZER_QUEST_LOG and HELBLAZER_QUEST_LOG[b.quest]
	if log and player:getStorageValue(log) < 1 then
		player:setStorageValue(log, 1) -- aparece no quest log
	end
	if b.quest == "The Inquisition Quest" then
		-- como no Tibia: os addons de Demon Hunter vem com a recompensa
		player:addOutfitAddon(288, 3)
		player:addOutfitAddon(289, 3)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[The Inquisition Quest] Voce ganhou os addons de Demon Hunter.")
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[%s] Voce encontrou %s.", b.quest, table.concat(texto, ", ")))
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	return true
end
bau:aid(AID_BAU)
bau:register()

-- Annihilator
ANNIHILATOR = {
	alavanca = Position(33226, 31671, 13),
	levelMin = 100,
	jogadores = {
		{de = Position(33225, 31671, 13), para = Position(33222, 31659, 13)},
		{de = Position(33224, 31671, 13), para = Position(33221, 31659, 13)},
		{de = Position(33223, 31671, 13), para = Position(33220, 31659, 13)},
		{de = Position(33222, 31671, 13), para = Position(33219, 31659, 13)},
	},
	demons = {
		Position(33219, 31657, 13), Position(33221, 31657, 13), Position(33223, 31659, 13),
		Position(33224, 31659, 13), Position(33220, 31661, 13), Position(33222, 31661, 13),
	},
	sala = {de = Position(33218, 31656, 13), ate = Position(33224, 31662, 13)},
}

local function naSala()
	local s = ANNIHILATOR.sala
	local jogadores, monstros = {}, {}
	for x = s.de.x, s.ate.x do
		for y = s.de.y, s.ate.y do
			local tile = Tile(Position(x, y, s.de.z))
			for _, c in ipairs(tile and tile:getCreatures() or {}) do
				if c:isPlayer() then
					jogadores[#jogadores + 1] = c
				elseif c:isMonster() then
					monstros[#monstros + 1] = c
				end
			end
		end
	end
	return jogadores, monstros
end

local anni = Action()
function anni.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local A = ANNIHILATOR
	local grupo = {}
	for _, j in ipairs(A.jogadores) do
		local tile = Tile(j.de)
		local c = tile and tile:getTopCreature()
		if not c or not c:isPlayer() then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Annihilator] Sao precisos 4 jogadores, um em cada piso ao lado da alavanca.")
			return true
		end
		if c:getLevel() < A.levelMin then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Annihilator] Todos precisam de level %d.", A.levelMin))
			return true
		end
		grupo[#grupo + 1] = c
	end
	local dentro, monstros = naSala()
	if #dentro > 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Annihilator] Ja tem um time na sala dos demons.")
		return true
	end
	for _, m in ipairs(monstros) do
		m:remove()
	end
	for _, pos in ipairs(A.demons) do
		Game.createMonster("Demon", pos, false, true)
	end
	for n, c in ipairs(grupo) do
		c:teleportTo(A.jogadores[n].para)
		A.jogadores[n].para:sendMagicEffect(CONST_ME_TELEPORT)
	end
	item:transform(item:getId() == 1945 and 1946 or 1945)
	return true
end
anni:aid(AID_ANNI)
anni:register()

-- quests portadas do Canary: aparecem no quest log para quem ja comecou (selo, trono ou sala)
local COMECO = {
	["The Queen Of The Banshees"] = "Storage.Quest.U7_2.TheQueenOfTheBanshees.FirstSeal",
	["The Pits Of Inferno"] = "Storage.Quest.U7_9.ThePitsOfInferno.ShortcutHubDoor",
	["The Inquisition Quest"] = "Storage.Quest.U8_2.TheInquisitionQuest.EnterTeleport",
	["The Paradox Tower"] = "FirstParadoxAcess",
}
local login = CreatureEvent("FolgaOtQuestLogLogin")
function login.onLogin(player)
	-- quem abriu baus antes do quest log existir
	for _, b in ipairs(HELBLAZER_BAUS) do
		local log = HELBLAZER_QUEST_LOG and HELBLAZER_QUEST_LOG[b.quest]
		if log and not b.horas and player:getStorageValue(b.storage) >= 1 and player:getStorageValue(log) < 1 then
			player:setStorageValue(log, 1)
		end
	end
	for quest, chaveQS in pairs(COMECO) do
		local log = HELBLAZER_QUEST_LOG and HELBLAZER_QUEST_LOG[quest]
		local st = QS and QS[chaveQS]
		if log and st and player:getStorageValue(log) < 1 and player:getStorageValue(st) >= 0 and (player:getStorageValue(st) >= 1 or quest == "The Inquisition Quest") then
			player:setStorageValue(log, 1)
		end
	end
	return true
end
login:register()

local cmd = TalkAction("!quests")
function cmd.onSay(player, words, param)
	local feitos, total, quests = {}, {}, {}
	for _, b in ipairs(HELBLAZER_BAUS) do
		if not total[b.storage] then
			total[b.storage] = b.quest
			quests[b.quest] = quests[b.quest] or {0, 0}
			quests[b.quest][2] = quests[b.quest][2] + 1
			if player:getStorageValue(b.storage) >= 1 and not b.horas then
				quests[b.quest][1] = quests[b.quest][1] + 1
				feitos[#feitos + 1] = b.quest
			end
		end
	end
	local nomes = {}
	for nome in pairs(quests) do
		nomes[#nomes + 1] = nome
	end
	table.sort(nomes)
	local linhas = {string.format("Baus de quest: voce abriu %d de %d.", #feitos, #nomes > 0 and (function() local n = 0 for _ in pairs(total) do n = n + 1 end return n end)() or 0), ""}
	for _, nome in ipairs(nomes) do
		local q = quests[nome]
		linhas[#linhas + 1] = string.format("%s %s: %d/%d", q[1] >= q[2] and "[OK]" or "[  ]", nome, q[1], q[2])
	end
	player:showTextDialog(1740, table.concat(linhas, "\n"))
	return false
end
cmd:register()
