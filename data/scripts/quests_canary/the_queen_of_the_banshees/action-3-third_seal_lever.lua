-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local thirdSealLever = Action()

function thirdSealLever.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if item.itemid ~= 1946 then
		return false
	end

	local switchNum = QC.gsv(QS["Game.switchNum"])
	if switchNum == -1 then
		Game.setStorageValue(QS["Game.switchNum"], 1)
	end

	local table = thirdSealTable[switchNum]
	if not table then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U7_2.TheQueenOfTheBanshees.ThirdSeal"]) == 1 then
		return false
	end

	if player:getStorageValue(QS["Storage.Quest.U7_2.TheQueenOfTheBanshees.ThirdSeal"]) < 1 then
		if QC.uid_of(item) == table then
			item:transform(1945)
			Game.setStorageValue(QS["Game.switchNum"], QC.gsv(QS["Game.switchNum"]) + 1)
			toPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
			for i = 1, #thirdSealTable.effectPosition[switchNum] do
				Position(thirdSealTable.effectPosition[switchNum][i]):sendMagicEffect(CONST_ME_ENERGYHIT)
			end
			if QC.gsv(QS["Game.switchNum"]) == 6 then
				for i = 1, #thirdSealTable.coalBasinPosition do
					local positions = thirdSealTable.coalBasinPosition[i]
					Position(positions):removeItem(1485)
					Position(positions):createItem(1484)
				end
			end
		else
			toPosition:sendMagicEffect(CONST_ME_ENERGYHIT)
		end
	end
	return true
end

for uniqueRange = 30013, 30017 do
	QC.uid_A(thirdSealLever, uniqueRange)
end

thirdSealLever:register()
