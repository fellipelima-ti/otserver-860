--[[
	FolgaOt - Itens com raridade
	Cada equipamento que cai de um monstro pode virar Raro, Epico ou Lendario, com bonus de
	verdade (armadura, ataque, defesa...) e nome/descricao proprios. Funciona em qualquer cliente
	(aparece no look). A chance pode ser multiplicada por eventos (HELBLAZER_RARIDADE.multiplicador).
]]

HELBLAZER_RARIDADE = {
	-- chance em % por equipamento dropado
	chances = {
		{nome = "Lendario", chance = 0.5},
		{nome = "Epico",    chance = 2.5},
		{nome = "Raro",     chance = 8},
	},
	-- bonus somados aos valores normais do item
	bonus = {
		Raro     = {armor = 1, attack = 2, defense = 1, hitchance = 3},
		Epico    = {armor = 2, attack = 4, defense = 2, hitchance = 6},
		Lendario = {armor = 3, attack = 6, defense = 3, hitchance = 10, extradefense = 1},
	},
	cor = {Raro = "azul", Epico = "roxo", Lendario = "dourado"},
	multiplicador = 1, -- eventos (ex.: Noite da Lua Vermelha) aumentam isto
	anunciarLendario = true, -- avisa o servidor inteiro quando cai um Lendario
}

local function sortearRaridade(dono)
	local m = HELBLAZER_RARIDADE.multiplicador or 1
	if dono and helblazerEhVip and helblazerEhVip(dono) then
		m = m * (HELBLAZER_VIP.bonusRaridade or 1)
	end
	local r = math.random() * 100
	local acumulado = 0
	for _, c in ipairs(HELBLAZER_RARIDADE.chances) do
		acumulado = acumulado + c.chance * m
		if r < acumulado then
			return c.nome
		end
	end
	return nil
end

-- Equipamento que pode ter raridade: tem armadura, ataque ou defesa e nao empilha
local function podeTerRaridade(item)
	if item:isContainer() or item:hasAttribute(ITEM_ATTRIBUTE_NAME) then
		return false
	end
	local it = ItemType(item:getId())
	if it:isStackable() then
		return false
	end
	return it:getArmor() > 0 or it:getAttack() > 0 or it:getDefense() > 0
end

-- Aplica a raridade no item. Devolve o texto dos bonus ou nil.
function helblazerAplicarRaridade(item, raridade)
	local it = ItemType(item:getId())
	local b = HELBLAZER_RARIDADE.bonus[raridade]
	if not b then
		return nil
	end
	local partes = {}
	if it:getArmor() > 0 and b.armor then
		item:setAttribute(ITEM_ATTRIBUTE_ARMOR, it:getArmor() + b.armor)
		partes[#partes + 1] = "+" .. b.armor .. " armadura"
	end
	if it:getAttack() > 0 and b.attack then
		item:setAttribute(ITEM_ATTRIBUTE_ATTACK, it:getAttack() + b.attack)
		partes[#partes + 1] = "+" .. b.attack .. " ataque"
		if it:getHitChance() > 0 and b.hitchance then
			item:setAttribute(ITEM_ATTRIBUTE_HITCHANCE, it:getHitChance() + b.hitchance)
			partes[#partes + 1] = "+" .. b.hitchance .. "% acerto"
		end
	end
	if it:getDefense() > 0 and b.defense then
		item:setAttribute(ITEM_ATTRIBUTE_DEFENSE, it:getDefense() + b.defense)
		partes[#partes + 1] = "+" .. b.defense .. " defesa"
		if b.extradefense then
			item:setAttribute(ITEM_ATTRIBUTE_EXTRADEFENSE, it:getExtraDefense() + b.extradefense)
			partes[#partes + 1] = "+" .. b.extradefense .. " defesa extra"
		end
	end
	if #partes == 0 then
		return nil
	end
	local texto = table.concat(partes, ", ")
	item:setAttribute(ITEM_ATTRIBUTE_NAME, string.format("%s [%s]", it:getName(), raridade))
	item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, string.format("Item %s do FolgaOt (%s).", raridade, texto))
	return texto
end

local function percorrer(container, lista)
	for i = container:getSize() - 1, 0, -1 do
		local item = container:getItem(i)
		if item then
			if item:isContainer() then
				percorrer(item, lista)
			elseif podeTerRaridade(item) then
				lista[#lista + 1] = item
			end
		end
	end
end

-- Roda depois do loot normal (indice 0) e antes do autoloot (indice 10)
local raridade = EventCallback

raridade.onDropLoot = function(monster, corpse)
	local itens = {}
	percorrer(corpse, itens)
	if #itens == 0 then
		return
	end
	local dono = Player(corpse:getCorpseOwner())
	for _, item in ipairs(itens) do
		local r = sortearRaridade(dono)
		if r then
			local texto = helblazerAplicarRaridade(item, r)
			if texto then
				local nome = item:getName()
				if dono then
					dono:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Raridade] Caiu um item %s: %s (%s)!", r:upper(), nome, texto))
				end
				if r ~= "Raro" then
					db.query(string.format("INSERT INTO `folgaot_raros` (`quando`, `player_id`, `item`, `raridade`, `monstro`) VALUES (%d, %d, %s, %s, %s)",
						os.time(), dono and dono:getGuid() or 0, db.escapeString(nome), db.escapeString(r), db.escapeString(monster:getName())))
				end
				if r == "Lendario" and HELBLAZER_RARIDADE.anunciarLendario then
					Game.broadcastMessage(string.format("[FolgaOt] %s encontrou um item LENDARIO: %s!", dono and dono:getName() or "Alguem", nome), MESSAGE_STATUS_WARNING)
				end
				corpse:getPosition():sendMagicEffect(r == "Lendario" and CONST_ME_FIREWORK_YELLOW or (r == "Epico" and CONST_ME_FIREWORK_RED or CONST_ME_FIREWORK_BLUE))
			end
		end
	end
end

raridade:register(5)

-- registro dos Epicos e Lendarios (painel da equipe no site)
local instalar = GlobalEvent("FolgaOtRaridadeInstalar")
function instalar.onStartup()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_raros` (`id` int NOT NULL AUTO_INCREMENT, `quando` int NOT NULL,
		`player_id` int NOT NULL DEFAULT 0, `item` varchar(100) NOT NULL, `raridade` varchar(20) NOT NULL,
		`monstro` varchar(60) NOT NULL DEFAULT '', PRIMARY KEY (`id`), KEY (`quando`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
	return true
end
instalar:register()
