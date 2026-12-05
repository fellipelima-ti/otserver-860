--[[
	FolgaOt - Forja (encantamento elemental da arma)

	Na forja da cidade VIP (ao lado do santuario de imbuement) o jogador escolhe um elemento para a arma equipada:
	cada golpe dela causa X% a mais de dano daquele elemento, em monstros e jogadores, por 24 horas de combate.
	O tempo so corre com a arma equipada, em combate e fora de area protegida (parado no templo nao gasta).
	Niveis: Menor +5%, Maior +10%, Mitico +15%. Encantar de novo troca o encantamento (o tempo volta a 24 h).
	No OTClient FolgaOt: janela da forja (mod cliente/mods/folgaot_forja, opcode 208). Em outro cliente: !forja.
	O item guarda o encantamento no atributo "forja" ("elemento:nivel:segundos restantes").
]]

FORJA = {
	item = 55155,
	perto = Position(159, 387, 6),
	opcode = 208,
	duracao = 24 * 60 * 60,
	passo = 10, -- segundos entre cada desconto de tempo
	niveis = {
		{nome = "Menor", pct = 5, gold = 100000, gemas = 0, foc = 0},
		{nome = "Maior", pct = 10, gold = 300000, gemas = 5, foc = 0},
		{nome = "Mitico", pct = 15, gold = 500000, gemas = 15, foc = 10},
	},
	elementos = {
		{id = "fogo", nome = "Fogo", tipo = COMBAT_FIREDAMAGE, gema = "small ruby", efeito = CONST_ME_FIREATTACK},
		{id = "gelo", nome = "Gelo", tipo = COMBAT_ICEDAMAGE, gema = "small sapphire", efeito = CONST_ME_ICEATTACK},
		{id = "terra", nome = "Terra", tipo = COMBAT_EARTHDAMAGE, gema = "small emerald", efeito = CONST_ME_SMALLPLANTS},
		{id = "energia", nome = "Energia", tipo = COMBAT_ENERGYDAMAGE, gema = "small amethyst", efeito = CONST_ME_ENERGYHIT},
		{id = "morte", nome = "Morte", tipo = COMBAT_DEATHDAMAGE, gema = "small topaz", efeito = CONST_ME_MORTAREA},
		{id = "sagrado", nome = "Sagrado", tipo = COMBAT_HOLYDAMAGE, gema = "small diamond", efeito = CONST_ME_HOLYDAMAGE},
	},
}
local F = FORJA
local comJanela = {}

local function elemento(id)
	for _, e in ipairs(F.elementos) do
		if e.id == id then return e end
	end
end

local function textoTempo(seg)
	seg = math.max(0, seg)
	return string.format("%dh%02d", math.floor(seg / 3600), math.floor(seg % 3600 / 60))
end

-- arma equipada (mao esquerda ou direita, que nao seja escudo nem municao)
local function arma(player)
	for _, slot in ipairs({CONST_SLOT_LEFT, CONST_SLOT_RIGHT}) do
		local it = player:getSlotItem(slot)
		if it then
			local t = it:getType():getWeaponType()
			if t ~= WEAPON_NONE and t ~= WEAPON_SHIELD and t ~= WEAPON_AMMO then
				return it, slot
			end
		end
	end
	return nil
end

local function ler(item)
	local s = item and item:getCustomAttribute("forja")
	if type(s) ~= "string" then return nil end
	local el, nivel, resta = s:match("^(%a+):(%d+):(%d+)$")
	nivel, resta = tonumber(nivel), tonumber(resta)
	if not el or not elemento(el) or not F.niveis[nivel or 0] or (resta or 0) <= 0 then return nil end
	return {el = el, nivel = nivel, resta = resta}
end

local function gravar(item, f)
	if f then
		item:setCustomAttribute("forja", string.format("%s:%d:%d", f.el, f.nivel, f.resta))
	else
		item:removeCustomAttribute("forja")
	end
end

local function descricao(f)
	local e, n = elemento(f.el), F.niveis[f.nivel]
	return string.format("Encantamento %s +%d%% %s", n.nome, n.pct, e.nome)
end

local function pertoDaForja(player)
	local p = player:getPosition()
	for dx = -2, 2 do
		for dy = -2, 2 do
			local t = Tile(Position(p.x + dx, p.y + dy, p.z))
			if t and t:getItemById(F.item) then return true end
		end
	end
	return false
end

local function custo(el, nivel)
	local n = F.niveis[nivel]
	local gema = ItemType(el.gema)
	return n.gold, gema:getId(), gema:getClientId(), n.gemas, n.foc
end

local function estado(player)
	local it = arma(player)
	local d = {gold = player:getMoney() + player:getBankBalance(), foc = Loja and Loja.getCoins(player:getAccountId()) or 0,
		niveis = {}, elementos = {}, perto = pertoDaForja(player)}
	for i, n in ipairs(F.niveis) do
		d.niveis[i] = {nome = n.nome, pct = n.pct, gold = n.gold, gemas = n.gemas, foc = n.foc}
	end
	for _, e in ipairs(F.elementos) do
		local gema = ItemType(e.gema)
		d.elementos[#d.elementos + 1] = {id = e.id, nome = e.nome, gema = gema:getName(), gemaCliente = gema:getClientId(), tem = player:getItemCount(gema:getId())}
	end
	if it then
		d.arma = {nome = it:getName(), cliente = it:getType():getClientId()}
		local f = ler(it)
		if f then
			d.atual = {el = f.el, nivel = f.nivel, texto = descricao(f), resta = textoTempo(f.resta)}
		end
	end
	return d
end

local function encantar(player, elId, nivel)
	nivel = tonumber(nivel)
	local el = elemento(elId)
	if not el or not F.niveis[nivel or 0] then
		return false, "Escolha o elemento e o nivel."
	end
	if not pertoDaForja(player) then
		return false, "Va ate a forja (cidade VIP, ao lado do santuario de imbuement)."
	end
	local it = arma(player)
	if not it then
		return false, "Equipe a arma que voce quer encantar."
	end
	local gold, gemaId, _, gemas, foc = custo(el, nivel)
	if player:getMoney() + player:getBankBalance() < gold then
		return false, string.format("Precisa de %d gold (mochila + banco).", gold)
	end
	if gemas > 0 and player:getItemCount(gemaId) < gemas then
		return false, string.format("Precisa de %d %s.", gemas, ItemType(gemaId):getPluralName())
	end
	if foc > 0 and (not Loja or Loja.getCoins(player:getAccountId()) < foc) then
		return false, string.format("Precisa de %d FOC (Store).", foc)
	end
	if foc > 0 and not Loja.removeCoins(player:getAccountId(), foc) then
		return false, "Nao deu para descontar os FOC."
	end
	player:removeTotalMoney(gold)
	if gemas > 0 then
		player:removeItem(gemaId, gemas)
	end
	gravar(it, {el = el.id, nivel = nivel, resta = F.duracao})
	player:getPosition():sendMagicEffect(el.efeito)
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	return true, string.format("%s: %s por 24 horas de combate.", it:getName(), descricao({el = el.id, nivel = nivel}))
end

-- dano extra do elemento (atacante com arma encantada)
local function extra(alvo, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	if not attacker or not attacker:isPlayer() or primaryType == COMBAT_HEALING or primaryDamage + secondaryDamage <= 0 then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	if origin ~= ORIGIN_MELEE and origin ~= ORIGIN_RANGED and origin ~= ORIGIN_WAND then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local f = ler((arma(attacker)))
	if not f then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local el = elemento(f.el)
	local bonus = math.ceil((primaryDamage + secondaryDamage) * F.niveis[f.nivel].pct / 100)
	if secondaryDamage == 0 or secondaryType == COMBAT_NONE or secondaryType == el.tipo then
		secondaryDamage, secondaryType = secondaryDamage + bonus, el.tipo
	else
		primaryDamage = primaryDamage + bonus
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

local noMonstro = CreatureEvent("FolgaOtForjaMonstro")
function noMonstro.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	-- o servidor passa o dano positivo so para o 1o evento da criatura; os seguintes recebem negativo (creatureevent.cpp)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	return extra(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
end
noMonstro:register()

local noJogador = CreatureEvent("FolgaOtForjaJogador")
function noJogador.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	-- o servidor passa o dano positivo so para o 1o evento da criatura; os seguintes recebem negativo (creatureevent.cpp)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	return extra(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
end
noJogador:register()

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	monster:registerEvent("FolgaOtForjaMonstro")
	return true
end
nascer:register()

-- o tempo corre so equipado, em combate e fora de PZ
local relogio = GlobalEvent("FolgaOtForjaTempo")
function relogio.onThink(interval)
	for _, player in ipairs(Game.getPlayers()) do
		local it = arma(player)
		local f = ler(it)
		if f and player:getCondition(CONDITION_INFIGHT, CONDITIONID_DEFAULT) then
			local tile = Tile(player:getPosition())
			if tile and not tile:hasFlag(TILESTATE_PROTECTIONZONE) then
				f.resta = f.resta - F.passo
				if f.resta <= 0 then
					gravar(it, nil)
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Forja] O encantamento da sua %s acabou.", it:getName()))
				else
					gravar(it, f)
					if f.resta <= 3600 and f.resta + F.passo > 3600 then
						player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Forja] Falta 1 hora de combate para o encantamento da sua %s acabar.", it:getName()))
					end
				end
			end
		end
	end
	return true
end
relogio:interval(F.passo * 1000)
relogio:register()

local olhar = EventCallback
olhar.onLook = function(player, thing, position, distance, description)
	if thing and thing.isItem and thing:isItem() then
		local f = ler(thing)
		if f then
			description = description .. string.format("\nForja: %s (resta %s de combate).", descricao(f), textoTempo(f.resta))
		end
	end
	return description
end
olhar:register()

-- janela do cliente
local function enviar(player, acao, d)
	player:sendExtendedOpcode(F.opcode, json.encode({action = acao, data = d or {}}))
end

local evento = CreatureEvent("FolgaOtForjaOpcode")
function evento.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= F.opcode then return true end
	local ok, p = pcall(json.decode, buffer)
	if not ok or type(p) ~= "table" then return true end
	local d = type(p.data) == "table" and p.data or {}
	if p.action == "ola" then
		comJanela[player:getId()] = true
	elseif p.action == "estado" then
		enviar(player, "estado", estado(player))
	elseif p.action == "encantar" then
		local feito, msg = encantar(player, d.el, d.nivel)
		enviar(player, "msg", {texto = msg, erro = not feito})
		enviar(player, "estado", estado(player))
	end
	return true
end
evento:register()

local AJUDA = "Forja: equipe a arma e use !forja <elemento> <nivel>. Elementos: fogo, gelo, terra, energia, morte, sagrado. " ..
	"Niveis: 1 Menor +5% (100.000 gold), 2 Maior +10% (300.000 gold + 5 gemas do elemento), 3 Mitico +15% (500.000 gold + 15 gemas + 10 FOC). " ..
	"Gemas: fogo small ruby, gelo small sapphire, terra small emerald, energia small amethyst, morte small topaz, sagrado small diamond. " ..
	"Dura 24 horas de combate (so gasta equipado, em combate e fora de PZ). Com o OTClient FolgaOt, use a forja para abrir a janela."

local usar = Action()
function usar.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if comJanela[player:getId()] then
		enviar(player, "abrir", estado(player))
	else
		player:sendTextMessage(MESSAGE_INFO_DESCR, AJUDA)
	end
	return true
end
usar:id(F.item)
usar:register()

local cmd = TalkAction("!forja")
cmd:separator(" ")
function cmd.onSay(player, words, param)
	local el, nivel = param:match("^%s*(%a+)%s*(%d*)")
	if not el then
		local it = arma(player)
		local f = ler(it)
		player:sendTextMessage(MESSAGE_INFO_DESCR, (f and ("Sua arma: " .. descricao(f) .. ", resta " .. textoTempo(f.resta) .. ". ") or "") .. AJUDA)
		return false
	end
	local feito, msg = encantar(player, el:lower(), nivel ~= "" and nivel or 1)
	if feito then player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Forja] " .. msg) else player:sendCancelMessage(msg) end
	return false
end
cmd:register()

local login = CreatureEvent("FolgaOtForjaLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtForjaOpcode")
	player:registerEvent("FolgaOtForjaJogador")
	player:registerEvent("FolgaOtForjaLogout")
	return true
end
login:register()

local logout = CreatureEvent("FolgaOtForjaLogout")
function logout.onLogout(player)
	comJanela[player:getId()] = nil
	return true
end
logout:register()

-- ao ligar: coloca a forja perto do santuario de imbuement (cidade VIP)
local iniciar = GlobalEvent("FolgaOtForjaColocar")
function iniciar.onStartup()
	local c = F.perto
	for raio = 3, 8 do
		for dy = -raio, raio do
			for dx = -raio, raio do
				if math.max(math.abs(dx), math.abs(dy)) == raio then
					local p = Position(c.x + dx, c.y + dy, c.z)
					local t = Tile(p)
					if t and t:getGround() and t:getItemCount() == 0 and t:getCreatureCount() == 0
							and not t:hasFlag(TILESTATE_BLOCKSOLID) and not t:hasFlag(TILESTATE_HOUSE) and not t:hasFlag(TILESTATE_FLOORCHANGE) then
						local s = Game.createItem(F.item, 1, p)
						if s then
							s:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Forja: encante a sua arma com um elemento (+5% a +15% de dano por 24 horas de combate).")
							print(string.format(">> [Forja] forja em %d, %d, %d", p.x, p.y, p.z))
							return true
						end
					end
				end
			end
		end
	end
	print(">> [Forja] nao achei lugar para a forja")
	return true
end
iniciar:register()
