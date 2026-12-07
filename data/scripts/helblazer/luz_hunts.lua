--[[
	FolgaOt - luz nas hunts VIP (cavernas geradas por tools/criar_hunts.py)
	As hunts ficam no subsolo e a luz era so dos braseiros: a maior parte da tela ficava preta.
	Quem esta dentro de uma hunt VIP ganha uma luz forte (como utevo vis lux) enquanto estiver la; ao sair, ela acaba.
]]

-- retangulo de cada hunt (x0, y0, largura, altura), andares 8 a 11 (tools/criar_hunts.py)
local HUNTS = {
	{1300, 1100, 110, 110}, {1556, 1100, 110, 110}, {1812, 1100, 140, 140}, {2068, 1100, 140, 140},
	{2324, 1100, 170, 170}, {2510, 1100, 190, 190}, {1300, 1400, 160, 160}, {1520, 1400, 160, 160},
	{1740, 1400, 160, 160}, {1960, 1400, 170, 170}, {2200, 1400, 180, 180},
}
local SUBID = 8601

local luz = Condition(CONDITION_LIGHT)
luz:setParameter(CONDITION_PARAM_SUBID, SUBID)
luz:setParameter(CONDITION_PARAM_LIGHT_LEVEL, 9)
luz:setParameter(CONDITION_PARAM_LIGHT_COLOR, 215)
luz:setParameter(CONDITION_PARAM_TICKS, 10 * 60 * 1000)

local function naHunt(pos)
	if pos.z < 8 or pos.z > 11 then
		return false
	end
	for _, h in ipairs(HUNTS) do
		if pos.x >= h[1] and pos.x < h[1] + h[3] and pos.y >= h[2] and pos.y < h[2] + h[4] then
			return true
		end
	end
	return false
end

folgaotNaHuntVip = naHunt -- usado tambem pelo bonus de experiencia do VIP (vip.lua)

local dentro = {}

local verificar = GlobalEvent("FolgaOtLuzHunts")
function verificar.onThink(interval)
	for _, player in ipairs(Game.getPlayers()) do
		local id = player:getId()
		if naHunt(player:getPosition()) then
			local c = player:getCondition(CONDITION_LIGHT, CONDITIONID_COMBAT, SUBID)
			if not c or c:getTicks() < 60 * 1000 then
				player:addCondition(luz)
			end
			dentro[id] = true
		elseif dentro[id] then
			player:removeCondition(CONDITION_LIGHT, CONDITIONID_COMBAT, SUBID)
			dentro[id] = nil
		end
	end
	return true
end
verificar:interval(2000)
verificar:register()
