--[[
	FolgaOt - Imbuements (como no Tibia atual)

	Santuario de imbuement na cidade VIP (Rhyves), perto da chegada do portal (criado pelo servidor ao ligar).
	Ao usar o santuario: no OTClient FolgaOt abre a janela (mod cliente/mods/folgaot_imbuement, opcode 204);
	em outro cliente, a ajuda dos comandos !imbuir.
	Cada item equipado aceita ate 2 imbuements (tipos diferentes), cada um dura 20 horas.
	Custo: materiais de monstro (como no Tibia: 25 do 1o, +15 do 2o, +10 do 3o) e gold (mochila + banco).
	Efeitos:
	  - Vampirismo / Vazio: rouba vida / mana do dano causado
	  - Golpe: chance de critico com dano extra
	  - Dano elemental (fogo, terra, gelo, energia, morte): parte do dano fisico vira dano do elemento
	  - Protecoes: menos dano de um elemento
	  - Skills: espada, machado, clava, distancia, escudo, magic level
	  - Velocidade (botas)
	Os itens guardam o imbuement no atributo "imbue" ("tipo:nivel:fim;..."); ao olhar o item aparece o que ele tem.
]]

IMBUEMENTS = {
	maxPorItem = 2,
	duracao = 20 * 60 * 60,
	nomesNivel = {"Basico", "Intrincado", "Poderoso"},
	gold = {7500, 60000, 250000},
	qtdMaterial = {25, 15, 10},
	santuario = {item = 45060, perto = Position(159, 387, 6)}, -- imbuing shrine (sem "usar com": tools/ajustar_dat.py)
	opcode = 204,
}
local I = IMBUEMENTS

-- grupos de item: em que slot/arma cada imbuement pode ir
local ARMA_MELEE, ARMA_DIST, VARINHA, ELMO, ARMADURA, CALCA, ESCUDO, BOTA = "melee", "dist", "varinha", "elmo", "armadura", "calca", "escudo", "bota"

-- tipo = {nome, efeito, valores por nivel, materiais, grupos}
local TIPOS = {
	vampirismo = {nome = "Vampirismo", texto = "rouba %d%% do dano como vida", v = {5, 10, 25}, mat = {"vampire teeth", "bloody pincers", "piece of dead brain"}, grupos = {ARMA_MELEE, ARMA_DIST, VARINHA, ARMADURA}},
	vazio = {nome = "Vazio", texto = "rouba %d%% do dano como mana", v = {3, 5, 8}, mat = {"rope belt", "silencer claws", "some grimeleech wings"}, grupos = {ARMA_MELEE, ARMA_DIST, VARINHA, ELMO}},
	golpe = {nome = "Golpe", texto = "10%% de chance de critico com +%d%% de dano", v = {15, 25, 50}, mat = {"protective charm", "sabretooth", "vexclaw talon"}, grupos = {ARMA_MELEE, ARMA_DIST, VARINHA}},
	fogo = {nome = "Chama", texto = "%d%% do dano fisico vira fogo", v = {10, 25, 50}, el = COMBAT_FIREDAMAGE, mat = {"fiery heart", "green dragon scale", "demon horn"}, grupos = {ARMA_MELEE, ARMA_DIST}},
	terra = {nome = "Veneno", texto = "%d%% do dano fisico vira terra", v = {10, 25, 50}, el = COMBAT_EARTHDAMAGE, mat = {"swamp grass", "poisonous slime", "slime heart"}, grupos = {ARMA_MELEE, ARMA_DIST}},
	gelo = {nome = "Gelo", texto = "%d%% do dano fisico vira gelo", v = {10, 25, 50}, el = COMBAT_ICEDAMAGE, mat = {"frosty heart", "seacrest hair", "polar bear paw"}, grupos = {ARMA_MELEE, ARMA_DIST}},
	energia = {nome = "Eletricidade", texto = "%d%% do dano fisico vira energia", v = {10, 25, 50}, el = COMBAT_ENERGYDAMAGE, mat = {"rorc feather", "peacock feather fan", "energy vein"}, grupos = {ARMA_MELEE, ARMA_DIST}},
	morte = {nome = "Ceifador", texto = "%d%% do dano fisico vira morte", v = {10, 25, 50}, el = COMBAT_DEATHDAMAGE, mat = {"pile of grave earth", "demonic skeletal hand", "petrified scream"}, grupos = {ARMA_MELEE, ARMA_DIST}},
	pfogo = {nome = "Couro de Dragao", texto = "-%d%% de dano de fogo", v = {3, 8, 15}, prot = COMBAT_FIREDAMAGE, mat = {"green dragon leather", "blazing bone", "draken sulphur"}, grupos = {ARMADURA, CALCA, ESCUDO, ELMO}},
	pterra = {nome = "Pele de Cobra", texto = "-%d%% de dano de terra", v = {3, 8, 15}, prot = COMBAT_EARTHDAMAGE, mat = {"piece of swampling wood", "snake skin", "brimstone fangs"}, grupos = {ARMADURA, CALCA, ESCUDO, ELMO}},
	pgelo = {nome = "Escama de Quara", texto = "-%d%% de dano de gelo", v = {3, 8, 15}, prot = COMBAT_ICEDAMAGE, mat = {"winter wolf fur", "thick fur", "deepling warts"}, grupos = {ARMADURA, CALCA, ESCUDO, ELMO}},
	penergia = {nome = "Tecido de Nuvem", texto = "-%d%% de dano de energia", v = {3, 8, 15}, prot = COMBAT_ENERGYDAMAGE, mat = {"wyvern talisman", "crawler head plating", "wyrm scale"}, grupos = {ARMADURA, CALCA, ESCUDO, ELMO}},
	pmorte = {nome = "Mortalha de Lich", texto = "-%d%% de dano de morte", v = {3, 8, 15}, prot = COMBAT_DEATHDAMAGE, mat = {"flask of embalming fluid", "gloom wolf fur", "mystical hourglass"}, grupos = {ARMADURA, CALCA, ESCUDO, ELMO}},
	psagrado = {nome = "Presenca Demoniaca", texto = "-%d%% de dano sagrado", v = {3, 8, 15}, prot = COMBAT_HOLYDAMAGE, mat = {"cultish robe", "cultish mask", "hellspawn tail"}, grupos = {ARMADURA, CALCA, ESCUDO, ELMO}},
	clava = {nome = "Pancada", texto = "+%d de clava", v = {1, 2, 4}, skill = CONDITION_PARAM_SKILL_CLUB, mat = {"cyclops toe", "ogre nose ring", "warmaster's wristguards"}, grupos = {ARMA_MELEE}, arma = WEAPON_CLUB},
	espada = {nome = "Corte", texto = "+%d de espada", v = {1, 2, 4}, skill = CONDITION_PARAM_SKILL_SWORD, mat = {"lion's mane", "mooh'tah shell", "war crystal"}, grupos = {ARMA_MELEE}, arma = WEAPON_SWORD},
	machado = {nome = "Machadada", texto = "+%d de machado", v = {1, 2, 4}, skill = CONDITION_PARAM_SKILL_AXE, mat = {"orc tooth", "battle stone", "moohtant horn"}, grupos = {ARMA_MELEE}, arma = WEAPON_AXE},
	precisao = {nome = "Precisao", texto = "+%d de distancia", v = {1, 2, 4}, skill = CONDITION_PARAM_SKILL_DISTANCE, mat = {"elven scouting glass", "elven hoof", "metal spike"}, grupos = {ARMA_DIST}},
	bloqueio = {nome = "Bloqueio", texto = "+%d de escudo", v = {1, 2, 4}, skill = CONDITION_PARAM_SKILL_SHIELD, mat = {"piece of scarab shell", "brimstone shell", "frazzle skin"}, grupos = {ESCUDO}},
	epifania = {nome = "Epifania", texto = "+%d de magic level", v = {1, 2, 4}, skill = CONDITION_PARAM_STAT_MAGICPOINTS, mat = {"elvish talisman", "broken shamanic staff", "strand of medusa hair"}, grupos = {VARINHA, ELMO}},
	velocidade = {nome = "Ligeireza", texto = "+%d de velocidade", v = {10, 15, 20}, speed = true, mat = {"damselfly wing", "compass", "waspoid wing"}, grupos = {BOTA}},
}
local ORDEM = {"vampirismo", "vazio", "golpe", "fogo", "terra", "gelo", "energia", "morte", "pfogo", "pterra", "pgelo",
	"penergia", "pmorte", "psagrado", "espada", "machado", "clava", "precisao", "bloqueio", "epifania", "velocidade"}
local SLOTS = {CONST_SLOT_HEAD, CONST_SLOT_ARMOR, CONST_SLOT_LEGS, CONST_SLOT_FEET, CONST_SLOT_LEFT, CONST_SLOT_RIGHT}
local NOME_SLOT = {[CONST_SLOT_HEAD] = "capacete", [CONST_SLOT_ARMOR] = "armadura", [CONST_SLOT_LEGS] = "calca",
	[CONST_SLOT_FEET] = "bota", [CONST_SLOT_LEFT] = "mao esq.", [CONST_SLOT_RIGHT] = "mao dir."}

-- ------------------------------------------------------------------ dados no item
local function ler(item)
	local s = item:getCustomAttribute("imbue")
	local lista = {}
	if type(s) == "string" then
		for tipo, nivel, fim in s:gmatch("(%w+):(%d):(%d+)") do
			if TIPOS[tipo] then
				lista[#lista + 1] = {tipo = tipo, nivel = tonumber(nivel), fim = tonumber(fim)}
			end
		end
	end
	return lista
end

local function gravar(item, lista)
	if #lista == 0 then
		item:removeCustomAttribute("imbue")
		return
	end
	local p = {}
	for _, e in ipairs(lista) do
		p[#p + 1] = string.format("%s:%d:%d", e.tipo, e.nivel, e.fim)
	end
	item:setCustomAttribute("imbue", table.concat(p, ";"))
end

local function grupoDoItem(item, slot)
	local it = item:getType()
	local wt = it:getWeaponType()
	if wt == WEAPON_SWORD or wt == WEAPON_AXE or wt == WEAPON_CLUB then
		return ARMA_MELEE
	elseif wt == WEAPON_DISTANCE then
		return ARMA_DIST
	elseif wt == WEAPON_WAND then
		return VARINHA
	elseif wt == WEAPON_SHIELD then
		return ESCUDO
	end
	return ({[CONST_SLOT_HEAD] = ELMO, [CONST_SLOT_ARMOR] = ARMADURA, [CONST_SLOT_LEGS] = CALCA, [CONST_SLOT_FEET] = BOTA})[slot]
end

local function cabe(tipo, item, slot)
	local t, g = TIPOS[tipo], grupoDoItem(item, slot)
	if not g then
		return false
	end
	if t.arma and item:getType():getWeaponType() ~= t.arma then
		return false
	end
	for _, x in ipairs(t.grupos) do
		if x == g then
			return true
		end
	end
	return false
end

local function textoTempo(seg)
	seg = math.max(0, seg)
	return string.format("%dh%02d", math.floor(seg / 3600), math.floor(seg % 3600 / 60))
end

local function descricao(tipo, nivel)
	local t = TIPOS[tipo]
	return string.format("%s %s (%s)", t.nome, I.nomesNivel[nivel], string.format(t.texto, t.v[nivel]))
end

-- ------------------------------------------------------------------ efeitos do jogador (com cache curto)
local cache = {}

local function efeitos(player)
	local id = player:getId()
	local c = cache[id]
	if c and c.ate > os.mtime() then
		return c
	end
	local agora = os.time()
	local e = {vida = 0, mana = 0, critico = 0, el = nil, elPct = 0, prot = {}, skills = {}, speed = 0}
	for _, slot in ipairs(SLOTS) do
		local item = player:getSlotItem(slot)
		if item then
			local lista = ler(item)
			local mudou = false
			for i = #lista, 1, -1 do
				local x = lista[i]
				if x.fim <= agora then
					table.remove(lista, i)
					mudou = true
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Imbuement] O %s do seu %s acabou.", TIPOS[x.tipo].nome, item:getName()))
				else
					local t, v = TIPOS[x.tipo], TIPOS[x.tipo].v[x.nivel]
					local wt = item:getType():getWeaponType()
					local eArma = wt == WEAPON_SWORD or wt == WEAPON_AXE or wt == WEAPON_CLUB or wt == WEAPON_DISTANCE or wt == WEAPON_WAND
					if x.tipo == "vampirismo" then
						e.vida = e.vida + v
					elseif x.tipo == "vazio" then
						e.mana = e.mana + v
					elseif x.tipo == "golpe" and eArma then
						e.critico = math.max(e.critico, v)
					elseif t.el and eArma then
						e.el, e.elPct = t.el, v
					elseif t.prot then
						e.prot[t.prot] = (e.prot[t.prot] or 0) + v
					elseif t.skill then
						e.skills[t.skill] = (e.skills[t.skill] or 0) + v
					elseif t.speed then
						e.speed = e.speed + v
					end
				end
			end
			if mudou then
				gravar(item, lista)
			end
		end
	end
	e.ate = os.mtime() + 2000
	cache[id] = e
	return e
end

local function limparCache(player)
	cache[player:getId()] = nil
end

-- ataque de jogador: critico, dano elemental e roubo de vida/mana
local function noAtaque(alvo, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	-- no onHealthChange o dano chega positivo (a cura vem com o tipo COMBAT_HEALING)
	if not attacker or not attacker:isPlayer() or primaryType == COMBAT_HEALING or primaryDamage + secondaryDamage <= 0 then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local e = efeitos(attacker)
	if e.critico > 0 and math.random(100) <= 10 then
		primaryDamage = math.floor(primaryDamage * (1 + e.critico / 100))
		secondaryDamage = math.floor(secondaryDamage * (1 + e.critico / 100))
		alvo:getPosition():sendMagicEffect(173) -- efeito de golpe critico (pacote estendido)
		alvo:say("CRITICO!", TALKTYPE_MONSTER_SAY)
	end
	if e.el and primaryType == COMBAT_PHYSICALDAMAGE and secondaryDamage == 0 then
		local parte = math.floor(primaryDamage * e.elPct / 100)
		primaryDamage = primaryDamage - parte
		secondaryDamage, secondaryType = parte, e.el
	end
	local total = math.abs(primaryDamage) + math.abs(secondaryDamage)
	if e.vida > 0 then
		attacker:addHealth(math.floor(total * e.vida / 100))
	end
	if e.mana > 0 then
		attacker:addMana(math.floor(total * e.mana / 100))
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

local function protecao(player, dano, tipo)
	local pct = efeitos(player).prot[tipo]
	if pct and pct > 0 and dano > 0 then
		return math.floor(dano * (1 - math.min(pct, 80) / 100))
	end
	return dano
end

local alvoMonstro = CreatureEvent("FolgaOtImbueMonstro")
function alvoMonstro.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	-- o servidor passa o dano positivo so para o 1o evento da criatura; os seguintes recebem negativo (creatureevent.cpp)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	return noAtaque(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
end
alvoMonstro:register()

local alvoJogador = CreatureEvent("FolgaOtImbueJogador")
function alvoJogador.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	-- o servidor passa o dano positivo so para o 1o evento da criatura; os seguintes recebem negativo (creatureevent.cpp)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage)
	primaryDamage, primaryType, secondaryDamage, secondaryType = noAtaque(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	return protecao(creature, primaryDamage, primaryType), primaryType, protecao(creature, secondaryDamage, secondaryType), secondaryType
end
alvoJogador:register()

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	monster:registerEvent("FolgaOtImbueMonstro")
	return true
end
nascer:register()

-- skills e velocidade: renovados a cada 2 segundos enquanto o item estiver equipado
local SUB_SKILL, SUB_SPEED = 48101, 48102
local bonus = GlobalEvent("FolgaOtImbueBonus")
function bonus.onThink(interval)
	for _, player in ipairs(Game.getPlayers()) do
		local e = efeitos(player)
		if next(e.skills) then
			local c = Condition(CONDITION_ATTRIBUTES, CONDITIONID_DEFAULT)
			c:setParameter(CONDITION_PARAM_SUBID, SUB_SKILL)
			c:setParameter(CONDITION_PARAM_TICKS, 4000)
			for k, v in pairs(e.skills) do
				c:setParameter(k, v)
			end
			player:addCondition(c)
		else
			player:removeCondition(CONDITION_ATTRIBUTES, CONDITIONID_DEFAULT, SUB_SKILL)
		end
		if e.speed > 0 then
			local c = Condition(CONDITION_HASTE, CONDITIONID_DEFAULT)
			c:setParameter(CONDITION_PARAM_SUBID, SUB_SPEED)
			c:setParameter(CONDITION_PARAM_TICKS, 4000)
			c:setParameter(CONDITION_PARAM_SPEED, e.speed * 2)
			player:addCondition(c)
		else
			player:removeCondition(CONDITION_HASTE, CONDITIONID_DEFAULT, SUB_SPEED)
		end
	end
	return true
end
bonus:interval(2000)
bonus:register()

-- ao olhar: mostra os imbuements do item
local olhar = EventCallback
olhar.onLook = function(player, thing, position, distance, description)
	if thing and thing.isItem and thing:isItem() then
		local lista = ler(thing)
		if #lista > 0 then
			local p = {}
			for _, x in ipairs(lista) do
				p[#p + 1] = descricao(x.tipo, x.nivel) .. ", " .. textoTempo(x.fim - os.time())
			end
			description = description .. "\nImbuements: " .. table.concat(p, "; ") .. "."
		end
	end
	return description
end
olhar:register()

-- ------------------------------------------------------------------ santuario e imbuir
local function pertoDoSantuario(player)
	local p = player:getPosition()
	for dx = -2, 2 do
		for dy = -2, 2 do
			local t = Tile(Position(p.x + dx, p.y + dy, p.z))
			if t and t:getItemById(I.santuario.item) then
				return true
			end
		end
	end
	return false
end

local function custos(tipo, nivel)
	local t = TIPOS[tipo]
	local lista = {}
	for n = 1, nivel do
		local it = ItemType(t.mat[n])
		lista[#lista + 1] = {id = it:getId(), cliente = it:getClientId(), nome = it:getName(), qtd = I.qtdMaterial[n]}
	end
	return lista, I.gold[nivel]
end

local function imbuir(player, slot, tipo, nivel)
	slot, nivel = tonumber(slot), tonumber(nivel)
	if not pertoDoSantuario(player) then
		return false, "Va ate o santuario de imbuement (cidade VIP)."
	end
	if not TIPOS[tipo] or not nivel or nivel < 1 or nivel > 3 then
		return false, "Imbuement invalido."
	end
	local item = slot and player:getSlotItem(slot)
	if not item then
		return false, "Equipe o item no slot primeiro."
	end
	if not cabe(tipo, item, slot) then
		return false, "Esse imbuement nao serve para " .. item:getName() .. "."
	end
	local lista = ler(item)
	for i, x in ipairs(lista) do
		if x.tipo == tipo then
			table.remove(lista, i) -- trocar o mesmo tipo (renovar ou mudar o nivel)
			break
		end
	end
	if #lista >= I.maxPorItem then
		return false, string.format("Esse item ja tem %d imbuements. Remova um antes.", I.maxPorItem)
	end
	local mats, gold = custos(tipo, nivel)
	for _, m in ipairs(mats) do
		if player:getItemCount(m.id) < m.qtd then
			return false, string.format("Faltam materiais: %d %s.", m.qtd, m.nome)
		end
	end
	if player:getMoney() + player:getBankBalance() < gold then
		return false, string.format("Voce precisa de %d gold (mochila + banco).", gold)
	end
	for _, m in ipairs(mats) do
		player:removeItem(m.id, m.qtd)
	end
	player:removeTotalMoney(gold)
	lista[#lista + 1] = {tipo = tipo, nivel = nivel, fim = os.time() + I.duracao}
	gravar(item, lista)
	limparCache(player)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	return true, string.format("%s recebeu %s por 20 horas.", item:getName(), descricao(tipo, nivel))
end

local function remover(player, slot, tipo)
	local item = player:getSlotItem(tonumber(slot) or 0)
	if not item then
		return false, "Nao ha item nesse slot."
	end
	local lista = ler(item)
	for i, x in ipairs(lista) do
		if x.tipo == tipo then
			table.remove(lista, i)
			gravar(item, lista)
			limparCache(player)
			return true, string.format("%s removido de %s.", TIPOS[tipo].nome, item:getName())
		end
	end
	return false, "Esse item nao tem esse imbuement."
end

-- catalogo (fixo, enviado uma vez): tipos, niveis, custo em gold e materiais
local catalogo = nil
local function montarCatalogo()
	if catalogo then
		return catalogo
	end
	local tipos = {}
	for _, tipo in ipairs(ORDEM) do
		local niveis = {}
		for n = 1, 3 do
			local mats, gold = custos(tipo, n)
			local m = {}
			for _, x in ipairs(mats) do
				m[#m + 1] = {x.nome, x.qtd}
			end
			niveis[n] = {descricao(tipo, n), gold, m}
		end
		tipos[#tipos + 1] = {tipo, TIPOS[tipo].nome, niveis}
	end
	catalogo = {tipos = tipos, max = I.maxPorItem}
	return catalogo
end

-- estado (curto, a cada abertura): itens equipados, o que tem, o que pode receber e quantos materiais o jogador tem
local function estado(player)
	local itens = {}
	local precisa = {}
	for _, slot in ipairs(SLOTS) do
		local item = player:getSlotItem(slot)
		if item and grupoDoItem(item, slot) then
			local tem = {}
			for _, x in ipairs(ler(item)) do
				tem[#tem + 1] = {x.tipo, descricao(x.tipo, x.nivel), textoTempo(x.fim - os.time())}
			end
			local pode = {}
			for _, tipo in ipairs(ORDEM) do
				if cabe(tipo, item, slot) then
					pode[#pode + 1] = tipo
					for _, m in ipairs(TIPOS[tipo].mat) do
						precisa[m] = true
					end
				end
			end
			itens[#itens + 1] = {slot, NOME_SLOT[slot], item:getType():getClientId(), item:getName(), tem, pode}
		end
	end
	local tem = {}
	for nome in pairs(precisa) do
		local n = player:getItemCount(ItemType(nome):getId())
		if n > 0 then
			tem[ItemType(nome):getName()] = n
		end
	end
	return {itens = itens, mats = tem, gold = player:getMoney() + player:getBankBalance()}
end

local comJanela = {}

local function enviar(player, acao, dados)
	player:sendExtendedOpcode(I.opcode, json.encode({action = acao, data = dados or {}}))
end

local function responder(player, ok, msg)
	if comJanela[player:getId()] then
		enviar(player, "msg", {texto = msg, erro = not ok})
		enviar(player, "estado", estado(player))
	end
	if ok then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Imbuement] " .. msg)
	else
		player:sendCancelMessage(msg)
	end
end

local evento = CreatureEvent("FolgaOtImbueOpcode")
function evento.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= I.opcode then
		return true
	end
	local ok, p = pcall(json.decode, buffer)
	if not ok or type(p) ~= "table" then
		return true
	end
	local d = type(p.data) == "table" and p.data or {}
	if p.action == "ola" then
		comJanela[player:getId()] = true
		enviar(player, "catalogo", montarCatalogo())
	elseif p.action == "imbuir" then
		responder(player, imbuir(player, d.slot, d.tipo, d.nivel))
	elseif p.action == "remover" then
		responder(player, remover(player, d.slot, d.tipo))
	elseif p.action == "estado" then
		enviar(player, "estado", estado(player))
	end
	return true
end
evento:register()

local login = CreatureEvent("FolgaOtImbueLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtImbueOpcode")
	player:registerEvent("FolgaOtImbueJogador")
	return true
end
login:register()

local logout = CreatureEvent("FolgaOtImbueLogout")
function logout.onLogout(player)
	comJanela[player:getId()] = nil
	cache[player:getId()] = nil
	return true
end
logout:register()

local AJUDA = "[Imbuement] Equipe o item e diga !imbuir <slot> <tipo> <nivel 1-3>. Slots: 1 capacete, 4 armadura, 7 calca, 8 bota, 5/6 maos. " ..
	"Tipos: vampirismo, vazio, golpe, fogo, terra, gelo, energia, morte, pfogo, pterra, pgelo, penergia, pmorte, psagrado, espada, machado, clava, precisao, bloqueio, epifania, velocidade. " ..
	"!imbuir remover <slot> <tipo> tira um. Com o OTClient FolgaOt, use o santuario para abrir a janela."

local usar = Action()
function usar.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if comJanela[player:getId()] then
		enviar(player, "abrir", estado(player))
	else
		player:sendTextMessage(MESSAGE_INFO_DESCR, AJUDA)
	end
	return true
end
usar:id(I.santuario.item)
usar:register()

local cmd = TalkAction("!imbuir")
function cmd.onSay(player, words, param)
	local a, b, c, d = param:match("^%s*(%S*)%s*(%S*)%s*(%S*)%s*(%S*)")
	if a == "remover" then
		responder(player, remover(player, b, c))
	elseif a ~= "" and b ~= "" then
		responder(player, imbuir(player, a, b, c ~= "" and c or 1))
	else
		player:sendTextMessage(MESSAGE_INFO_DESCR, AJUDA)
	end
	return false
end
cmd:separator(" ")
cmd:register()

-- ao ligar: coloca o santuario perto da chegada da cidade VIP
local iniciar = GlobalEvent("FolgaOtImbueSantuario")
function iniciar.onStartup()
	local c = I.santuario.perto
	for raio = 2, 6 do
		for dy = -raio, raio do
			for dx = -raio, raio do
				if math.max(math.abs(dx), math.abs(dy)) == raio then
					local p = Position(c.x + dx, c.y + dy, c.z)
					local t = Tile(p)
					if t and t:getGround() and t:getItemCount() == 0 and t:getCreatureCount() == 0
							and not t:hasFlag(TILESTATE_BLOCKSOLID) and not t:hasFlag(TILESTATE_HOUSE) and not t:hasFlag(TILESTATE_FLOORCHANGE) then
						local s = Game.createItem(I.santuario.item, 1, p)
						if s then
							s:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Use para imbuir os seus equipamentos (roubo de vida e mana, critico, dano elemental, protecoes, skills e velocidade).")
							print(string.format(">> [Imbuement] santuario em %d, %d, %d", p.x, p.y, p.z))
							return true
						end
					end
				end
			end
		end
	end
	print(">> [Imbuement] nao achei lugar para o santuario")
	return true
end
iniciar:register()
