--[[
	FolgaOt - Store de FolgaCoins e LootFOC

	!store                    mostra o que esta a venda por FOC
	!store comprar lootfoc    compra a LootFOC (450 FOC)

	LootFOC: uma bolsa com desenho proprio (item 57360, saco medieval vermelho e preto com o F dourado do FolgaOt;
	sprite em cliente/folgaot_sprites, posto no cliente pelo tools/sprite_item_novo.py) com action id 47600, que NAO PESA.
	O Tibia 8.60 mostra no maximo 255 espacos por bolsa, entao a LootFOC vem com 3 paginas dentro dela
	(bolsas "LootFOC pagina 2/3/4", tambem sem peso): 252 + 3 x 255 = 1.017 espacos no total. Com ela no inventario, os itens da lista do !autoloot vao direto para ela.
	Para vender o loot, va a um NPC: a janela de troca enxerga os itens dentro da LootFOC.
	O peso zero e os 255 espacos sao feitos no servidor (src/container.h, LOOTFOC_ACTIONID).
]]

LOOTFOC = {
	preco = 450,       -- FOC
	itemId = 57360,    -- mochila LootFOC (desenho proprio do FolgaOt)
	itemAntigo = 5801, -- jewelled backpack: as LootFOCs antigas viram a mochila nova ao logar
	actionId = 47600,  -- igual ao LOOTFOC_ACTIONID do servidor
	paginas = 3,       -- bolsas extras dentro da LootFOC (cada uma com 255 espacos)
}

local function ehPagina(item)
	return item and item:isContainer() and item:getActionId() == LOOTFOC.actionId
end

-- Paginas que estao dentro da LootFOC principal
function helblazerPaginasLootFoc(bolsa)
	local lista = {}
	for i = 0, bolsa:getSize() - 1 do
		local item = bolsa:getItem(i)
		if ehPagina(item) then
			lista[#lista + 1] = item
		end
	end
	return lista
end

local function novaPagina(n)
	local p = Game.createItem(LOOTFOC.itemId, 1)
	if not p then
		return nil
	end
	p:setActionId(LOOTFOC.actionId)
	p:setAttribute(ITEM_ATTRIBUTE_NAME, "LootFOC pagina " .. n)
	p:setAttribute(ITEM_ATTRIBUTE_ARTICLE, "a")
	p:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Pagina " .. n .. " da sua LootFOC: nao pesa e recebe o autoloot quando a anterior enche.")
	return p
end

-- Completa as paginas de uma LootFOC (as compradas antes das paginas ganham elas aqui)
function helblazerGarantirPaginasLootFoc(bolsa)
	local tem = #helblazerPaginasLootFoc(bolsa)
	for n = tem + 2, LOOTFOC.paginas + 1 do
		if bolsa:getEmptySlots(false) < 1 then
			break
		end
		local p = novaPagina(n)
		if not p or bolsa:addItemEx(p) ~= RETURNVALUE_NOERROR then
			if p then
				p:remove()
			end
			break
		end
	end
end

-- Guarda um item na LootFOC: primeiro na principal, depois nas paginas. Devolve true se coube.
function helblazerGuardarNaLootFoc(bolsa, item)
	helblazerGarantirPaginasLootFoc(bolsa)
	local destinos = {bolsa}
	for _, p in ipairs(helblazerPaginasLootFoc(bolsa)) do
		destinos[#destinos + 1] = p
	end
	for _, d in ipairs(destinos) do
		if d:addItemEx(item) == RETURNVALUE_NOERROR then
			return true
		end
	end
	return false
end

-- Procura a LootFOC no inventario do jogador (dentro de mochilas tambem)
function helblazerAcharLootFoc(player)
	local function procurar(container, prof)
		if prof > 5 then
			return nil
		end
		for i = 0, container:getSize() - 1 do
			local item = container:getItem(i)
			if item and item:isContainer() then
				if item:getActionId() == LOOTFOC.actionId then
					return item
				end
				local achou = procurar(item, prof + 1)
				if achou then
					return achou
				end
			end
		end
		return nil
	end
	for slot = CONST_SLOT_HEAD, CONST_SLOT_AMMO do
		local item = player:getSlotItem(slot)
		if item and item:isContainer() then
			if item:getActionId() == LOOTFOC.actionId then
				return item
			end
			local achou = procurar(item, 1)
			if achou then
				return achou
			end
		end
	end
	return nil
end

function helblazerCriarLootFoc()
	local bolsa = Game.createItem(LOOTFOC.itemId, 1)
	if not bolsa then
		return nil
	end
	bolsa:setActionId(LOOTFOC.actionId)
	bolsa:setAttribute(ITEM_ATTRIBUTE_NAME, "LootFOC")
	bolsa:setAttribute(ITEM_ATTRIBUTE_ARTICLE, "a")
	bolsa:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Bolsa magica do FolgaOt: nao pesa e guarda o seu autoloot (1.017 espacos em 4 paginas).")
	helblazerGarantirPaginasLootFoc(bolsa)
	return bolsa
end

-- LootFOCs antigas (jewelled backpack) viram a mochila nova, com tudo dentro
local function trocarAparencia(bolsa)
	if bolsa:getId() == LOOTFOC.itemAntigo then
		bolsa:transform(LOOTFOC.itemId)
	end
	for _, p in ipairs(helblazerPaginasLootFoc(bolsa)) do
		if p:getId() == LOOTFOC.itemAntigo then
			p:transform(LOOTFOC.itemId)
		end
	end
end

local trocar = CreatureEvent("FolgaOtLootFocAparencia")
function trocar.onLogin(player)
	local bolsa = helblazerAcharLootFoc(player)
	if bolsa then
		trocarAparencia(bolsa)
	end
	return true
end
trocar:register()

local store = TalkAction("!store")

function store.onSay(player, words, param)
	local args = param:lower():gsub("^%s+", ""):gsub("%s+$", "")
	local foc = Loja.getCoins(player:getAccountId())
	if args == "comprar lootfoc" then
		if foc < LOOTFOC.preco then
			player:sendCancelMessage(string.format("A LootFOC custa %d FOC e voce tem %d.", LOOTFOC.preco, foc))
			return false
		end
		local bolsa = helblazerCriarLootFoc()
		if not bolsa then
			player:sendCancelMessage("Nao foi possivel criar a LootFOC. Avise um GM.")
			return false
		end
		if player:addItemEx(bolsa) ~= RETURNVALUE_NOERROR then
			bolsa:remove()
			player:sendCancelMessage("Voce nao tem espaco para a LootFOC. Libere um espaco e tente de novo.")
			return false
		end
		Loja.removeCoins(player:getAccountId(), LOOTFOC.preco)
		player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(
			"Voce comprou a LootFOC por %d FOC! Ela nao pesa e recebe os itens do !autoloot. Para vender o loot, va a um NPC.", LOOTFOC.preco))
		return false
	end

	player:showTextDialog(LOOTFOC.itemId, table.concat({
		"Store FolgaOt - pague com FolgaCoins (FOC)",
		"No OTClient FolgaOt use o botao Store: tem tudo isto e mais (XP Boost, bencaos, pocoes).",
		string.format("Voce tem %d FOC.", foc),
		"",
		string.format("LootFOC - %d FOC", LOOTFOC.preco),
		"  Bolsa que nao pesa, com 1.017 espacos (4 paginas). Recebe os itens do !autoloot.",
		"  Comprar: !store comprar lootfoc",
		"",
		"VIP - 30 dias = 30 FOC, 90 dias = 80 FOC (cidades VIP, +XP, +raridade, barco gratis)",
		"  Ver: !vip | Comprar: !vip comprar 30",
		"",
		"Montarias - de 15 a 120 FOC",
		"  Ver: !montarias loja | Comprar: !montaria comprar <nome>",
	}, "\n"))
	return false
end

store:separator(" ")
store:register()
