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
	stPedras = 48470, -- pedras de protecao (Store, passe de temporada)
	stPergaminhos = 48471, -- pergaminhos de transferencia
}

function folgaotRefinoCargas(player, tipo)
	return math.max(0, player:getStorageValue(tipo == "pedra" and REFINO.stPedras or REFINO.stPergaminhos))
end

function folgaotRefinoDarCargas(player, tipo, n)
	local st = tipo == "pedra" and REFINO.stPedras or REFINO.stPergaminhos
	player:setStorageValue(st, folgaotRefinoCargas(player, tipo) + n)
end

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
	local protegido = false
	for _, w in ipairs({" protegido", " proteger", " pedra"}) do
		if parte:sub(-#w) == w then
			protegido = true
			parte = parte:sub(1, -#w - 1)
		end
	end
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
		linhas[#linhas + 1] = string.format("Pedras de protecao: %d (use: !refinar arma protegido; do +6 em diante, se falhar, a pedra e gasta e o item NAO volta).", folgaotRefinoCargas(player, "pedra"))
		linhas[#linhas + 1] = string.format("Pergaminhos de transferencia: %d (passa o refino e a raridade de um item velho da mochila para o novo equipado: !transferir armadura).", folgaotRefinoCargas(player, "pergaminho"))
		linhas[#linhas + 1] = "Pedras e pergaminhos: Store (Servicos) e passe de temporada (!passe)."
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
	if protegido and folgaotRefinoCargas(player, "pedra") <= 0 then
		player:sendCancelMessage("Voce nao tem pedra de protecao. Compre na Store (Servicos) ou ganhe no passe de temporada.")
		return false
	end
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
	elseif alvo >= REFINO.voltaAPartirDe and protegido then
		folgaotRefinoDarCargas(player, "pedra", -1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Refino] Falhou, mas a pedra de protecao segurou: o item continua +%d. (pedras: %d)", n, folgaotRefinoCargas(player, "pedra")))
		pos:sendMagicEffect(CONST_ME_MAGIC_BLUE)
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

-- ------------------------------------------------------------------ transferencia
-- !transferir <parte>: o item NOVO equipado recebe o refino e a raridade de um item VELHO do mesmo tipo
-- que esteja na mochila principal (o de maior refino). O item velho some. Gasta 1 pergaminho de transferencia.
local function tipoDe(it)
	if it:getWeaponType() == WEAPON_SHIELD then
		return "escudo"
	elseif it:getAttack() > 0 or it:getHitChance() > 0 then
		return "arma"
	end
	local s = it:getSlotPosition()
	if bit.band(s, SLOTP_HEAD) ~= 0 then return "elmo" end
	if bit.band(s, SLOTP_ARMOR) ~= 0 then return "armadura" end
	if bit.band(s, SLOTP_LEGS) ~= 0 then return "calca" end
	if bit.band(s, SLOTP_FEET) ~= 0 then return "bota" end
	return nil
end

local function raridadeDe(item)
	local nome = item:hasAttribute(ITEM_ATTRIBUTE_NAME) and item:getAttribute(ITEM_ATTRIBUTE_NAME) or ""
	return nome:match("%[(%a+)%]")
end

local function ajuda(player)
	player:showTextDialog(1950, table.concat({
		"Transferencia de refino e raridade",
		"",
		"1. Equipe o item NOVO (arma, escudo, elmo, armadura, calca ou bota).",
		"2. Deixe o item VELHO (com refino ou raridade) na mochila principal, fora de bolsas.",
		"3. Diga !transferir arma (ou escudo, elmo, armadura, calca, bota) dentro de uma protection zone.",
		"",
		"O refino (+N) e a raridade (Raro, Epico, Lendario) passam para o item novo e o item velho some.",
		"O item novo precisa ser do mesmo tipo e nao pode ter refino nem raridade.",
		string.format("Gasta 1 pergaminho de transferencia (voce tem %d). Store (Servicos) ou passe de temporada.", folgaotRefinoCargas(player, "pergaminho")),
	}, "\n"))
end

local transf = TalkAction("!transferir")
function transf.onSay(player, words, param)
	local tipo = param:lower():gsub("^%s+", ""):gsub("%s+$", "")
	if not PARTES[tipo] then
		ajuda(player)
		return false
	end
	if not Tile(player:getPosition()):hasFlag(TILESTATE_PROTECTIONZONE) then
		player:sendCancelMessage("Voce so pode transferir dentro de uma protection zone.")
		return false
	end
	local novo = itemDa(player, tipo)
	if not novo or not podeRefinar(novo) then
		player:sendCancelMessage("Equipe o item novo (" .. tipo .. ") que vai receber a transferencia.")
		return false
	end
	if nivelDe(novo) > 0 or raridadeDe(novo) then
		player:sendCancelMessage("O item novo ja tem refino ou raridade.")
		return false
	end
	local velho
	local bolsa = player:getSlotItem(CONST_SLOT_BACKPACK)
	if bolsa and bolsa:isContainer() then
		for i = 0, bolsa:getSize() - 1 do
			local it = bolsa:getItem(i)
			if it and podeRefinar(it) and tipoDe(ItemType(it:getId())) == tipo and (nivelDe(it) > 0 or raridadeDe(it)) then
				if not velho or nivelDe(it) > nivelDe(velho) then
					velho = it
				end
			end
		end
	end
	if not velho then
		player:sendCancelMessage("Nao achei na mochila principal um item velho do tipo " .. tipo .. " com refino ou raridade.")
		return false
	end
	local n, rar = nivelDe(velho), raridadeDe(velho)
	if folgaotRefinoCargas(player, "pergaminho") <= 0 then
		player:sendCancelMessage("Voce nao tem pergaminho de transferencia. Compre na Store (Servicos) ou ganhe no passe de temporada.")
		return false
	end
	folgaotRefinoDarCargas(player, "pergaminho", -1)
	local nomeVelho = velho:getName()
	if rar and helblazerAplicarRaridade then
		helblazerAplicarRaridade(novo, rar)
	end
	if n > 0 then
		aplicar(novo, 0, n)
	end
	velho:remove()
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Refino] Transferencia feita: %s agora e %s. (%s foi consumido)", ItemType(novo:getId()):getName(), novo:getName(), nomeVelho))
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	return false
end
transf:separator(" ")
transf:register()
