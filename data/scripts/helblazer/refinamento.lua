--[[
	FolgaOt - refinamento de equipamento (+1 ate +10)
	  !refinar               mostra os itens equipados, o nivel de cada um, a chance e o preco
	  !refinar <parte>       tenta refinar: arma, escudo, elmo, armadura, calca, bota
	Precisa estar em protection zone. Paga em gold (mochila + banco).
	Cada nivel soma: arma +1 ataque; escudo +1 defesa; elmo/armadura/calca/bota +1 armadura nos niveis impares (+5 no +10).
	Ate +5 a falha so gasta o gold; do +6 em diante a falha volta 1 nivel. VIP tem +5% de chance.
	Funciona junto com a raridade (Raro/Epico/Lendario): o bonus soma ao do item.
]]

REFINO = {
	max = 10,
	chance = {100, 90, 80, 65, 50, 40, 30, 20, 12, 7}, -- para chegar em +1 ... +10
	precoBase = 10000, -- preco = precoBase * nivel^2 (nivel que vai tentar)
	bonusVip = 5,
	voltaAPartirDe = 6, -- falha no +6 ou mais volta 1 nivel
}

local PARTES = {
	arma = CONST_SLOT_LEFT, escudo = CONST_SLOT_RIGHT, elmo = CONST_SLOT_HEAD,
	armadura = CONST_SLOT_ARMOR, calca = CONST_SLOT_LEGS, bota = CONST_SLOT_FEET,
}
local ORDEM = {"arma", "escudo", "elmo", "armadura", "calca", "bota"}

local function ehEscudo(item)
	local it = ItemType(item:getId())
	return it:getWeaponType() == WEAPON_SHIELD
end

-- arma e escudo podem estar em qualquer uma das maos
local function itemDa(player, parte)
	if parte == "arma" or parte == "escudo" then
		for _, s in ipairs({CONST_SLOT_LEFT, CONST_SLOT_RIGHT}) do
			local item = player:getSlotItem(s)
			if item and ehEscudo(item) == (parte == "escudo") then
				return item
			end
		end
		return nil
	end
	return player:getSlotItem(PARTES[parte])
end

local function nivelDe(item)
	return tonumber(item:getCustomAttribute("refino")) or 0
end

-- bonus total de um nivel, por atributo
local function bonusDe(it, nivel)
	if it:getAttack() > 0 then
		return {attack = nivel}
	elseif it:getHitChance() > 0 then
		return {hitchance = nivel}
	elseif it:getDefense() > 0 and it:getArmor() == 0 then
		return {defense = nivel}
	elseif it:getArmor() > 0 then
		return {armor = math.ceil(nivel / 2)}
	end
	return nil
end

local ATRIB = {hitchance = ITEM_ATTRIBUTE_HITCHANCE, attack = ITEM_ATTRIBUTE_ATTACK, defense = ITEM_ATTRIBUTE_DEFENSE, armor = ITEM_ATTRIBUTE_ARMOR}
local BASE = {hitchance = "getHitChance", attack = "getAttack", defense = "getDefense", armor = "getArmor"}

local function atual(item, it, chave)
	if item:hasAttribute(ATRIB[chave]) then
		return item:getAttribute(ATRIB[chave])
	end
	return it[BASE[chave]](it)
end

local function podeRefinar(item)
	if not item or item:isContainer() then
		return false
	end
	local it = ItemType(item:getId())
	return not it:isStackable() and bonusDe(it, 1) ~= nil
end

-- troca o item do nivel 'de' para o nivel 'para'
local function aplicar(item, de, para)
	local it = ItemType(item:getId())
	local antes, depois = bonusDe(it, de), bonusDe(it, para)
	for chave, v in pairs(depois) do
		item:setAttribute(ATRIB[chave], atual(item, it, chave) - (antes[chave] or 0) + v)
	end
	local nome = item:hasAttribute(ITEM_ATTRIBUTE_NAME) and item:getAttribute(ITEM_ATTRIBUTE_NAME) or it:getName()
	nome = nome:gsub(" %+%d+$", "")
	if para > 0 then
		item:setAttribute(ITEM_ATTRIBUTE_NAME, nome .. " +" .. para)
		item:setCustomAttribute("refino", para)
	else
		if nome == it:getName() then
			item:removeAttribute(ITEM_ATTRIBUTE_NAME)
		else
			item:setAttribute(ITEM_ATTRIBUTE_NAME, nome)
		end
		item:removeCustomAttribute("refino")
	end
end

local function chancePara(player, nivel)
	local c = REFINO.chance[nivel] or 0
	if helblazerEhVip and helblazerEhVip(player) then
		c = math.min(100, c + REFINO.bonusVip)
	end
	return c
end

local function fmt(n)
	local s = tostring(n):reverse():gsub("(%d%d%d)", "%1."):reverse()
	return (s:gsub("^%.", ""))
end

local function textoBonus(it, nivel)
	local b = bonusDe(it, nivel) or {}
	local nomes = {hitchance = "% de acerto", attack = "ataque", defense = "defesa", armor = "armadura"}
	for k, v in pairs(b) do
		return string.format(k == "hitchance" and "+%d%s" or "+%d %s", v, nomes[k])
	end
	return ""
end

local cmd = TalkAction("!refinar")
function cmd.onSay(player, words, param)
	local parte = param:lower():gsub("^%s+", ""):gsub("%s+$", "")
	if parte == "" then
		local linhas = {"Refinamento do FolgaOt (+1 ate +10)", ""}
		for _, nome in ipairs(ORDEM) do
			local item = itemDa(player, nome)
			if podeRefinar(item) then
				local n = nivelDe(item)
				local it = ItemType(item:getId())
				if n >= REFINO.max then
					linhas[#linhas + 1] = string.format("%s: %s (+%d, maximo) %s", nome, it:getName(), n, textoBonus(it, n))
				else
					linhas[#linhas + 1] = string.format("%s: %s (+%d) -> +%d: %d%% de chance, %s gp, fica %s", nome, it:getName(), n, n + 1,
						chancePara(player, n + 1), fmt(REFINO.precoBase * (n + 1) ^ 2), textoBonus(it, n + 1))
				end
			else
				linhas[#linhas + 1] = nome .. ": nada que de para refinar"
			end
		end
		linhas[#linhas + 1] = ""
		linhas[#linhas + 1] = "Refinar: !refinar arma (ou escudo, elmo, armadura, calca, bota). So em protection zone."
		linhas[#linhas + 1] = "Ate +5 a falha so gasta o gold; do +6 em diante a falha volta 1 nivel. VIP: +5% de chance."
		linhas[#linhas + 1] = "Arma: +1 ataque por nivel (arco e besta: +1% de acerto; wand e rod nao refinam). Escudo: +1 defesa por nivel. Elmo, armadura, calca e bota: +1 armadura nos niveis impares (+5 no +10)."
		player:showTextDialog(1950, table.concat(linhas, "\n"))
		return false
	end

	if not PARTES[parte] then
		player:sendCancelMessage("Use: !refinar arma, escudo, elmo, armadura, calca ou bota.")
		return false
	end
	if not Tile(player:getPosition()):hasFlag(TILESTATE_PROTECTIONZONE) then
		player:sendCancelMessage("Voce so pode refinar dentro de uma protection zone.")
		return false
	end
	local item = itemDa(player, parte)
	if not podeRefinar(item) then
		player:sendCancelMessage("Equipe um item que de para refinar nesse lugar (" .. parte .. ").")
		return false
	end
	local n = nivelDe(item)
	if n >= REFINO.max then
		player:sendCancelMessage("Esse item ja esta no refinamento maximo (+" .. REFINO.max .. ").")
		return false
	end
	local alvo = n + 1
	local preco = REFINO.precoBase * alvo ^ 2
	if not player:removeTotalMoney(preco) then
		player:sendCancelMessage(string.format("Voce precisa de %s gp (mochila + banco) para tentar o +%d.", fmt(preco), alvo))
		return false
	end
	local pos = player:getPosition()
	if math.random(100) <= chancePara(player, alvo) then
		aplicar(item, n, alvo)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Refino] Sucesso! %s agora e +%d (%s).", ItemType(item:getId()):getName(), alvo, textoBonus(ItemType(item:getId()), alvo)))
		pos:sendMagicEffect(alvo >= 8 and CONST_ME_FIREWORK_YELLOW or CONST_ME_MAGIC_GREEN)
		if alvo >= 8 then
			Game.broadcastMessage(string.format("[Refino] %s refinou um %s para +%d!", player:getName(), ItemType(item:getId()):getName(), alvo), MESSAGE_STATUS_WARNING)
		end
	elseif alvo >= REFINO.voltaAPartirDe then
		aplicar(item, n, n - 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Refino] Falhou... o item voltou para +%d.", n - 1))
		pos:sendMagicEffect(CONST_ME_BLOCKHIT)
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Refino] Falhou! O item continua +%d. Tente de novo.", n))
		pos:sendMagicEffect(CONST_ME_POFF)
	end
	return false
end
cmd:separator(" ")
cmd:register()
