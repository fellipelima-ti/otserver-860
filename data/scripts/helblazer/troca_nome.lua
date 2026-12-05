--[[
	FolgaOt - troca de nome comprada na Store ("Troca de nome": storage 47220 = trocas disponiveis)

	!nome <nome novo>   o personagem sai do jogo e entra com o nome novo.
	Regras: 3 a 20 letras, so letras e espacos, cada palavra com a primeira letra maiuscula, sem nome repetido
	e sem palavras de staff (GM, CM, God, Tutor, Admin).
]]

local ST_TROCAS = 47220
local PROIBIDAS = {gm = true, cm = true, god = true, tutor = true, admin = true, gamemaster = true}

local function formatar(nome)
	nome = nome:gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+", " ")
	return (nome:lower():gsub("(%a)(%a*)", function(a, b) return a:upper() .. b end))
end

local function valido(nome)
	if #nome < 3 or #nome > 20 then
		return false, "O nome precisa ter de 3 a 20 letras."
	end
	if not nome:match("^[%a ]+$") then
		return false, "Use so letras e espacos."
	end
	for palavra in nome:gmatch("%a+") do
		if PROIBIDAS[palavra:lower()] or #palavra < 2 then
			return false, "Esse nome nao e permitido."
		end
	end
	local r = db.storeQuery("SELECT `id` FROM `players` WHERE `name` = " .. db.escapeString(nome))
	if r then
		result.free(r)
		return false, "Ja existe um personagem com esse nome."
	end
	return true
end

local cmd = TalkAction("!nome")
cmd:separator(" ")
function cmd.onSay(player, words, param)
	local trocas = math.max(0, player:getStorageValue(ST_TROCAS))
	if trocas < 1 then
		player:sendCancelMessage("Compre a Troca de nome na Store primeiro.")
		return false
	end
	if param == "" then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "Use: !nome <nome novo>")
		return false
	end
	if player:isPzLocked() or player:getCondition(CONDITION_INFIGHT, CONDITIONID_DEFAULT) then
		player:sendCancelMessage("Nao da para trocar o nome com battle.")
		return false
	end
	local nome = formatar(param)
	local ok, motivo = valido(nome)
	if not ok then
		player:sendCancelMessage(motivo)
		return false
	end
	local guid, antigo = player:getGuid(), player:getName()
	player:setStorageValue(ST_TROCAS, trocas - 1)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Store] O seu nome vai virar %s. Entre de novo com o nome novo.", nome))
	player:save()
	player:remove()
	addEvent(function()
		if Player(antigo) then
			return
		end
		db.query(string.format("UPDATE `players` SET `name` = %s WHERE `id` = %d", db.escapeString(nome), guid))
		print(string.format(">> [Store] troca de nome: %s -> %s", antigo, nome))
	end, 1000)
	return false
end
cmd:register()
