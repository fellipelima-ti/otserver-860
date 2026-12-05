--[[
	FolgaOt - hirelings (NPC contratado que fica na casa)

	Store (Hirelings): o contrato vem como kit; usado dentro da sua casa (dono), coloca o Hireling no piso a frente.
	Habilidades (compradas na Store, valem para todos os hirelings do personagem):
	  banqueiro (depositar, sacar, saldo), vendedor (pocoes, runas e comida) e cozinheiro (refeicao do dia: vida e mana
	  cheias e regeneracao por 1 hora).
	Ficam no banco (folgaot_hirelings, folgaot_hireling_skills) e reaparecem quando o servidor liga, enquanto a casa
	for do mesmo dono. Ate 2 por casa.
	!hireling recolher   (olhando para o hireling) guarda de novo no contrato
	NPC: data/npc/Hireling.xml e data/npc/scripts/hireling.lua
]]

HIRELINGS = {maxPorCasa = 2, habilidades = {banqueiro = 1, vendedor = 2, cozinheiro = 4}}
local H = HIRELINGS
local KIT = 43398
local ativos = {} -- "x,y,z" -> id do npc

local function chave(p)
	return p.x .. "," .. p.y .. "," .. p.z
end

local function instalar()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_hirelings` (
		`id` int NOT NULL AUTO_INCREMENT, `player_id` int NOT NULL, `house_id` int NOT NULL,
		`x` int NOT NULL, `y` int NOT NULL, `z` tinyint NOT NULL, PRIMARY KEY (`id`), KEY `pos` (`x`, `y`, `z`)
	) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8]])
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_hireling_skills` (
		`player_id` int NOT NULL, `skills` int NOT NULL DEFAULT 0, PRIMARY KEY (`player_id`)
	) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8]])
end

function folgaotHirelingContrato()
	local kit = Game.createItem(KIT, 1)
	if not kit then
		return nil
	end
	kit:setCustomAttribute("hireling", 1)
	kit:setAttribute(ITEM_ATTRIBUTE_NAME, "contrato de hireling")
	kit:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Use dentro da sua casa, olhando para um piso livre, para chamar o seu hireling.")
	return kit
end

function folgaotHirelingHabilidade(player, bit)
	local guid = player:getGuid()
	local r = db.storeQuery("SELECT `skills` FROM `folgaot_hireling_skills` WHERE `player_id` = " .. guid)
	local s = r and result.getNumber(r, "skills") or 0
	if r then result.free(r) end
	if math.floor(s / bit) % 2 == 1 then
		return false, "Os seus hirelings ja tem essa habilidade."
	end
	db.query(string.format("INSERT INTO `folgaot_hireling_skills` (`player_id`, `skills`) VALUES (%d, %d) ON DUPLICATE KEY UPDATE `skills` = `skills` | %d", guid, bit, bit))
	return true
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

local function criarNpc(pos)
	local npc = Game.createNpc("Hireling", pos, false, true)
	if npc then
		npc:setMasterPos(pos)
		ativos[chave(pos)] = npc:getId()
	end
	return npc
end

-- o kit e o mesmo dos moveis: kits_casa.lua chama esta funcao quando o kit tem o atributo "hireling"
function folgaotUsarContrato(player, item)
	local pos = frente(player)
	local tile = Tile(pos)
	local casa = tile and tile:getHouse()
	if not casa or (casa:getOwnerGuid() ~= player:getGuid() and not player:getGroup():getAccess()) then
		player:sendCancelMessage("O hireling so pode ficar numa casa sua (olhe para um piso dentro dela).")
		return true
	end
	if tile:getTopCreature() or tile:hasFlag(TILESTATE_BLOCKSOLID) or tile:hasFlag(TILESTATE_FLOORCHANGE) then
		player:sendCancelMessage("Olhe para um piso livre da casa.")
		return true
	end
	local r = db.storeQuery("SELECT COUNT(*) AS `n` FROM `folgaot_hirelings` WHERE `house_id` = " .. casa:getId())
	local n = r and result.getNumber(r, "n") or 0
	if r then result.free(r) end
	if n >= H.maxPorCasa then
		player:sendCancelMessage(string.format("Cada casa aceita ate %d hirelings.", H.maxPorCasa))
		return true
	end
	if not criarNpc(pos) then
		player:sendCancelMessage("Nao deu para chamar o hireling aqui.")
		return true
	end
	db.query(string.format("INSERT INTO `folgaot_hirelings` (`player_id`, `house_id`, `x`, `y`, `z`) VALUES (%d, %d, %d, %d, %d)",
		player:getGuid(), casa:getId(), pos.x, pos.y, pos.z))
	item:remove(1)
	pos:sendMagicEffect(CONST_ME_TELEPORT)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Hireling] O seu hireling chegou! Fale com ele (hi, ajuda). Habilidades na Store (Hirelings).")
	return true
end

local cmd = TalkAction("!hireling")
cmd:separator(" ")
function cmd.onSay(player, words, param)
	if param ~= "recolher" then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "Hireling: compre o contrato e as habilidades na Store (Hirelings). Olhando para ele, !hireling recolher guarda de novo no contrato.")
		return false
	end
	local pos = frente(player)
	local r = db.storeQuery(string.format("SELECT `id`, `player_id` FROM `folgaot_hirelings` WHERE `x` = %d AND `y` = %d AND `z` = %d", pos.x, pos.y, pos.z))
	if not r then
		player:sendCancelMessage("Olhe para o seu hireling.")
		return false
	end
	local id, dono = result.getNumber(r, "id"), result.getNumber(r, "player_id")
	result.free(r)
	if dono ~= player:getGuid() and not player:getGroup():getAccess() then
		player:sendCancelMessage("Esse hireling nao e seu.")
		return false
	end
	local kit = folgaotHirelingContrato()
	if not kit or player:addItemEx(kit) ~= RETURNVALUE_NOERROR then
		if kit then kit:remove() end
		player:sendCancelMessage("Voce nao tem espaco na mochila.")
		return false
	end
	local npc = ativos[chave(pos)] and Creature(ativos[chave(pos)])
	if npc then npc:remove() end
	ativos[chave(pos)] = nil
	db.query("DELETE FROM `folgaot_hirelings` WHERE `id` = " .. id)
	pos:sendMagicEffect(CONST_ME_POFF)
	player:sendTextMessage(MESSAGE_INFO_DESCR, "Hireling recolhido. O contrato esta na sua mochila.")
	return false
end
cmd:register()

-- ao ligar: cria as tabelas e chama os hirelings de volta (so se a casa ainda for do mesmo dono)
local iniciar = GlobalEvent("FolgaOtHirelings")
function iniciar.onStartup()
	instalar()
	local r = db.storeQuery("SELECT * FROM `folgaot_hirelings`")
	local ok, fora = 0, {}
	if r then
		repeat
			local id, dono, casaId = result.getNumber(r, "id"), result.getNumber(r, "player_id"), result.getNumber(r, "house_id")
			local pos = Position(result.getNumber(r, "x"), result.getNumber(r, "y"), result.getNumber(r, "z"))
			local casa = House(casaId)
			if casa and casa:getOwnerGuid() == dono and criarNpc(pos) then
				ok = ok + 1
			else
				fora[#fora + 1] = id
			end
		until not result.next(r)
		result.free(r)
	end
	for _, id in ipairs(fora) do
		db.query("DELETE FROM `folgaot_hirelings` WHERE `id` = " .. id)
	end
	print(string.format(">> [Hirelings] %d hirelings nas casas (%d dispensados porque a casa mudou de dono)", ok, #fora))
	return true
end
iniciar:register()
