-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local config = {
	[24830] = {
		storage = QS["Storage.Quest.U10_90.FerumbrasAscension.Razzagorn"],
		cooldownStorage = QS["Storage.Quest.U10_90.FerumbrasAscension.RazzagornTimer"],
		bossName = "Razzagorn",
	},
	[24831] = {
		storage = QS["Storage.Quest.U10_90.FerumbrasAscension.Ragiaz"],
		cooldownStorage = QS["Storage.Quest.U10_90.FerumbrasAscension.RagiazTimer"],
		bossName = "Ragiaz",
	},
	[24832] = {
		storage = QS["Storage.Quest.U10_90.FerumbrasAscension.Zamulosh"],
		cooldownStorage = QS["Storage.Quest.U10_90.FerumbrasAscension.ZamuloshTimer"],
		bossName = "Zamulosh",
	},
	[24833] = {
		storage = QS["Storage.Quest.U10_90.FerumbrasAscension.Mazoran"],
		cooldownStorage = QS["Storage.Quest.U10_90.FerumbrasAscension.MazoranTimer"],
		bossName = "Mazoran",
	},
	[24834] = {
		storage = QS["Storage.Quest.U10_90.FerumbrasAscension.Tarbaz"],
		cooldownStorage = QS["Storage.Quest.U10_90.FerumbrasAscension.TarbazTimer"],
		bossName = "Tarbaz",
	},
	[24835] = {
		storage = QS["Storage.Quest.U10_90.FerumbrasAscension.Shulgrax"],
		cooldownStorage = QS["Storage.Quest.U10_90.FerumbrasAscension.ShulgraxTimer"],
		bossName = "Shulgrax",
	},
	[24836] = {
		storage = QS["Storage.Quest.U10_90.FerumbrasAscension.Plagirath"],
		cooldownStorage = QS["Storage.Quest.U10_90.FerumbrasAscension.PlagirathTimer"],
		bossName = "Plagirath",
	},
}

local bossTeleport = MoveEvent()

function bossTeleport.onStepIn(creature, item, position, fromPosition)
	local teleportConfig = config[QC.aid_of(item)]
	if not teleportConfig then
		return false
	end
	local player = creature:getPlayer()
	if not player then
		return true
	end

	local cooldownStorage = teleportConfig.cooldownStorage
	local bossName = teleportConfig.bossName
	local cooldownTime = player:getStorageValue(cooldownStorage)

	if cooldownTime > os.time() then
		local remainingTime = cooldownTime - os.time()
		local hours = math.floor(remainingTime / 3600)
		local minutes = math.floor((remainingTime % 3600) / 60)
		player:teleportTo(fromPosition)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	if player:getStorageValue(teleportConfig.storage) ~= 1 then
		player:teleportTo(fromPosition)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	return true
end

bossTeleport:type("stepin")

for index, value in pairs(config) do
	QC.aid_M(bossTeleport, index)
end

bossTeleport:register()
