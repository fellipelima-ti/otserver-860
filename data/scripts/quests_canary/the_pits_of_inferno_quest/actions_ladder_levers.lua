-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local pos = { Position(32861, 32305, 11), Position(32860, 32313, 11) }

local pitsOfInfernoLadderLevers = Action()
function pitsOfInfernoLadderLevers.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if item.itemid ~= 1945 then
		return false
	end

	item:transform(1946)

	if QC.uid_of(item) == 3301 then
		local lava = Tile(pos[1]):getItemById(41477)
		if lava then
			lava:transform(1284)
		end

		local dirtId, dirtItem = { 4808, 4810 }
		for i = 1, #dirtId do
			dirtItem = Tile(pos[1]):getItemById(dirtId[i])
			if dirtItem then
				dirtItem:remove()
			end
		end
	elseif QC.uid_of(item) == 3302 then
		local item = Tile(pos[2]):getItemById(387)
		if item then
			item:remove()
		end
	end
	return true
end

QC.uid_A(pitsOfInfernoLadderLevers, 3301, 3302)
pitsOfInfernoLadderLevers:register()
