--[[
	FolgaOt - conserta os teleportes do mapa que levavam para lugar nenhum ou para dentro de parede/montanha/agua
	(achados com a auditoria do mapa; a lista e {x, y, z, id do teleporte}).

	Ao ligar o servidor, para cada teleporte da lista:
	  - destino existe e da para andar: fica como esta;
	  - destino bloqueado (montanha, agua funda...) ou sem piso logo ao lado do teleporte: vai para o piso andavel mais perto (ate 6 sqm);
	  - a area do destino nao existe (sobras do mapa original): leva para o templo da cidade mais perto.
]]

local LISTA = {
	{17066, 16897, 7, 1387},
	{17068, 16897, 7, 1387},
	{17070, 16897, 7, 1387},
	{17072, 16897, 7, 1387},
	{30880, 32520, 8, 1387},
	{30948, 32592, 8, 1387},
	{33744, 31065, 8, 1387},
	{33739, 32779, 8, 41741},
	{33883, 32739, 8, 41741},
	{31353, 30441, 6, 1387},
	{31271, 30509, 11, 1387},
	{31342, 30518, 9, 1387},
	{31434, 30520, 10, 1387},
	{31443, 30518, 8, 1387},
	{31351, 30536, 8, 1387},
	{31481, 30547, 8, 1387},
	{31483, 30556, 8, 1387},
	{31490, 30509, 10, 1387},
	{31493, 30514, 11, 1387},
	{32104, 30443, 8, 1387},
	{32292, 30403, 8, 1387},
	{31949, 30606, 2, 1387},
	{31950, 30606, 2, 1387},
	{31957, 30652, 9, 1387},
	{31958, 30652, 9, 1387},
	{31959, 30652, 9, 1387},
	{32069, 30536, 9, 1387},
	{32110, 30534, 9, 1387},
	{32013, 30614, 9, 1387},
	{32009, 30629, 9, 1387},
	{32009, 30703, 3, 1387},
	{32008, 30712, 3, 1387},
	{32197, 30663, 3, 1387},
	{32109, 30770, 2, 1387},
	{32533, 32364, 7, 1387},
	{32533, 32368, 7, 1387},
	{31922, 32503, 8, 1387},
	{32699, 31820, 12, 8058},
	{32759, 32449, 11, 1387},
	{32999, 31453, 8, 1387},
	{32857, 32739, 11, 45047},
	{32818, 32780, 11, 45047},
	{33108, 31883, 15, 1387},
	{33259, 31942, 15, 1387},
	{33218, 32389, 9, 1387},
	{33426, 31404, 13, 1387},
	{33456, 31404, 13, 1387},
	{33424, 31449, 13, 1387},
	{33456, 31446, 13, 1387},
	{33424, 31464, 13, 1387},
	{33389, 31454, 15, 54111},
	{33423, 31501, 13, 1387},
	{33317, 32144, 8, 1387},
	{33317, 32146, 8, 1387},
	{33317, 32148, 8, 1387},
	{33790, 31106, 9, 1387},
	{33621, 31413, 10, 54111},
	{33649, 31438, 10, 1387},
	{33807, 31090, 9, 1387},
	{522, 407, 8, 1387},
	{32725, 32387, 15, 1387},
	{33123, 31692, 11, 1387},
}

local function andavel(pos)
	local t = Tile(pos)
	return t and t:getGround() and not t:hasFlag(TILESTATE_BLOCKSOLID) and not t:hasFlag(TILESTATE_FLOORCHANGE)
		and not t:hasFlag(TILESTATE_TELEPORT) and not t:hasProperty(CONST_PROP_BLOCKPATH) or false
end

local function pisoPerto(centro, raio)
	for r = 1, raio do
		for dx = -r, r do
			for dy = -r, r do
				if math.max(math.abs(dx), math.abs(dy)) == r then
					local p = Position(centro.x + dx, centro.y + dy, centro.z)
					if andavel(p) then
						return p
					end
				end
			end
		end
	end
	return nil
end

local function templo(pos)
	local melhor, dist
	for _, town in ipairs(Game.getTowns()) do
		local t = town:getTemplePosition()
		local d = math.abs(t.x - pos.x) + math.abs(t.y - pos.y)
		if t.x > 0 and (not dist or d < dist) then
			melhor, dist = t, d
		end
	end
	return melhor
end

local iniciar = GlobalEvent("FolgaOtConsertarTeleportes")
function iniciar.onStartup()
	local perto, temploN, ok, falta = 0, 0, 0, 0
	for _, e in ipairs(LISTA) do
		local pos = Position(e[1], e[2], e[3])
		local tile = Tile(pos)
		local tp = tile and tile:getItemById(e[4])
		if not tp or not tp.getDestination then
			falta = falta + 1
		else
			local d = tp:getDestination()
			if andavel(d) then
				ok = ok + 1
			else
				-- destino sem piso e longe do teleporte: area que nao existe (nao procura piso perto, para nao cair em sala de boss etc.)
				local semArea = not Tile(d) and (d.z ~= pos.z and math.abs(d.z - pos.z) > 1 or math.abs(d.x - pos.x) + math.abs(d.y - pos.y) > 300)
				local novo = not semArea and pisoPerto(d, 6) or nil
				if novo then
					perto = perto + 1
				else
					novo = templo(pos)
					temploN = temploN + 1
				end
				if novo then
					tp:setDestination(novo)
					if FOLGAOT_DEBUG_TP then print('TP', pos.x, pos.y, pos.z, '->', novo.x, novo.y, novo.z) end
				end
			end
		end
	end
	print(string.format(">> [Mapa] Teleportes consertados: %d para o piso mais perto, %d para o templo (%d ja estavam bons, %d nao encontrados)",
		perto, temploN, ok, falta))
	return true
end
iniciar:register()
