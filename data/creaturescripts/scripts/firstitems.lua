-- FolgaOt: set de inicio por vocacao (primeiro login do personagem)
-- equipados: {item, slot[, quantidade]}; mochila: {item, quantidade}
-- (cabe na capacidade do level 8: 470 oz; o que passar disso nao entra)
local COMUM = {{2120, 1}, {2554, 1}, {2789, 20}, {2152, 2}} -- rope, shovel, brown mushroom, platinum coin

local SETS = {
	[1] = { -- sorcerer
		equipar = {{8820, CONST_SLOT_HEAD}, {8819, CONST_SLOT_ARMOR}, {2649, CONST_SLOT_LEGS}, {2643, CONST_SLOT_FEET},
			{2190, CONST_SLOT_LEFT}, {2175, CONST_SLOT_RIGHT}},
		mochila = {{7620, 20}, {7618, 5}},
	},
	[2] = { -- druid
		equipar = {{8820, CONST_SLOT_HEAD}, {8819, CONST_SLOT_ARMOR}, {2649, CONST_SLOT_LEGS}, {2643, CONST_SLOT_FEET},
			{2182, CONST_SLOT_LEFT}, {2175, CONST_SLOT_RIGHT}},
		mochila = {{7620, 20}, {7618, 5}},
	},
	[3] = { -- paladin
		equipar = {{2460, CONST_SLOT_HEAD}, {2465, CONST_SLOT_ARMOR}, {2478, CONST_SLOT_LEGS}, {2643, CONST_SLOT_FEET},
			{2456, CONST_SLOT_LEFT}, {2544, CONST_SLOT_AMMO, 100}},
		mochila = {{7618, 10}, {7620, 10}, {2389, 3}},
	},
	[4] = { -- knight
		equipar = {{2460, CONST_SLOT_HEAD}, {2465, CONST_SLOT_ARMOR}, {2478, CONST_SLOT_LEGS}, {2643, CONST_SLOT_FEET},
			{2376, CONST_SLOT_LEFT}, {2525, CONST_SLOT_RIGHT}},
		mochila = {{7618, 20}, {2428, 1}},
	},
}

function onLogin(player)
	if player:getLastLoginSaved() ~= 0 then
		return true
	end
	local voc = player:getVocation():getId()
	if voc > 4 then
		voc = voc - 4 -- promovidos (nao deveria acontecer no primeiro login, mas por garantia)
	end
	local set = SETS[voc]
	if not set then
		-- sem vocacao (Rookgaard): o kit de sempre
		player:addItem(2050, 1)
		player:addItem(2382, 1)
		player:addItem(player:getSex() == 0 and 2651 or 2650, 1)
		player:addItem(ITEM_BAG, 1):addItem(2674, 1)
		return true
	end
	for _, e in ipairs(set.equipar) do
		if not player:getSlotItem(e[2]) then
			player:addItem(e[1], e[3] or 1, true, 1, e[2])
		end
	end
	local mochila = player:getSlotItem(CONST_SLOT_BACKPACK)
	if not mochila then
		mochila = player:addItem(1988, 1, true, 1, CONST_SLOT_BACKPACK)
	end
	if mochila then
		for _, lista in ipairs({COMUM, set.mochila}) do
			for _, e in ipairs(lista) do
				mochila:addItem(e[1], e[2])
			end
		end
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Bem-vindo ao FolgaOt! Voce recebeu o set de inicio da sua vocacao.")
	return true
end
