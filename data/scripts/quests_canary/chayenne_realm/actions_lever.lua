-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local chayenneLever = Action()

function chayenneLever.onUse(player, item, fromPosition, itemEx, toPosition)
	if item.itemid == 1945 then
		if QC.gsv(QS["Storage.ChayenneKeyTime"]) > os.time() then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need to wait few minutes to use again.")
			return true
		end

		if player:getItemCount(34682) < 1 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You do not have the Chayenne's magical key.")
			return true
		end

		local tile = Tile({ x = 33075, y = 32591, z = 3 })
		local item = tile:getItemById(1497)
		if item then
			item:remove(1)
		end
		Game.setStorageValue(QS["Storage.ChayenneKeyTime"], os.time() + 5 * 60)
		addEvent(Game.createItem, 60 * 1000, 2129, { x = 33075, y = 32591, z = 3 })
		item:transform(1946)
	elseif item.itemid == 1946 then
		item:transform(1945)
	end
end

QC.aid_A(chayenneLever, 55021)
chayenneLever:register()
