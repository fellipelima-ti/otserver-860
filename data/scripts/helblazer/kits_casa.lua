--[[
	FolgaOt - kits de casa da Store (decoracoes, moveis e upgrades) e o Gold Converter

	O kit (decoration kit com o atributo "kit" = id do movel) fica na mochila. Usando o kit dentro da sua casa,
	o movel e montado no piso para onde o personagem esta olhando. !embrulhar (olhando para um movel montado
	por kit) guarda de novo no kit. So o dono da casa ou um sub-dono pode montar e embrulhar.
	Upgrades que funcionam: caixa de correio, santuario de imbuement (vira o nosso, 45060), bonecos de exercicio
	(exercicio.lua) e santuario de recompensa diaria (da o premio do !diario).
]]

local KIT = 43398 -- decoration kit
-- itens do Canary trocados na hora de montar (o nosso santuario de imbuement nao e "usar com")
local MONTAR_COMO = {[45175] = 45060, [45183] = 45060}
local SANTUARIOS_DIARIO = {45721, 45723}

function folgaotCriarKit(id, nome)
	local kit = Game.createItem(KIT, 1)
	if not kit then
		return nil
	end
	kit:setCustomAttribute("kit", id)
	kit:setAttribute(ITEM_ATTRIBUTE_NAME, "kit: " .. nome:lower())
	kit:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Use dentro da sua casa, olhando para um piso livre, para montar. Depois, !embrulhar guarda de novo.")
	return kit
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
	if tile:getTopCreature() or tile:hasFlag(TILESTATE_BLOCKSOLID) or tile:hasFlag(TILESTATE_FLOORCHANGE) or tile:getItemCount() > 3 then
		player:sendCancelMessage("Olhe para um piso livre da casa para montar.")
		return true
	end
	local movel = Game.createItem(MONTAR_COMO[id] or id, 1, pos)
	if not movel then
		player:sendCancelMessage("Nao deu para montar aqui.")
		return true
	end
	movel:setCustomAttribute("kit", id)
	movel:setCustomAttribute("kitnome", item:getName():gsub("^kit: ", ""))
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
			local kit = folgaotCriarKit(id, tostring(it:getCustomAttribute("kitnome") or it:getName()))
			if kit and player:addItemEx(kit) == RETURNVALUE_NOERROR then
				it:remove()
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
