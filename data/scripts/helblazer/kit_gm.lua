--[[
	FolgaOt - /kit (so o grupo God)
	/kit            da o kit para voce mesmo
	/kit Nome       da o kit para outro jogador online

	O kit: gold no banco, set completo da vocacao (equipado) e uma mochila com pocoes e runas.
	Os itens sao escolhidos pelo nome; o que nao existir no servidor e pulado.
]]

local GOLD_NO_BANCO = 10000000 -- 10kk

local SETS = {
	-- 1 sorcerer, 2 druid, 3 paladin, 4 knight (vale para as promocoes)
	[1] = {
		{CONST_SLOT_HEAD, "hat of the mad"}, {CONST_SLOT_ARMOR, "focus cape"}, {CONST_SLOT_LEGS, "lightning legs"},
		{CONST_SLOT_FEET, "boots of haste"}, {CONST_SLOT_LEFT, "wand of inferno"}, {CONST_SLOT_RIGHT, "spellbook of mind control"},
		{CONST_SLOT_NECKLACE, "stone skin amulet"}, {CONST_SLOT_RING, "might ring"},
	},
	[2] = {
		{CONST_SLOT_HEAD, "hat of the mad"}, {CONST_SLOT_ARMOR, "focus cape"}, {CONST_SLOT_LEGS, "terra legs"},
		{CONST_SLOT_FEET, "boots of haste"}, {CONST_SLOT_LEFT, "hailstorm rod"}, {CONST_SLOT_RIGHT, "spellbook of mind control"},
		{CONST_SLOT_NECKLACE, "stone skin amulet"}, {CONST_SLOT_RING, "might ring"},
	},
	[3] = {
		{CONST_SLOT_HEAD, "royal helmet"}, {CONST_SLOT_ARMOR, "paladin armor"}, {CONST_SLOT_LEGS, "knight legs"},
		{CONST_SLOT_FEET, "boots of haste"}, {CONST_SLOT_LEFT, "royal crossbow"}, {CONST_SLOT_AMMO, "infernal bolt", 100},
		{CONST_SLOT_NECKLACE, "stone skin amulet"}, {CONST_SLOT_RING, "might ring"},
	},
	[4] = {
		{CONST_SLOT_HEAD, "demon helmet"}, {CONST_SLOT_ARMOR, "magic plate armor"}, {CONST_SLOT_LEGS, "golden legs"},
		{CONST_SLOT_FEET, "boots of haste"}, {CONST_SLOT_LEFT, "magic sword"}, {CONST_SLOT_RIGHT, "mastermind shield"},
		{CONST_SLOT_NECKLACE, "stone skin amulet"}, {CONST_SLOT_RING, "might ring"},
	},
}

local MOCHILA = {
	[1] = {{"great mana potion", 100}, {"sudden death rune", 100}, {"great fireball rune", 100}},
	[2] = {{"great mana potion", 100}, {"ultimate healing rune", 100}, {"avalanche rune", 100}},
	[3] = {{"great spirit potion", 100}, {"great mana potion", 100}, {"holy missile rune", 100}},
	[4] = {{"ultimate health potion", 100}, {"great health potion", 100}, {"mana potion", 100}},
}

local function idDoItem(nome)
	local it = ItemType(nome)
	if it and it:getId() ~= 0 then
		return it:getId()
	end
	return nil
end

local function darKit(alvo)
	local voc = alvo:helblazerVocacaoBase()
	if voc == 0 then
		return "esse personagem nao tem vocacao"
	end
	local faltaram = {}

	alvo:setBankBalance(alvo:getBankBalance() + GOLD_NO_BANCO)

	-- mochila primeiro (vai para o slot de mochila se estiver vazio)
	local mochila = alvo:getSlotItem(CONST_SLOT_BACKPACK)
	if not mochila then
		mochila = alvo:addItem(ITEM_BACKPACK or 1988, 1, true, 1, CONST_SLOT_BACKPACK)
	end

	for _, slot in ipairs(SETS[voc]) do
		local id = idDoItem(slot[2])
		if not id then
			faltaram[#faltaram + 1] = slot[2]
		else
			local atual = alvo:getSlotItem(slot[1])
			if atual and mochila and mochila:isContainer() then
				atual:moveTo(mochila) -- guarda o que estava equipado
			end
			local item = alvo:addItem(id, slot[3] or 1, false, 1, slot[1])
			if not item then
				alvo:addItem(id, slot[3] or 1) -- slot ocupado: vai para a mochila
			end
		end
	end

	local extra = Game.createItem(1988, 1) -- mochila nova com os consumiveis
	if extra then
		for _, c in ipairs(MOCHILA[voc]) do
			local id = idDoItem(c[1])
			if id then
				extra:addItem(id, c[2])
			else
				faltaram[#faltaram + 1] = c[1]
			end
		end
		if alvo:addItemEx(extra) ~= RETURNVALUE_NOERROR then
			extra:remove()
			Game.createItem(1988, 1, alvo:getPosition())
		end
	end

	alvo:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	alvo:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Voce recebeu um kit completo e %d gold no banco!", GOLD_NO_BANCO))
	if #faltaram > 0 then
		return "itens nao encontrados no servidor: " .. table.concat(faltaram, ", ")
	end
	return nil
end

local kit = TalkAction("/kit")

function kit.onSay(player, words, param)
	if player:getGroup():getId() < 6 then
		return true
	end
	local alvo = player
	param = param:gsub("^%s+", ""):gsub("%s+$", "")
	if param ~= "" then
		alvo = Player(param)
		if not alvo then
			player:sendCancelMessage("Jogador nao encontrado (precisa estar online).")
			return false
		end
	end
	local aviso = darKit(alvo)
	player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("Kit entregue para %s.%s", alvo:getName(), aviso and (" Aviso: " .. aviso) or ""))
	return false
end

kit:separator(" ")
kit:register()
