--[[
	FolgaOt - sets lendarios (premio da quest A Cripta dos Lendarios, cripta_lendaria.lua)
	Itens e atributos: tools/lendarios.py (data/items/items.xml). Aqui: level 600 e vocacao para equipar,
	dano das varinhas e o bonus do set completo (elmo, armadura, pernas e botas do mesmo set): +10% de vida e mana.
]]

LENDARIOS = {
	level = 600,
	bonusVida = 10, -- % com o set completo
	bonusMana = 10,
}

-- pecas por set (para a troca de fragmentos e o bonus)
LENDARIOS_SETS = {
	Tita = {voc = {"Knight", "Elite Knight"}, base = 4, nome = "Set do Tita", pecas = {
		{id = 54156, slot = "elmo", custo = 3}, {id = 54157, slot = "armadura", custo = 4}, {id = 52617, slot = "pernas", custo = 3},
		{id = 54097, slot = "botas", custo = 3}, {id = 54099, slot = "escudo", custo = 3},
		{id = 54082, slot = "espada", custo = 4}, {id = 54084, slot = "machado", custo = 4}, {id = 54086, slot = "martelo", custo = 4},
	}},
	Falcao = {voc = {"Paladin", "Royal Paladin"}, base = 3, nome = "Set do Falcao", pecas = {
		{id = 48715, slot = "elmo", custo = 3}, {id = 54094, slot = "armadura", custo = 4}, {id = 48720, slot = "pernas", custo = 3},
		{id = 54098, slot = "botas", custo = 3}, {id = 54088, slot = "arco", custo = 4}, {id = 54089, slot = "besta", custo = 4},
	}},
	Arcano = {voc = {"Sorcerer", "Master Sorcerer"}, base = 1, nome = "Set do Arcano", pecas = {
		{id = 56670, slot = "elmo", custo = 3}, {id = 54095, slot = "armadura", custo = 4}, {id = 54093, slot = "pernas", custo = 3},
		{id = 49424, slot = "botas", custo = 3}, {id = 54090, slot = "varinha", custo = 4}, {id = 56672, slot = "grimorio", custo = 3},
	}},
	Natureza = {voc = {"Druid", "Elder Druid"}, base = 2, nome = "Set da Natureza", pecas = {
		{id = 56671, slot = "elmo", custo = 3}, {id = 54096, slot = "armadura", custo = 4}, {id = 54092, slot = "pernas", custo = 3},
		{id = 49424, slot = "botas", custo = 3}, {id = 54091, slot = "cajado", custo = 4}, {id = 56673, slot = "tomo", custo = 3},
	}},
}

function folgaotSetDaVocacao(player)
	local base = player:getVocation():getBase():getId()
	for chave, s in pairs(LENDARIOS_SETS) do
		if s.base == base then
			return chave, s
		end
	end
	return nil
end

-- ------------------------------------------------------------------ equipar: level 600 + vocacao
local SLOT = {elmo = "head", armadura = "armor", pernas = "legs", botas = "feet"}
local registrados = {}
local function registrarEquip(id, slot, vocs)
	for _, tipo in ipairs({"equip", "deequip"}) do
		local ev = MoveEvent()
		ev:type(tipo)
		if tipo == "equip" then
			function ev.onEquip(player, item, s, isCheck)
				if not isCheck then
					addEvent(function(cid) local p = Player(cid) if p then folgaotBonusLendario(p) end end, 100, player:getId())
				end
				return true
			end
			ev:level(LENDARIOS.level)
			for i, v in ipairs(vocs) do
				ev:vocation(v, true, i == #vocs)
			end
		else
			function ev.onDeEquip(player, item, s, isCheck)
				addEvent(function(cid) local p = Player(cid) if p then folgaotBonusLendario(p) end end, 100, player:getId())
				return true
			end
		end
		ev:slot(slot)
		ev:id(id)
		ev:register()
	end
end

do
	local porId = {}
	for _, s in pairs(LENDARIOS_SETS) do
		for _, p in ipairs(s.pecas) do
			porId[p.id] = porId[p.id] or {slot = SLOT[p.slot] or "hand", vocs = {}}
			for _, v in ipairs(s.voc) do
				table.insert(porId[p.id].vocs, v)
			end
		end
	end
	for id, d in pairs(porId) do
		registrarEquip(id, d.slot, d.vocs)
	end
end

-- varinhas lendarias
local function varinha(id, mana, minimo, maximo, elemento, vocs)
	local w = Weapon(WEAPON_WAND)
	w:id(id)
	w:level(LENDARIOS.level)
	w:mana(mana)
	w:damage(minimo, maximo)
	w:element(elemento)
	for i, v in ipairs(vocs) do
		w:vocation(v, true, i == #vocs)
	end
	w:register()
end
varinha(54090, 25, 210, 270, "energy", {"Sorcerer", "Master Sorcerer"})
varinha(54091, 25, 210, 270, "ice", {"Druid", "Elder Druid"})

-- ------------------------------------------------------------------ bonus do set completo
local SUBID = 8640
local bonus = Condition(CONDITION_ATTRIBUTES)
bonus:setParameter(CONDITION_PARAM_SUBID, SUBID)
bonus:setParameter(CONDITION_PARAM_TICKS, -1)
bonus:setParameter(CONDITION_PARAM_STAT_MAXHITPOINTSPERCENT, 100 + LENDARIOS.bonusVida)
bonus:setParameter(CONDITION_PARAM_STAT_MAXMANAPOINTSPERCENT, 100 + LENDARIOS.bonusMana)

function folgaotSetCompleto(player)
	for chave, s in pairs(LENDARIOS_SETS) do
		local ok = true
		for _, p in ipairs(s.pecas) do
			local slot = SLOT[p.slot] and ({head = CONST_SLOT_HEAD, armor = CONST_SLOT_ARMOR, legs = CONST_SLOT_LEGS, feet = CONST_SLOT_FEET})[SLOT[p.slot]]
			if slot then
				local item = player:getSlotItem(slot)
				if not item or item:getId() ~= p.id then
					ok = false
					break
				end
			end
		end
		if ok then
			return chave, s
		end
	end
	return nil
end

function folgaotBonusLendario(player)
	local chave, s = folgaotSetCompleto(player)
	local tem = player:getCondition(CONDITION_ATTRIBUTES, CONDITIONID_COMBAT, SUBID)
	if chave and not tem then
		player:addCondition(bonus)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Lendario] %s completo: +%d%% de vida e mana!", s.nome, LENDARIOS.bonusVida))
		player:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
	elseif not chave and tem then
		player:removeCondition(CONDITION_ATTRIBUTES, CONDITIONID_COMBAT, SUBID)
	end
end

local login = CreatureEvent("FolgaOtLendariosLogin")
function login.onLogin(player)
	addEvent(function(cid) local p = Player(cid) if p then folgaotBonusLendario(p) end end, 1000, player:getId())
	return true
end
login:register()
