-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local config = {
	["gaffir"] = {
		stor = QS["Storage.Quest.U12_20.GraveDanger.GaffirKilled"],
	},
	["custodian"] = {
		stor = QS["Storage.Quest.U12_20.GraveDanger.CustodianKilled"],
	},
	["guard captain quaid"] = {
		stor = QS["Storage.Quest.U12_20.GraveDanger.QuaidKilled"],
	},
	["scarlett etzel"] = {
		stor = QS["Storage.Quest.U12_20.GraveDanger.ScarlettKilled"],
	},
	["earl osam"] = {
		stor = QS["Storage.Quest.U12_20.GraveDanger.Bosses.EarlOsam.Killed"],
		extra = {
			stor = QS["Storage.Quest.U12_20.GraveDanger.Graves.Cormaya"],
			value = 1,
		},
	},
	["count vlarkorth"] = {
		stor = QS["Storage.Quest.U12_20.GraveDanger.Bosses.CountVlarkorth.Killed"],
		extra = {
			stor = QS["Storage.Quest.U12_20.GraveDanger.Graves.Edron"],
			value = 1,
		},
	},
	["sir baeloc"] = {
		stor = QS["Storage.Quest.U12_20.GraveDanger.Bosses.BaelocNictros.Killed"],
		extra = {
			stor = QS["Storage.Quest.U12_20.GraveDanger.Graves.Darashia"],
			value = 1,
		},
	},
	["duke krule"] = {
		stor = QS["Storage.Quest.U12_20.GraveDanger.Bosses.DukeKrule.Killed"],
		extra = {
			stor = QS["Storage.Quest.U12_20.GraveDanger.Graves.Thais"],
			value = 1,
		},
	},
	["lord azaram"] = {
		stor = QS["Storage.Quest.U12_20.GraveDanger.Bosses.LordAzaram.Killed"],
		extra = {
			stor = QS["Storage.Quest.U12_20.GraveDanger.Graves.Ghostlands"],
			value = 1,
		},
	},
	["king zelos"] = {
		stor = QS["Storage.Quest.U12_20.GraveDanger.Bosses.KingZelos.Killed"],
	},
}

local grave_danger_death = CreatureEvent("grave_danger_death")

function grave_danger_death.onDeath(creature, corpse, killer, mostDamageKiller)
	local bossConfig = config[creature:getName():lower()]

	if not bossConfig then
		return true
	end

	local attackers = creature:getDamageMap()
	for attackerId, _ in pairs(attackers) do
		local player = Player(attackerId)
		if player and player:getStorageValue(bossConfig.stor) < 1 then
			player:setStorageValue(bossConfig.stor, 1)

			if creature:getName():lower() == "scarlett etzel" then
				player:addAchievement("A Study in Scarlett")
			end

			if bossConfig.extra then
				player:setStorageValue(bossConfig.extra.stor, bossConfig.extra.value)
				local graves = player:getStorageValue(QS["Storage.Quest.U12_20.GraveDanger.Graves.Progress"])
				player:setStorageValue(QS["Storage.Quest.U12_20.GraveDanger.Graves.Progress"], graves + 1)
			end
		end
	end

	return true
end

grave_danger_death:register()
