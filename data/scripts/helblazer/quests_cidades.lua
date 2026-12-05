--[[
	FolgaOt - quests proprias das cidades do FolgaOt (Trekolt, Varak e Saund)

	Cada quest tem um NPC (criado pelo servidor perto do templo da cidade, NPC generico data/npc/scripts/quest_cidade.lua)
	e uma lista de etapas:
	  matar    derrotar N monstros da lista
	  marcos   achar e usar os objetos criados pelo servidor perto das hunts (totens, selos...)
	  boss     usar o altar perto da hunt para chamar o boss da quest e derrota-lo (conta para todos que bateram)
	  entregar levar N itens ao NPC
	Depois da ultima etapa, volta ao NPC e diz "recompensa". O altar fica liberado depois para chamar o boss de novo
	(uma vez a cada 20 horas por personagem).
	O NPC roda em outro ambiente Lua: ele so marca o pedido no storage da quest e este script responde pelo NPC.
	Storages: base+0 etapa (0 nao comecou, 1..N etapa, N+1 recompensa, N+2 completa), base+1 progresso, base+2 pedido,
	base+3 espera do altar. Etapas no quest log (data/XML/quests_folgaot.xml). Comando: !quests
]]

local AID_MARCO, AID_ALTAR = 47975, 47976
local ESPERA_ALTAR = 20 * 3600

QUESTS_CIDADES = {
	{
		nome = "O Rei dos Trolls", cidade = "Trekolt", npc = "Velho Brunor", para = "ao Velho Brunor", perto = Position(95, 117, 7), st = 47280, nivel = 8,
		intro = "Os trolls das cavernas a oeste de Trekolt estao cada vez mais ousados. Dizem que tem um rei agora... Me ajude a acabar com isso?",
		etapas = {
			{tipo = "matar", monstros = {"troll"}, qtd = 40,
				texto = "Derrote 40 trolls nas cavernas a oeste de Trekolt."},
			{tipo = "marcos", item = 7058, nomeItem = "totem de ossos",
				posicoes = {Position(63, 101, 7), Position(45, 108, 8), Position(44, 96, 9)},
				texto = "Os trolls ergueram 3 totens de ossos nas cavernas (em andares diferentes). Ache e quebre os 3.",
				usar = "Voce quebra o totem de ossos."},
			{tipo = "boss", boss = "Gruk o Rei Troll", altar = Position(40, 93, 8),
				texto = "Sem os totens, o rei aparece. Use o altar troll no fundo das cavernas para chamar Gruk, o Rei Troll, e derrote-o."},
		},
		recompensa = {exp = 60000, gold = 10000, foc = 2, itens = {{"dwarven shield", 1}, {"strong health potion", 20}}},
		fim = "Trekolt esta salva dos trolls! Leve isto, voce mereceu.",
	},
	{
		nome = "A Horda de Varak", cidade = "Varak", npc = "Capita Hilde", para = "a Capita Hilde", perto = Position(242, 429, 12), st = 47285, nivel = 30,
		intro = "Uma horda orc se junta nos campos acima de Varak. Se eles descerem, a cidade cai. Preciso de alguem corajoso.",
		etapas = {
			{tipo = "matar", monstros = {"orc", "orc spearman", "orc warrior", "orc berserker", "orc shaman", "orc leader", "orc rider", "orc warlord"}, qtd = 80,
				texto = "Derrote 80 orcs da horda nos acampamentos acima de Varak."},
			{tipo = "marcos", item = 3804, nomeItem = "totem de guerra orc",
				posicoes = {Position(245, 356, 7), Position(278, 372, 6), Position(290, 358, 7)},
				texto = "A horda se guia por 3 totens de guerra espalhados pelos acampamentos. Derrube os 3.",
				usar = "Voce derruba o totem de guerra. Os orcs em volta hesitam."},
			{tipo = "entregar", item = "orcish axe", qtd = 3,
				texto = "Traga 3 machados orcs (orcish axe) como prova para a Capita Hilde."},
			{tipo = "boss", boss = "Chefe Gorzag", altar = Position(273, 355, 6),
				texto = "Agora o chefe da horda. Use a pedra de sacrificio no acampamento principal para provocar o Chefe Gorzag e derrote-o."},
		},
		recompensa = {exp = 250000, gold = 30000, foc = 3, itens = {{"warrior helmet", 1}, {"strong mana potion", 30}}},
		fim = "A horda se espalhou sem o chefe. Varak te deve muito, guerreiro!",
	},
	{
		nome = "O Ninho de Saund", cidade = "Saund", npc = "Cacadora Ysolde", para = "a Cacadora Ysolde", perto = Position(240, 566, 7), st = 47290, nivel = 60,
		intro = "Dragoes aparecem cada vez mais perto de Saund. Algo os chama para as montanhas a oeste... um ninho.",
		etapas = {
			{tipo = "matar", monstros = {"dragon", "dragon lord"}, qtd = 50,
				texto = "Derrote 50 dragoes nas montanhas a oeste de Saund."},
			{tipo = "entregar", item = "dragon ham", qtd = 10,
				texto = "Traga 10 presuntos de dragao (dragon ham): com o cheiro deles eu acho o caminho do ninho."},
			{tipo = "marcos", item = 1560, nomeItem = "selo do ninho",
				posicoes = {Position(155, 550, 7), Position(176, 584, 4), Position(147, 575, 4)},
				texto = "O ninho e protegido por 3 selos antigos nas montanhas. Quebre os 3.",
				usar = "O selo se parte com um estalo. Um rugido ecoa pelas montanhas."},
			{tipo = "boss", boss = "Vermithrax", altar = Position(165, 596, 4),
				texto = "O ninho esta aberto. Use o altar do ninho para acordar Vermithrax, a Matriarca, e derrote-a."},
		},
		recompensa = {exp = 900000, gold = 80000, foc = 5, epico = true, itens = {{"great health potion", 50}}},
		fim = "A Matriarca caiu e os dragoes vao se dispersar. Saund nunca vai esquecer o seu nome!",
	},
}
local Q = QUESTS_CIDADES

local marcos = {}   -- "x,y,z" -> {quest, etapa, bit}
local altares = {}  -- "x,y,z" -> {quest, etapa}
local porBoss = {}  -- nome minusculo -> {{quest, etapa}}

local function chave(p)
	return p.x .. "," .. p.y .. "," .. p.z
end

local function st(p, q, i)
	return math.max(0, p:getStorageValue(q.st + i))
end

local function bits(n)
	local c = 0
	while n > 0 do c = c + n % 2; n = math.floor(n / 2) end
	return c
end

local function npcDe(q)
	return q.npcId and Npc(q.npcId)
end

local function falar(q, p, texto)
	local npc = npcDe(q)
	if npc and npc:getPosition():getDistance(p:getPosition()) <= 7 then
		npc:say(texto, TALKTYPE_PRIVATE_NP, false, p, npc:getPosition())
	else
		p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[%s] %s", q.nome, texto))
	end
end

local function situacao(p, q)
	local e = st(p, q, 0)
	local n = #q.etapas
	if e == 0 then
		return string.format("Nao comecou. Fale com %s em %s (nivel %d+).", q.npc, q.cidade, q.nivel)
	elseif e > n + 1 then
		return "Completa."
	elseif e == n + 1 then
		return string.format("Volte %s em %s e diga: recompensa.", q.para, q.cidade)
	end
	local et = q.etapas[e]
	local prog = st(p, q, 1)
	if et.tipo == "matar" then
		return string.format("%s (%d/%d)", et.texto, math.min(prog, et.qtd), et.qtd)
	elseif et.tipo == "marcos" then
		return string.format("%s (%d/%d)", et.texto, bits(prog), #et.posicoes)
	end
	return et.texto
end

local function avancar(p, q, novo)
	p:setStorageValue(q.st, novo)
	p:setStorageValue(q.st + 1, 0)
	p:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	local n = #q.etapas
	if novo == n + 1 then
		p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[%s] Etapa concluida! Volte %s em %s e diga: recompensa.", q.nome, q.para, q.cidade))
	elseif novo <= n then
		p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[%s] Nova etapa: %s", q.nome, q.etapas[novo].texto))
	end
end

local function darRecompensa(p, q)
	local r = q.recompensa
	local partes = {}
	if r.foc and Loja then
		Loja.addCoins(p:getAccountId(), r.foc)
		partes[#partes + 1] = r.foc .. " FOC"
	end
	if r.exp then
		p:addExperience(r.exp, true)
		partes[#partes + 1] = r.exp .. " de experiencia"
	end
	if r.gold then
		p:setBankBalance(p:getBankBalance() + r.gold)
		partes[#partes + 1] = r.gold .. " gold (no banco)"
	end
	local function entregar(item)
		local nome = item:getName()
		if p:addItemEx(item) ~= RETURNVALUE_NOERROR then
			item:moveTo(p:getPosition())
			nome = nome .. " (no chao: a mochila estava cheia)"
		end
		partes[#partes + 1] = nome
	end
	for _, it in ipairs(r.itens or {}) do
		local tipo = ItemType(it[1])
		if tipo and tipo:getId() ~= 0 then
			local item = Game.createItem(tipo:getId(), it[2])
			if item then entregar(item) end
		end
	end
	if r.epico then
		local lista = HELBLAZER_BOSSES and HELBLAZER_BOSSES[1] and HELBLAZER_BOSSES[1].recompensa.equipamentos or {}
		local tipo = #lista > 0 and ItemType(lista[math.random(#lista)])
		local item = tipo and tipo:getId() ~= 0 and Game.createItem(tipo:getId(), 1)
		if item then
			if helblazerAplicarRaridade then helblazerAplicarRaridade(item, "Epico") end
			entregar(item)
		end
	end
	return table.concat(partes, ", ")
end

-- pedido feito ao NPC (qualquer fala com ele foca: o NPC marca 1 = conversa, 2 = recompensa)
local function processar(p, q, pedido)
	local e = st(p, q, 0)
	local n = #q.etapas
	if e == 0 then
		if p:getLevel() < q.nivel then
			falar(q, p, string.format("Isto e perigoso demais para voce. Volte quando tiver nivel %d.", q.nivel))
			return
		end
		falar(q, p, q.intro .. " " .. q.etapas[1].texto)
		avancar(p, q, 1)
		return
	end
	if e > n + 1 then
		falar(q, p, "Voce ja fez muito por " .. q.cidade .. ". Obrigado de novo!")
		return
	end
	if e == n + 1 then
		if pedido == 2 then
			local texto = darRecompensa(p, q)
			p:setStorageValue(q.st, n + 2)
			falar(q, p, q.fim)
			p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[%s] Quest completa! Recompensa: %s.", q.nome, texto))
			p:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
			Game.broadcastMessage(string.format("[FolgaOt] %s completou a quest %s (%s)!", p:getName(), q.nome, q.cidade), MESSAGE_STATUS_WARNING)
		else
			falar(q, p, "Voce conseguiu! Diga {recompensa}.")
		end
		return
	end
	local et = q.etapas[e]
	if et.tipo == "entregar" then
		local tipo = ItemType(et.item)
		if tipo and p:getItemCount(tipo:getId()) >= et.qtd then
			p:removeItem(tipo:getId(), et.qtd)
			falar(q, p, "Perfeito, era disso que eu precisava!")
			avancar(p, q, e + 1)
			return
		end
	end
	falar(q, p, situacao(p, q))
end

local pedidos = GlobalEvent("QuestsCidadesPedidos")
function pedidos.onThink(interval)
	for _, p in ipairs(Game.getPlayers()) do
		for _, q in ipairs(Q) do
			local pedido = p:getStorageValue(q.st + 2)
			if pedido > 0 then
				p:setStorageValue(q.st + 2, 0)
				processar(p, q, pedido)
			end
		end
	end
	return true
end
pedidos:interval(500)
pedidos:register()

-- etapa matar
local matar = CreatureEvent("QuestsCidadesKill")
function matar.onKill(player, target)
	if not player:isPlayer() or not target:isMonster() or target:getMaster() then
		return true
	end
	local nome = target:getName():lower()
	for _, q in ipairs(Q) do
		local e = st(player, q, 0)
		local et = q.etapas[e]
		if et and et.tipo == "matar" and et.lista[nome] then
			local n = st(player, q, 1) + 1
			player:setStorageValue(q.st + 1, n)
			if n >= et.qtd then
				avancar(player, q, e + 1)
			elseif n % 10 == 0 then
				player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[%s] %d/%d.", q.nome, n, et.qtd))
			end
		end
	end
	return true
end
matar:register()

-- etapa marcos
local usarMarco = Action()
function usarMarco.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local m = marcos[chave(item:getPosition())]
	if not m then
		return false
	end
	local q, et = m.quest, m.quest.etapas[m.etapa]
	if st(player, q, 0) ~= m.etapa then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Um %s. Parece importante para a quest %s (%s).", et.nomeItem, q.nome, q.cidade))
		return true
	end
	local f = st(player, q, 1)
	if math.floor(f / m.bit) % 2 == 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Voce ja cuidou deste " .. et.nomeItem .. ".")
		return true
	end
	f = f + m.bit
	player:setStorageValue(q.st + 1, f)
	item:getPosition():sendMagicEffect(CONST_ME_BLOCKHIT)
	if bits(f) >= #et.posicoes then
		avancar(player, q, m.etapa + 1)
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[%s] %s (%d/%d)", q.nome, et.usar, bits(f), #et.posicoes))
	end
	return true
end
usarMarco:aid(AID_MARCO)
usarMarco:register()

-- etapa boss: o altar chama o boss
local usarAltar = Action()
function usarAltar.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local a = altares[chave(item:getPosition())]
	if not a then
		return false
	end
	local q, et = a.quest, a.quest.etapas[a.etapa]
	local e = st(player, q, 0)
	if e < a.etapa then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Um altar antigo. Nada acontece... ainda (quest %s, %s).", q.nome, q.cidade))
		return true
	end
	if e > a.etapa then
		local espera = st(player, q, 3) - os.time()
		if espera > 0 then
			player:sendCancelMessage(string.format("O altar ainda esta frio. Espere %dh%02d.", math.floor(espera / 3600), math.floor(espera % 3600 / 60)))
			return true
		end
	end
	if q.bossId and Monster(q.bossId) then
		player:sendCancelMessage(et.boss .. " ja esta acordado por perto!")
		return true
	end
	local pos = item:getPosition()
	local boss = Game.createMonster(et.boss, Position(pos.x + 1, pos.y + 1, pos.z), true, false)
		or Game.createMonster(et.boss, Position(pos.x - 1, pos.y + 1, pos.z), true, true)
	if not boss then
		player:sendCancelMessage("O boss nao conseguiu aparecer. Avise um GM.")
		return true
	end
	q.bossId = boss:getId()
	if e > a.etapa then
		player:setStorageValue(q.st + 3, os.time() + ESPERA_ALTAR)
	end
	pos:sendMagicEffect(CONST_ME_MORTAREA)
	boss:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[%s] %s acordou!", q.nome, et.boss))
	return true
end
usarAltar:aid(AID_ALTAR)
usarAltar:register()

local bossMorte = CreatureEvent("QuestsCidadesBoss")
function bossMorte.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	for _, b in ipairs(porBoss[creature:getName():lower()] or {}) do
		local q = b.quest
		if q.bossId == creature:getId() then q.bossId = nil end
		for cid in pairs(creature:getDamageMap()) do
			local p = Player(cid)
			if p and st(p, q, 0) == b.etapa then
				avancar(p, q, b.etapa + 1)
			end
		end
	end
	return true
end
bossMorte:register()

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	if porBoss[monster:getName():lower()] then
		monster:registerEvent("QuestsCidadesBoss")
	end
	return true
end
nascer:register()

local login = CreatureEvent("QuestsCidadesLogin")
function login.onLogin(player)
	player:registerEvent("QuestsCidadesKill")
	return true
end
login:register()

local cmd = TalkAction("!quests")
function cmd.onSay(player, words, param)
	local l = {}
	for _, q in ipairs(Q) do
		l[#l + 1] = string.format("%s (%s): %s", q.nome, q.cidade, situacao(player, q))
	end
	if LendaRhyves and LendaRhyves.situacao then
		l[#l + 1] = "A Lenda de Rhyves (Rhyves, VIP): " .. LendaRhyves.situacao(player)
	end
	player:showTextDialog(1950, "Quests do FolgaOt\n\n" .. table.concat(l, "\n\n"))
	return false
end
cmd:register()

-- monta as listas (e avisa o Bosstiary dos bosses novos)
for _, q in ipairs(Q) do
	for i, et in ipairs(q.etapas) do
		if et.tipo == "matar" then
			et.lista = {}
			for _, m in ipairs(et.monstros) do et.lista[m] = true end
		elseif et.tipo == "boss" then
			local n = et.boss:lower()
			porBoss[n] = porBoss[n] or {}
			table.insert(porBoss[n], {quest = q, etapa = i})
			if folgaotBosstiaryAdicionar then folgaotBosstiaryAdicionar(et.boss, 2) end
		end
	end
end

-- ao ligar: NPCs, marcos e altares
local function pisoLivre(c, raioMin, raioMax)
	for raio = raioMin, raioMax do
		for dy = -raio, raio do
			for dx = -raio, raio do
				if math.max(math.abs(dx), math.abs(dy)) == raio then
					local p = Position(c.x + dx, c.y + dy, c.z)
					local t = Tile(p)
					if t and t:getGround() and t:getItemCount() == 0 and t:getCreatureCount() == 0 and not t:hasFlag(TILESTATE_BLOCKSOLID)
							and not t:hasFlag(TILESTATE_HOUSE) and not t:hasFlag(TILESTATE_FLOORCHANGE) and not t:hasFlag(TILESTATE_TELEPORT) then
						return p
					end
				end
			end
		end
	end
end

local function criarObjeto(id, perto, aid, descricao)
	local p = pisoLivre(perto, 0, 6)
	if not p then
		return nil
	end
	local it = Game.createItem(id, 1, p)
	if not it then
		return nil
	end
	it:setActionId(aid)
	it:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, descricao)
	return p
end

local iniciar = GlobalEvent("QuestsCidadesIniciar")
function iniciar.onStartup()
	for _, q in ipairs(Q) do
		local log = {}
		local pn = pisoLivre(q.perto, 1, 5)
		local npc = pn and Game.createNpc(q.npc, pn)
		if npc then
			q.npcId = npc:getId()
			log[#log + 1] = "npc " .. chave(pn)
		else
			log[#log + 1] = "NPC SEM LUGAR"
		end
		for i, et in ipairs(q.etapas) do
			if et.tipo == "marcos" then
				local bit = 1
				for _, pos in ipairs(et.posicoes) do
					local p = criarObjeto(et.item, pos, AID_MARCO, string.format("Um %s (quest %s).", et.nomeItem, q.nome))
					if p then
						marcos[chave(p)] = {quest = q, etapa = i, bit = bit}
						log[#log + 1] = "marco " .. chave(p)
					else
						log[#log + 1] = "MARCO SEM LUGAR perto de " .. chave(pos)
					end
					bit = bit * 2
				end
			elseif et.tipo == "boss" then
				local p = criarObjeto(2606, et.altar, AID_ALTAR, string.format("Um altar antigo (quest %s: chama %s).", q.nome, et.boss))
				if p then
					altares[chave(p)] = {quest = q, etapa = i}
					log[#log + 1] = "altar " .. chave(p)
				else
					log[#log + 1] = "ALTAR SEM LUGAR perto de " .. chave(et.altar)
				end
			end
		end
		print(string.format(">> [Quests] %s (%s): %s", q.nome, q.cidade, table.concat(log, ", ")))
	end
	return true
end
iniciar:register()
