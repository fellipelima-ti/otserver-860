-- FolgaOt: portas de quest e de nivel do Tibia atual (data/lib/core/helblazer_portas_canary.lua) fecham sozinhas
-- quando o ultimo jogador sai delas (como o data/movements/scripts/closingdoor.lua faz com as do 8.60)
local PC = PORTAS_CANARY or {questAberta = {}, nivelAberta = {}}

local fechar = MoveEvent()
fechar:type("stepout")
function fechar.onStepOut(creature, item, position, fromPosition)
	local tile = Tile(position)
	if not tile or tile:getCreatureCount() > 0 then
		return true
	end
	local fechada = PC.questAberta[item.itemid] or PC.nivelAberta[item.itemid]
	if fechada then
		item:transform(fechada)
	end
	return true
end
local ids = {}
for id in pairs(PC.questAberta) do ids[#ids + 1] = id end
for id in pairs(PC.nivelAberta) do ids[#ids + 1] = id end
if #ids > 0 then
	fechar:id(unpack(ids))
	fechar:register()
end
