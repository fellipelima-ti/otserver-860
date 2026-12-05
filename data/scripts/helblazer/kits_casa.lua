--[[
	FolgaOt - kits de casa da Store (decoracoes, moveis e upgrades) e o Gold Converter

	O kit (decoration kit com o atributo "kit" = id do movel) fica na mochila. Usando o kit dentro da sua casa,
	o movel e montado no piso para onde o personagem esta olhando. !embrulhar (olhando para um movel montado
	por kit) guarda de novo no kit. So o dono da casa ou um sub-dono pode montar e embrulhar.
	Upgrades que funcionam: caixa de correio, santuario de imbuement (vira o nosso, 45060), bonecos de exercicio
	(exercicio.lua) e santuario de recompensa diaria (da o premio do !diario).
	Camas: o kit monta as 2 metades (a 2a na direcao da cama). Casks e kegs: as cargas ficam no item ("cargas") e voltam
	para o kit ao embrulhar; usar o cask/keg enche os frascos vazios da mochila com a pocao dele.
]]

local KIT = 43398 -- decoration kit
-- itens do Canary trocados na hora de montar (o nosso santuario de imbuement nao e "usar com")
local MONTAR_COMO = {[45175] = 45060, [45183] = 45060}
local SANTUARIOS_DIARIO = {45721, 45723}

-- extra: {cargas = n} para cask/keg, {par = id da 2a metade, dir = "south"...} para cama
function folgaotCriarKit(id, nome, extra)
	local kit = Game.createItem(KIT, 1)
	if not kit then
		return nil
	end
	extra = extra or {}
	kit:setCustomAttribute("kit", id)
	if extra.cargas then kit:setCustomAttribute("kitcargas", extra.cargas) end
	if extra.par then
		kit:setCustomAttribute("kitpar", extra.par)
		kit:setCustomAttribute("kitdir", extra.dir or "south")
	end
	kit:setAttribute(ITEM_ATTRIBUTE_NAME, "kit: " .. nome:lower())
	kit:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Use dentro da sua casa, olhando para um piso livre, para montar. Depois, !embrulhar guarda de novo." ..
		(extra.cargas and string.format(" Cargas: %d.", extra.cargas) or ""))
	return kit
end

local DIRS = {north = {0, -1}, south = {0, 1}, east = {1, 0}, west = {-1, 0}}

-- o servidor nao deixa tirar por script um item fixo (cama, cask, caixa de correio...): vira uma moeda e sai
local function tirar(it)
	if it:remove() then
		return true
	end
	it:transform(2148)
	return it:remove()
end

local function frente(player)
	local p = player:getPosition()
	local d = player:getDirection()
	if d == DIRECTION_NORTH then p.y = p.y - 1
	elseif d == DIRECTION_SOUTH then p.y = p.y + 1
	elseif d == DIRECTION_EAST then p.x = p.x + 1
	else p.x = p.x - 1 end
	return p
end

local function podeNaCasa(player, tile)
	local casa = tile and tile:getHouse()
	if not casa then
		return false, "Isso so pode ser feito dentro da sua casa."
	end
	if player:getGroup():getAccess() or casa:getOwnerGuid() == player:getGuid() or casa:canEditAccessList(GUEST_LIST, player) then
		return true
	end
	return false, "Voce nao tem acesso a esta casa."
end

local usarKit = Action()
function usarKit.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if item:getCustomAttribute("hireling") and folgaotUsarContrato then
		return folgaotUsarContrato(player, item)
	end
	local id = tonumber(item:getCustomAttribute("kit"))
	if not id then
		return false
	end
	local pos = frente(player)
	local tile = Tile(pos)
	local ok, motivo = podeNaCasa(player, tile)
	if not ok then
		player:sendCancelMessage(motivo)
		return true
	end
	local function livre(t)
		return t and not t:getTopCreature() and not t:hasFlag(TILESTATE_BLOCKSOLID) and not t:hasFlag(TILESTATE_FLOORCHANGE) and t:getItemCount() <= 3
	end
	if not livre(tile) then
		player:sendCancelMessage("Olhe para um piso livre da casa para montar.")
		return true
	end
	local par = tonumber(item:getCustomAttribute("kitpar"))
	local dir = tostring(item:getCustomAttribute("kitdir") or "south")
	local pos2
	if par then
		local d = DIRS[dir] or DIRS.south
		pos2 = Position(pos.x + d[1], pos.y + d[2], pos.z)
		local t2 = Tile(pos2)
		if not livre(t2) or t2:getHouse() ~= tile:getHouse() then
			player:sendCancelMessage("A cama precisa de 2 pisos livres da casa (o da frente e o seguinte).")
			return true
		end
	end
	local movel = Game.createItem(MONTAR_COMO[id] or id, 1, pos)
	if not movel then
		player:sendCancelMessage("Nao deu para montar aqui.")
		return true
	end
	local nome = item:getName():gsub("^kit: ", "")
	local function marcar(m, idKit)
		m:setCustomAttribute("kit", idKit)
		m:setCustomAttribute("kitnome", nome)
	end
	marcar(movel, id)
	local cargas = tonumber(item:getCustomAttribute("kitcargas"))
	if cargas then
		movel:setCustomAttribute("cargas", cargas)
	end
	if par then
		local m2 = Game.createItem(par, 1, pos2)
		if m2 then
			marcar(m2, id)
			movel:setCustomAttribute("kitpar", par)
			movel:setCustomAttribute("kitdir", dir)
			m2:setCustomAttribute("kitcabeca", 1)
		end
	end
	item:remove(1)
	pos:sendMagicEffect(CONST_ME_POFF)
	return true
end
usarKit:id(KIT)
usarKit:register()

local embrulhar = TalkAction("!embrulhar")
function embrulhar.onSay(player, words, param)
	local pos = frente(player)
	local tile = Tile(pos)
	local ok, motivo = podeNaCasa(player, tile)
	if not ok then
		player:sendCancelMessage(motivo)
		return false
	end
	for _, it in ipairs(tile and tile:getItems() or {}) do
		local id = tonumber(it:getCustomAttribute("kit"))
		if id then
			-- cama: acha as 2 metades (a da frente pode ser qualquer uma delas)
			local cabeca, pe = it, nil
			if it:getCustomAttribute("kitcabeca") then
				for _, d in pairs(DIRS) do
					local t2 = Tile(Position(pos.x + d[1], pos.y + d[2], pos.z))
					for _, it2 in ipairs(t2 and t2:getItems() or {}) do
						if tonumber(it2:getCustomAttribute("kit")) == id and it2:getCustomAttribute("kitpar") then
							cabeca, pe = it2, it
						end
					end
				end
			end
			local par = tonumber(cabeca:getCustomAttribute("kitpar"))
			if par and not pe then
				local d = DIRS[tostring(cabeca:getCustomAttribute("kitdir") or "south")] or DIRS.south
				local cp = cabeca:getPosition()
				local t2 = Tile(Position(cp.x + d[1], cp.y + d[2], cp.z))
				pe = t2 and t2:getItemById(par)
			end
			local extra = {cargas = tonumber(cabeca:getCustomAttribute("cargas")), par = par, dir = cabeca:getCustomAttribute("kitdir")}
			local kit = folgaotCriarKit(id, tostring(cabeca:getCustomAttribute("kitnome") or cabeca:getName()), extra)
			if kit and player:addItemEx(kit) == RETURNVALUE_NOERROR then
				tirar(cabeca)
				if pe then tirar(pe) end
				pos:sendMagicEffect(CONST_ME_POFF)
				player:sendTextMessage(MESSAGE_INFO_DESCR, "Movel guardado no kit (na sua mochila).")
			else
				if kit then kit:remove() end
				player:sendCancelMessage("Voce nao tem espaco na mochila.")
			end
			return false
		end
	end
	player:sendCancelMessage("Olhe para um movel montado com kit da Store.")
	return false
end
embrulhar:register()

-- santuario de recompensa diaria (Store): mesmo premio do !diario
local diario = Action()
function diario.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if folgaotPegarDiario then
		folgaotPegarDiario(player)
	end
	return true
end
for _, id in ipairs(SANTUARIOS_DIARIO) do
	diario:id(id)
end
diario:register()

-- Gold Converter: usado numa pilha de moedas, troca 100 gold -> 1 platinum, 100 platinum -> 1 crystal
-- (numa pilha de crystal, troca 1 crystal -> 100 platinum)
local GOLD, PLAT, CRYSTAL = 2148, 2152, 2160
local conversor = Action()
function conversor.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not target or type(target) ~= "userdata" or not target:isItem() then
		return false
	end
	local id, qtd = target:getId(), target:getCount()
	local novoId, novaQtd, gasta
	if id == GOLD and qtd >= 100 then
		novoId, novaQtd, gasta = PLAT, math.floor(qtd / 100), math.floor(qtd / 100) * 100
	elseif id == PLAT and qtd >= 100 then
		novoId, novaQtd, gasta = CRYSTAL, math.floor(qtd / 100), math.floor(qtd / 100) * 100
	elseif id == CRYSTAL then
		novoId, novaQtd, gasta = PLAT, 100, 1
	else
		player:sendCancelMessage("Use numa pilha de 100 gold ou platinum, ou numa crystal coin.")
		return true
	end
	target:remove(gasta)
	player:addItem(novoId, novaQtd)
	local cargas = item:getCharges()
	if cargas <= 1 then
		item:remove(1)
	else
		item:setAttribute(ITEM_ATTRIBUTE_CHARGES, cargas - 1)
	end
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	return true
end
conversor:id(43722)
conversor:register()

-- casks e kegs: enchem os frascos vazios da mochila (as cargas ficam no item, atributo "cargas")
local FRASCOS = {7634, 7635, 7636}
local POCAO_DO = {
	[45879] = "health potion", [45880] = "strong health potion", [45881] = "great health potion", [45882] = "ultimate health potion",
	[45883] = "supreme health potion", [45889] = "mana potion", [45890] = "strong mana potion", [45891] = "great mana potion",
	[45892] = "ultimate mana potion", [45899] = "great spirit potion", [45900] = "ultimate spirit potion",
	[45903] = "health potion", [45904] = "strong health potion", [45905] = "great health potion", [45906] = "ultimate health potion",
	[45907] = "supreme health potion", [45908] = "mana potion", [45909] = "strong mana potion", [45910] = "great mana potion",
	[45911] = "ultimate mana potion", [45913] = "great spirit potion", [45914] = "ultimate spirit potion",
}
local barril = Action()
function barril.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local pocao = ItemType(POCAO_DO[item:getId()] or "")
	if not pocao or pocao:getId() == 0 then
		return false
	end
	local cargas = tonumber(item:getCustomAttribute("cargas")) or 0
	if cargas <= 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Esta vazio.")
		return true
	end
	local feitos = 0
	for _, frasco in ipairs(FRASCOS) do
		local n = math.min(player:getItemCount(frasco), cargas - feitos)
		if n > 0 then
			player:removeItem(frasco, n)
			player:addItem(pocao:getId(), n)
			feitos = feitos + n
		end
		if feitos >= cargas then break end
	end
	if feitos == 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Voce precisa de frascos vazios (empty potion flask) na mochila.")
		return true
	end
	cargas = cargas - feitos
	if cargas > 0 then
		item:setCustomAttribute("cargas", cargas)
	else
		item:remove(1)
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Voce encheu %d %s. Cargas restantes: %d.", feitos, pocao:getPluralName(), cargas))
	return true
end
for id, _ in pairs(POCAO_DO) do
	barril:id(id)
end
barril:register()

local olhar = EventCallback
olhar.onLook = function(player, thing, position, distance, description)
	if thing and thing.isItem and thing:isItem() and POCAO_DO[thing:getId()] then
		local c = tonumber(thing:getCustomAttribute("cargas"))
		if c then
			description = description .. string.format("\nCargas: %d. Use para encher os frascos vazios da sua mochila.", c)
		end
	end
	return description
end
olhar:register()
