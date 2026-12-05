-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local totems = {
	{ toPosition = Position(32945, 32292, 8), targetId = 48531, toId = 48532, itemId = 48535, storage = QS["Storage.Quest.U11_80.TheSecretLibrary.Darashia.FirstTotem"] },
	{ toPosition = Position(32947, 32292, 8), targetId = 48527, toId = 48528, itemId = 48537, storage = QS["Storage.Quest.U11_80.TheSecretLibrary.Darashia.SecondTotem"] },
	{ toPosition = Position(32949, 32292, 8), targetId = 48533, toId = 48534, itemId = 48538, storage = QS["Storage.Quest.U11_80.TheSecretLibrary.Darashia.ThirdTotem"] },
	{ toPosition = Position(32951, 32292, 8), targetId = 48529, toId = 48530, itemId = 48536, storage = QS["Storage.Quest.U11_80.TheSecretLibrary.Darashia.FourthTotem"] },
}

local function isQuestComplete(cid)
	local player = Player(cid)
	if player then
		for _, s in pairs(totems) do
			if player:getStorageValue(s.storage) ~= 1 then
				return false
			end
		end
	end
	return true
end

local function revert(old, new, position)
	local totem = Tile(position):getItemById(new)
	if totem then
		totem:transform(old)
	end
end

local actions_desert_totems = Action()

function actions_desert_totems.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.Darashia.Questline"]) == 6 then
		for _, k in pairs(totems) do
			if toPosition == k.toPosition and item.itemid == k.itemId and target.itemid == k.targetId then
				if player:getStorageValue(k.storage) < 1 then
					toPosition:sendMagicEffect(CONST_ME_HITAREA)
					target:transform(k.toId)
					item:remove(1)
					player:setStorageValue(k.storage, 1)
					addEvent(revert, 15 * 1000, k.targetId, k.toId, toPosition)
				end
			end
			if isQuestComplete(player:getId()) then
				player:setStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.Darashia.Questline"], 7)
				player:say("Access granted!", TALKTYPE_MONSTER_SAY)
			end
		end
	end
	return true
end

for _, totem in pairs(totems) do
	actions_desert_totems:id(totem.itemId)
end

actions_desert_totems:register()
