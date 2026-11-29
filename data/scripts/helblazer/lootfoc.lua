--[[
	FolgaOt - Store de FolgaCoins e LootFOC

	!store                    mostra o que esta a venda por FOC
	!store comprar lootfoc    compra a LootFOC (450 FOC)

	LootFOC: uma bolsa (jewelled backpack com action id 47600) que NAO PESA, com o que tiver dentro,
	e tem 255 espacos. Com ela no inventario, os itens da lista do !autoloot vao direto para ela.
	Para vender o loot, va a um NPC: a janela de troca enxerga os itens dentro da LootFOC.
	O peso zero e os 255 espacos sao feitos no servidor (src/container.h, LOOTFOC_ACTIONID).
]]

LOOTFOC = {
	preco = 450,       -- FOC
	itemId = 5801,     -- jewelled backpack (aparencia)
	actionId = 47600,  -- igual ao LOOTFOC_ACTIONID do servidor
}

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
	bolsa:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Bolsa magica do FolgaOt: nao pesa e guarda o seu autoloot (255 espacos).")
	return bolsa
end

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
		"  Bolsa que nao pesa, com 255 espacos. Recebe os itens do !autoloot.",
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
