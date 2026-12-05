--[[
	FolgaOt - quest "A Lenda de Rhyves" (exclusiva da cidade VIP)

	Anciao Rhyvaldo (NPC criado pelo servidor perto da Guia Marina, em Rhyves) conta a lenda da cidade:
	  1) Prove o seu valor: derrote 200 monstros nas hunts VIP.
	  2) Os fragmentos: ache os 3 braseiros antigos perto dos portais das hunts (ilha dos elfos, lago e caverna
	     dos rotworms) e use cada um para pegar um fragmento da lenda.
	  3) Os guardioes: derrote o Cavaleiro Caido e o Capitao Mare Negra (os bosses VIP).
	  4) Volte ao anciao: recompensa (20 FOC, 1.000.000 de experiencia e um equipamento Lendario).
	Etapas no quest log (data/XML/quests_folgaot.xml) e em !lenda.
]]

LendaRhyves = {
	npc = {nome = "Anciao Rhyvaldo", perto = Position(137, 401, 7)},
	st = {estado = 47200, mortes = 47201, fragmentos = 47202, guardioes = 47203, pedido = 47205},
	mortes = 200,
	fragmentoItem = 1484,
	fragmentoAid = 47210,
	-- braseiros perto dos portais das hunts 3, 6 e 5 (FOLGARIA_PORTAIS_POS)
	fragmentosPerto = {3, 6, 5},
	guardioes = {["cavaleiro caido"] = 1, ["capitao mare negra"] = 2},
	recompensa = {foc = 20, exp = 1000000},
}
local L = LendaRhyves
local posFragmentos = {} -- "x,y,z" -> numero do fragmento (1, 2, 4)

local function estado(p)
	return math.max(0, p:getStorageValue(L.st.estado))
end

local function contar(p, st)
	return math.max(0, p:getStorageValue(st))
end

local function bits(n)
	local c = 0
	while n > 0 do
		c = c + n % 2
		n = math.floor(n / 2)
	end
	return c
end

local function situacao(p)
	local e = estado(p)
	if e == 0 then
		return "Voce ainda nao comecou. Fale com o Anciao Rhyvaldo em Rhyves (diga: lenda)."
	elseif e == 1 then
		return string.format("Missao 1: derrote monstros nas hunts VIP (%d/%d).", math.min(contar(p, L.st.mortes), L.mortes), L.mortes)
	elseif e == 2 then
		return string.format("Missao 2: ache os braseiros antigos perto dos portais das hunts da ilha dos elfos, do lago e da caverna dos rotworms (%d/3 fragmentos).", bits(contar(p, L.st.fragmentos)))
	elseif e == 3 then
		local g = contar(p, L.st.guardioes)
		return string.format("Missao 3: derrote os guardioes de Rhyves: Cavaleiro Caido %s, Capitao Mare Negra %s.", g % 2 == 1 and "(feito)" or "(falta)", math.floor(g / 2) % 2 == 1 and "(feito)" or "(falta)")
	elseif e == 4 then
		return "Volte ao Anciao Rhyvaldo e diga: recompensa."
	end
	return "Voce completou A Lenda de Rhyves."
end
L.situacao = situacao

local function avancar(p, novo, texto)
	p:setStorageValue(L.st.estado, novo)
	p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[A Lenda de Rhyves] " .. texto)
	p:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
end

local function darRecompensa(p)
	local r = L.recompensa
	if Loja then Loja.addCoins(p:getAccountId(), r.foc) end
	p:addExperience(r.exp, true)
	local lista = HELBLAZER_BOSSES and HELBLAZER_BOSSES[1] and HELBLAZER_BOSSES[1].recompensa.equipamentos or {}
	local nome = lista[math.random(math.max(1, #lista))]
	local texto = string.format("%d FOC e %d de experiencia", r.foc, r.exp)
	local tipo = nome and ItemType(nome)
	if tipo and tipo:getId() ~= 0 then
		local item = Game.createItem(tipo:getId(), 1)
		if item then
			if helblazerAplicarRaridade then helblazerAplicarRaridade(item, "Lendario") end
			local nomeItem = item:getName()
			if p:addItemEx(item) ~= RETURNVALUE_NOERROR then
				item:moveTo(p:getPosition())
				texto = texto .. ", " .. nomeItem .. " (no chao, aos seus pes: a mochila estava cheia)"
			else
				texto = texto .. ", " .. nomeItem
			end
		end
	end
	return texto
end

-- pedidos feitos ao anciao (o NPC so marca o storage 47205: 1 = comecar, 2 = recompensa)
local function processar(p)
	local pedido = p:getStorageValue(L.st.pedido)
	if pedido <= 0 then
		return
	end
	p:setStorageValue(L.st.pedido, 0)
	local e = estado(p)
	if pedido == 1 and e == 0 then
		if helblazerEhVip and not helblazerEhVip(p) and not p:getGroup():getAccess() then
			p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[A Lenda de Rhyves] A lenda so se revela a quem tem a bencao de Rhyves (VIP). Veja !vip.")
			return
		end
		p:setStorageValue(L.st.mortes, 0)
		p:setStorageValue(L.st.fragmentos, 0)
		p:setStorageValue(L.st.guardioes, 0)
		avancar(p, 1, "A lenda comecou. Derrote " .. L.mortes .. " monstros nas hunts VIP (!lenda mostra o progresso).")
	elseif pedido == 2 and e == 4 then
		local texto = darRecompensa(p)
		avancar(p, 5, "Voce completou a lenda! Recompensa: " .. texto .. ".")
		Game.broadcastMessage(string.format("[FolgaOt] %s completou A Lenda de Rhyves!", p:getName()), MESSAGE_STATUS_WARNING)
	end
end

local pedidos = GlobalEvent("LendaRhyvesPedidos")
function pedidos.onThink(interval)
	for _, p in ipairs(Game.getPlayers()) do
		processar(p)
	end
	return true
end
pedidos:interval(1000)
pedidos:register()

-- missao 1: monstros nas hunts VIP (as cavernas ficam entre x 1000 e 3000)
local matar = CreatureEvent("LendaRhyvesKill")
function matar.onKill(player, target)
	if not player:isPlayer() or not target:isMonster() or target:getMaster() or estado(player) ~= 1 then
		return true
	end
	local pos = player:getPosition()
	if pos.x < 1000 or pos.x > 3000 then
		return true
	end
	local n = contar(player, L.st.mortes) + 1
	player:setStorageValue(L.st.mortes, n)
	if n >= L.mortes then
		avancar(player, 2, "Valor provado! Agora ache os 3 braseiros antigos perto dos portais das hunts (ilha dos elfos, lago e caverna dos rotworms).")
	elseif n % 50 == 0 then
		player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[A Lenda de Rhyves] %d/%d monstros.", n, L.mortes))
	end
	return true
end
matar:register()

-- missao 2: braseiros com os fragmentos
local braseiro = Action()
function braseiro.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local p = item:getPosition()
	local bit = posFragmentos[p.x .. "," .. p.y .. "," .. p.z]
	if not bit then
		return false
	end
	if estado(player) ~= 2 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, estado(player) < 2 and "Um braseiro antigo. As brasas parecem esconder algo... (A Lenda de Rhyves)" or "As brasas ja se apagaram para voce.")
		return true
	end
	local f = contar(player, L.st.fragmentos)
	if math.floor(f / bit) % 2 == 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Voce ja pegou o fragmento deste braseiro.")
		return true
	end
	f = f + bit
	player:setStorageValue(L.st.fragmentos, f)
	p:sendMagicEffect(CONST_ME_FIREAREA)
	if bits(f) >= 3 then
		avancar(player, 3, "Os 3 fragmentos formam um mapa: os guardioes de Rhyves sao o Cavaleiro Caido e o Capitao Mare Negra. Derrote os dois (!bosses).")
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[A Lenda de Rhyves] Fragmento da lenda encontrado (%d/3).", bits(f)))
	end
	return true
end
braseiro:aid(L.fragmentoAid)
braseiro:register()

-- missao 3: os guardioes (bosses VIP de bosses.lua)
local guardiao = CreatureEvent("LendaRhyvesGuardiao")
function guardiao.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	local bit = L.guardioes[creature:getName():lower()]
	if not bit then
		return true
	end
	for cid, _ in pairs(creature:getDamageMap()) do
		local p = Player(cid)
		if p and estado(p) == 3 then
			local g = contar(p, L.st.guardioes)
			if math.floor(g / bit) % 2 == 0 then
				g = g + bit
				p:setStorageValue(L.st.guardioes, g)
				if g >= 3 then
					avancar(p, 4, "Os dois guardioes cairam. Volte ao Anciao Rhyvaldo e diga: recompensa.")
				else
					p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[A Lenda de Rhyves] Um guardiao caiu. Falta o outro.")
				end
			end
		end
	end
	return true
end
guardiao:register()

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	if L.guardioes[monster:getName():lower()] then
		monster:registerEvent("LendaRhyvesGuardiao")
	end
	return true
end
nascer:register()

local login = CreatureEvent("LendaRhyvesLogin")
function login.onLogin(player)
	player:registerEvent("LendaRhyvesKill")
	return true
end
login:register()

local cmd = TalkAction("!lenda")
function cmd.onSay(player, words, param)
	player:sendTextMessage(MESSAGE_INFO_DESCR, "[A Lenda de Rhyves] " .. situacao(player))
	return false
end
cmd:register()

-- ao ligar: o anciao e os 3 braseiros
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

local iniciar = GlobalEvent("LendaRhyvesIniciar")
function iniciar.onStartup()
	local p = pisoLivre(L.npc.perto, 0, 4)
	if p then
		Game.createNpc(L.npc.nome, p)
	end
	local bitAtual = 1
	for _, n in ipairs(L.fragmentosPerto) do
		local base = FOLGARIA_PORTAIS_POS and FOLGARIA_PORTAIS_POS[n]
		local pf = base and pisoLivre(base, 2, 5)
		if pf then
			local it = Game.createItem(L.fragmentoItem, 1, pf)
			if it then
				it:setActionId(L.fragmentoAid)
				it:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Um braseiro antigo de Rhyves. As brasas parecem esconder algo.")
				posFragmentos[pf.x .. "," .. pf.y .. "," .. pf.z] = bitAtual
			end
		else
			print(">> [Lenda de Rhyves] nao achei lugar para o braseiro perto do portal " .. n)
		end
		bitAtual = bitAtual * 2
	end
	local lista = {}
	for k, _ in pairs(posFragmentos) do lista[#lista + 1] = k end
	print(string.format(">> [Lenda de Rhyves] anciao em %s; braseiros em %s", p and (p.x .. "," .. p.y .. "," .. p.z) or "?", table.concat(lista, " / ")))
	return true
end
iniciar:register()
