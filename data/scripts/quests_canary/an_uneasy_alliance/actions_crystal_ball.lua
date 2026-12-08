-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local function revert(position)
	local crystal = Tile(position):getItemById(11104)
	if crystal then
		crystal:transform(11103)
	end
end

local AnUneasyAlliance = QSTabela("Storage.Quest.U8_54.AnUneasyAlliance")
local crystalball = Action()

function crystalball.onUse(player, item, fromPosition, target, toPosition)
	if Tile(toPosition):getItemById(11104) then
		return true
	end
	if player:getStorageValue(AnUneasyAlliance.Questline) == 3 then
		Tile(toPosition):getItemById(11103):transform(11104)
		toPosition:sendMagicEffect(CONST_ME_ENERGYHIT)
		addEvent(revert, 10 * 1000, toPosition) -- 10 sec
		player:setStorageValue(AnUneasyAlliance.Questline, 4)
	end
	return true
end

QC.aid_A(crystalball, 40030)
crystalball:register()
