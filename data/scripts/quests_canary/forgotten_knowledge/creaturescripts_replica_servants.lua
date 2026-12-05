-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local servants = {
	["golden servant replica"] = {
		storage = QS["Storage.Quest.U11_02.ForgottenKnowledge.GoldenServant"],
		playerStorage = QS["Storage.Quest.U11_02.ForgottenKnowledge.GoldenServantCounter"],
	},
	["diamond servant replica"] = {
		storage = QS["Storage.Quest.U11_02.ForgottenKnowledge.DiamondServant"],
		playerStorage = QS["Storage.Quest.U11_02.ForgottenKnowledge.DiamondServantCounter"],
	},
}
local replicaServant = CreatureEvent("ReplicaServantDeath")
function replicaServant.onDeath(creature, _corpse, _lastHitKiller, mostDamageKiller)
	local bossConfig = servants[creature:getName():lower()]
	if not bossConfig then
		return true
	end
	if bossConfig.storage < 0 then
		Game.setStorageValue(bossConfig.storage, 0)
	end
	Game.setStorageValue(bossConfig.storage, QC.gsv(bossConfig.storage) + 1)
	if QC.gsv(QS["Storage.Quest.U11_02.ForgottenKnowledge.GoldenServant"]) >= 5 and QC.gsv(QS["Storage.Quest.U11_02.ForgottenKnowledge.DiamondServant"]) >= 5 then
		if not Tile(Position(32815, 32870, 13)):getItemById(11796) then
			local teleport = Game.createItem(11796, 1, Position(32815, 32870, 13))
			if teleport then
				teleport:setActionId(26665)
			end
		end
	end
	local player = Player(mostDamageKiller)
	if not player then
		return true
	end
	if player:getStorageValue(bossConfig.playerStorage) < 0 then
		player:setStorageValue(bossConfig.playerStorage, 0)
	end
	player:setStorageValue(bossConfig.playerStorage, player:getStorageValue(bossConfig.playerStorage) + 1)
	return true
end

replicaServant:register()
