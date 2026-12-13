-- FolgaOt: portais de saida das salas dos bosses das Warzones 5 e 6 (o mapa do Canary tem, o nosso nao).
-- creaturescripts_bosses_mission_depths.lua troca esses portais quando o boss morre e volta depois de 20 minutos.
local saidas = {
	{pos = Position(33681, 32340, 15), destino = Position(33324, 32111, 15)}, -- The Count of the Core (Warzone V)
	{pos = Position(33719, 32302, 15), destino = Position(33275, 32318, 15)}, -- The Duke of the Depths (Warzone VI)
	{pos = Position(33650, 32312, 15), destino = Position(33462, 32267, 15)}, -- The Baron from Below (Warzone IV)
}

local ev = GlobalEvent("FolgaotSaidasWarzone")
function ev.onStartup()
	for _, s in ipairs(saidas) do
		local tile = Tile(s.pos)
		if tile and tile:getGround() and not tile:getItemById(1387) and not tile:getItemById(42761) then
			local tp = Game.createItem(1387, 1, s.pos)
			if tp then
				tp:setDestination(s.destino)
			end
		end
	end
	return true
end
ev:register()
