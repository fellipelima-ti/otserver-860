-- FolgaOt: portais simples do mapa do Canary sem destino no nosso mapa (gerado por tools/gerar_portais_canary.py)
-- {id do portal, onde fica, para onde leva}
local PORTAIS = {
	{1387, Position(32208, 32433, 10), Position(32167, 32438, 9)},
	{1387, Position(32234, 32502, 10), Position(32167, 32438, 9)},
	{1387, Position(32675, 31646, 10), Position(32725, 31589, 12)},
	{1387, Position(32669, 31653, 10), Position(32679, 31673, 10)},
	{1387, Position(32794, 31576, 5), Position(32812, 31577, 5)},
	{1387, Position(32812, 31576, 5), Position(32794, 31577, 5)},
	{1387, Position(33278, 31592, 11), Position(33281, 31592, 12)},
	{1387, Position(33286, 31589, 12), Position(33277, 31592, 11)},
	{1387, Position(33324, 31592, 14), Position(33324, 31575, 15)},
	{1387, Position(32187, 31622, 8), Position(32107, 31567, 9)},
	{1387, Position(32107, 31566, 9), Position(32189, 31625, 4)},
	{1387, Position(32874, 31941, 12), Position(32874, 31948, 11)},
	{1387, Position(32874, 31955, 11), Position(32874, 31942, 12)},
	{1387, Position(32262, 31889, 10), Position(32259, 31892, 10)},
	{1387, Position(32266, 31857, 12), Position(32266, 31864, 12)},
	{1387, Position(32266, 31863, 12), Position(32266, 31858, 12)},
	{1387, Position(33236, 31655, 13), Position(33213, 31671, 13)},
	{1387, Position(32476, 31904, 5), Position(32476, 31904, 6)},
	{1387, Position(32481, 31904, 4), Position(32481, 31905, 5)},
	{1387, Position(32476, 31904, 3), Position(32476, 31904, 4)},
	{1387, Position(32479, 31904, 2), Position(32479, 31904, 3)},
	{1387, Position(32481, 31905, 1), Position(32480, 31905, 2)},
	{8632, Position(32600, 33009, 8), Position(32600, 33009, 9)},
	{7106, Position(32628, 33001, 9), Position(32624, 33001, 9)},
	{8632, Position(32649, 32985, 8), Position(32653, 32987, 9)},
	{7106, Position(32654, 32985, 9), Position(32651, 32983, 8)},
	{8632, Position(32610, 32977, 8), Position(32612, 32980, 9)},
	{7106, Position(32610, 32979, 9), Position(32608, 32978, 8)},
	{1397, Position(33617, 32569, 13), Position(33618, 32523, 15)},
	{1397, Position(33640, 32559, 13), Position(33618, 32523, 15)},
	{42761, Position(33451, 31562, 13), Position(33456, 31564, 13)},
	{42761, Position(33465, 31570, 13), Position(32172, 31917, 8)},
	{42761, Position(33463, 31553, 13), Position(33462, 31548, 13)},
	{42761, Position(33454, 31562, 13), Position(33449, 31561, 13)},
	{42761, Position(33463, 31541, 13), Position(33465, 31536, 13)},
	{42761, Position(33463, 31538, 13), Position(33462, 31543, 13)},
	{42761, Position(33454, 31529, 13), Position(33449, 31530, 13)},
	{42761, Position(33465, 31521, 13), Position(32172, 31917, 8)},
	{42761, Position(33451, 31529, 13), Position(33456, 31531, 13)},
	{52415, Position(33443, 31539, 13), Position(32172, 31917, 8)},
	{42761, Position(33435, 31529, 13), Position(33430, 31531, 13)},
	{42761, Position(33432, 31529, 13), Position(33437, 31530, 13)},
	{42761, Position(33421, 31521, 13), Position(32172, 31917, 8)},
	{42761, Position(33423, 31538, 13), Position(33424, 31543, 13)},
	{42761, Position(33423, 31541, 13), Position(33425, 31536, 13)},
	{42761, Position(33423, 31551, 13), Position(33425, 31556, 13)},
	{42761, Position(33423, 31554, 13), Position(33424, 31549, 13)},
	{42761, Position(33421, 31570, 13), Position(32172, 31917, 8)},
	{42761, Position(33432, 31562, 13), Position(33437, 31563, 13)},
	{42761, Position(33435, 31562, 13), Position(33430, 31564, 13)},
}

local iniciar = GlobalEvent("FolgaOtPortaisCanary")
function iniciar.onStartup()
	local ok = 0
	for _, p in ipairs(PORTAIS) do
		local tile = Tile(p[2])
		local item = tile and (tile:getItemById(p[1]) or tile:getItemByType(ITEM_TYPE_TELEPORT))
		local tp = item and Teleport(item:getUniqueId())
		if tp and Tile(p[3]) then
			local d = tp:getDestination()
			if not d or d.x == 0 then
				tp:setDestination(p[3])
				ok = ok + 1
			end
		end
	end
	print(">> [Portais do Canary] " .. ok .. " portais ganharam destino")
	return true
end
iniciar:register()
