--[[
	FolgaOt - consertar bugs visuais do mapa pelo jogo (so GM)

	/itens               mostra os itens do piso a frente e do piso onde voce esta (id e nome)
	/tiraritem <id>      tira esse item do piso a frente (ou do seu piso)
	/tiraritem <id> <r>  tira esse item de todos os pisos num raio r (ate 10) no mesmo andar
	Cada item tirado fica anotado em data/world/forgotten-remover.txt (x,y,z,id) e e tirado de novo toda vez que o
	servidor liga (o mapa .otbm nao muda). Para passar de vez para o mapa: mande esse arquivo para quem cuida do mapa.
	O arquivo nao esta no git (o "git reset --hard" da atualizacao nao apaga as suas anotacoes).
]]

local ARQUIVO = "data/world/forgotten-remover.txt"

local function frente(player)
	local p = player:getPosition()
	p:getNextPosition(player:getDirection())
	return p
end

local function tirar(item)
	if item:remove() then
		return true
	end
	-- itens fixos (sem "moveable") nao saem com remove(): vira moeda e sai
	item:transform(2148)
	return item:remove()
end

local function tirarDoPiso(pos, id)
	local tile = Tile(pos)
	if not tile then
		return false
	end
	for _, it in ipairs(tile:getItems() or {}) do
		if it:getId() == id then
			return tirar(it)
		end
	end
	return false
end

local function anotar(lista)
	local f = io.open(ARQUIVO, "a")
	if not f then
		return false
	end
	for _, l in ipairs(lista) do
		f:write(string.format("%d,%d,%d,%d\n", l[1], l[2], l[3], l[4]))
	end
	f:close()
	return true
end

local cmdItens = TalkAction("/itens")
function cmdItens.onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end
	local texto = {}
	for _, info in ipairs({{"a frente", frente(player)}, {"aqui", player:getPosition()}}) do
		local pos = info[2]
		local tile = Tile(pos)
		local l = {}
		if tile then
			for _, it in ipairs(tile:getItems() or {}) do
				l[#l + 1] = string.format("%d %s", it:getId(), it:getName() ~= "" and it:getName() or "(sem nome)")
			end
			local g = tile:getGround()
			if g then table.insert(l, 1, string.format("chao %d", g:getId())) end
		end
		texto[#texto + 1] = string.format("%s (%d,%d,%d): %s", info[1], pos.x, pos.y, pos.z, #l > 0 and table.concat(l, ", ") or "nada")
	end
	player:showTextDialog(1950, "Itens do piso\n\n" .. table.concat(texto, "\n\n") .. "\n\nPara tirar: /tiraritem <id> [raio]")
	return false
end
cmdItens:register()

local cmdTirar = TalkAction("/tiraritem")
cmdTirar:separator(" ")
function cmdTirar.onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end
	local id, raio = param:match("^(%d+)%s*(%d*)$")
	id, raio = tonumber(id), tonumber(raio)
	if not id then
		player:sendCancelMessage("Use: /tiraritem <id> [raio]   (veja o id com /itens)")
		return false
	end
	local tirados = {}
	if raio then
		raio = math.min(10, raio)
		local c = player:getPosition()
		for dy = -raio, raio do
			for dx = -raio, raio do
				local p = Position(c.x + dx, c.y + dy, c.z)
				while tirarDoPiso(p, id) do
					tirados[#tirados + 1] = {p.x, p.y, p.z, id}
				end
			end
		end
	else
		for _, p in ipairs({frente(player), player:getPosition()}) do
			if #tirados == 0 and tirarDoPiso(p, id) then
				tirados[#tirados + 1] = {p.x, p.y, p.z, id}
			end
		end
	end
	if #tirados == 0 then
		player:sendCancelMessage("Nao achei o item " .. id .. " (o chao nao sai por aqui).")
		return false
	end
	anotar(tirados)
	player:getPosition():sendMagicEffect(CONST_ME_POFF)
	player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Mapa] %d item(ns) %d tirado(s) e anotado(s) em %s.", #tirados, id, ARQUIVO))
	return false
end
cmdTirar:register()

local iniciar = GlobalEvent("FolgaOtMapaRemover")
function iniciar.onStartup()
	local f = io.open(ARQUIVO, "r")
	if not f then
		return true
	end
	local ok, falta = 0, 0
	for linha in f:lines() do
		local x, y, z, id = linha:match("^%s*(%d+),(%d+),(%d+),(%d+)")
		if x then
			if tirarDoPiso(Position(tonumber(x), tonumber(y), tonumber(z)), tonumber(id)) then
				ok = ok + 1
			else
				falta = falta + 1
			end
		end
	end
	f:close()
	print(string.format(">> [Mapa] %d itens tirados (%s); %d ja nao estavam la", ok, ARQUIVO, falta))
	return true
end
iniciar:register()

-- /escada: olhando para uma escada, rampa, buraco ou alcapao, diz para onde leva e por que nao deixa passar
local function destinoEscada(pos)
	local t = Tile(pos)
	if not t then
		return nil, "nao ha piso nesse lugar"
	end
	local d = Position(pos.x, pos.y, pos.z)
	if t:hasFlag(TILESTATE_FLOORCHANGE_DOWN) then
		d.z = d.z + 1
		local baixo = Tile(d)
		if baixo then
			if baixo:hasFlag(TILESTATE_FLOORCHANGE_NORTH) then d.y = d.y + 1 end
			if baixo:hasFlag(TILESTATE_FLOORCHANGE_SOUTH) then d.y = d.y - 1 end
			if baixo:hasFlag(TILESTATE_FLOORCHANGE_SOUTH_ALT) then d.y = d.y - 2 end
			if baixo:hasFlag(TILESTATE_FLOORCHANGE_EAST) then d.x = d.x - 1 end
			if baixo:hasFlag(TILESTATE_FLOORCHANGE_EAST_ALT) then d.x = d.x - 2 end
			if baixo:hasFlag(TILESTATE_FLOORCHANGE_WEST) then d.x = d.x + 1 end
		end
		return d, "desce"
	end
	local sobe = false
	if t:hasFlag(TILESTATE_FLOORCHANGE_NORTH) then d.y = d.y - 1 sobe = true end
	if t:hasFlag(TILESTATE_FLOORCHANGE_SOUTH) then d.y = d.y + 1 sobe = true end
	if t:hasFlag(TILESTATE_FLOORCHANGE_SOUTH_ALT) then d.y = d.y + 2 sobe = true end
	if t:hasFlag(TILESTATE_FLOORCHANGE_EAST) then d.x = d.x + 1 sobe = true end
	if t:hasFlag(TILESTATE_FLOORCHANGE_EAST_ALT) then d.x = d.x + 2 sobe = true end
	if t:hasFlag(TILESTATE_FLOORCHANGE_WEST) then d.x = d.x - 1 sobe = true end
	if not sobe then
		return nil, "esse piso nao e escada, rampa nem buraco"
	end
	d.z = d.z - 1
	return d, "sobe"
end

local LADDERS = {[1386] = true, [3678] = true, [5543] = true, [8599] = true, [10035] = true, [48656] = true, [51129] = true,
	[51130] = true, [51262] = true, [53770] = true, [54243] = true}

local function temLadder(pos)
	local t = Tile(pos)
	for _, it in ipairs(t and t:getItems() or {}) do
		if LADDERS[it:getId()] then
			return it
		end
	end
end

local cmdEscada = TalkAction("/escada")
function cmdEscada.onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end
	local pos = frente(player)
	local d, tipo = destinoEscada(pos)
	local texto
	local ladder = temLadder(pos)
	if not d and ladder then
		local up = Position(pos.x, pos.y, pos.z)
		up:moveUpstairs()
		local t = Tile(up)
		texto = string.format("(%d,%d,%d): e uma ladder (%d): clique nela para subir; leva para (%d,%d,%d)%s.", pos.x, pos.y, pos.z, ladder:getId(), up.x, up.y, up.z,
			(t and t:getGround()) and "" or " - NAO TEM PISO la em cima")
	elseif not d then
		-- procura escada/ladder nos pisos vizinhos (as vezes o jogador olha para o piso do lado)
		local perto = {}
		for dx = -1, 1 do
			for dy = -1, 1 do
				local p2 = Position(pos.x + dx, pos.y + dy, pos.z)
				if (dx ~= 0 or dy ~= 0) and (destinoEscada(p2) or temLadder(p2)) then
					perto[#perto + 1] = string.format("%d,%d,%d", p2.x, p2.y, p2.z)
				end
			end
		end
		texto = string.format("(%d,%d,%d): %s.%s", pos.x, pos.y, pos.z, tipo, #perto > 0 and (" Tem escada/ladder ao lado em " .. table.concat(perto, " / ") .. ": olhe para ela e use /escada de novo.") or "")
	else
		local t = Tile(d)
		local motivo
		if not t or not t:getGround() then
			motivo = "NAO TEM PISO no destino (o mapa nao tem esse lugar)"
		elseif t:hasFlag(TILESTATE_BLOCKSOLID) then
			local l = {}
			for _, it in ipairs(t:getItems() or {}) do l[#l + 1] = it:getId() .. " " .. it:getName() end
			motivo = "destino BLOQUEADO por: " .. table.concat(l, ", ") .. " (tire com /tiraritem <id> estando la)"
		elseif t:getTopCreature() then
			motivo = "tem alguem parado no destino (" .. t:getTopCreature():getName() .. ")"
		else
			motivo = "destino livre: a escada deve funcionar"
		end
		texto = string.format("(%d,%d,%d) %s para (%d,%d,%d): %s.", pos.x, pos.y, pos.z, tipo, d.x, d.y, d.z, motivo)
	end
	player:sendTextMessage(MESSAGE_INFO_DESCR, "[Escada] " .. texto)
	local f = io.open("data/logs/escadas.txt", "a")
	if f then f:write(os.date("%d/%m %H:%M ") .. player:getName() .. " " .. texto .. "\n") f:close() end
	return false
end
cmdEscada:register()
