-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Zavarash")
local monster = {}

monster.description = "Zavarash"
monster.experience = 21000
monster.outfit = {
	lookType = 12,
	lookHead = 0,
	lookBody = 15,
	lookLegs = 57,
	lookFeet = 85,
	lookAddons = 0,
	lookMount = 0,
}

monster.health = 35000
monster.maxHealth = 35000
monster.race = "blood"
monster.corpse = 6068
monster.speed = 220
monster.manaCost = 0

monster.changeTarget = {
	interval = 2000,
	chance = 25,
}

monster.strategiesTarget = {
	nearest = 70,
	health = 10,
	damage = 10,
	random = 10,
}

monster.flags = {
	summonable = false,
	attackable = true,
	hostile = true,
	convinceable = false,
	pushable = false,
	rewardBoss = true,
	illusionable = false,
	canPushItems = true,
	canPushCreatures = true,
	staticAttackChance = 90,
	targetDistance = 4,
	runHealth = 0,
	healthHidden = false,
	isBlockable = false,
	canWalkOnEnergy = true,
	canWalkOnFire = true,
	canWalkOnPoison = true,
}

monster.light = {
	level = 0,
	color = 0,
}

monster.summon = {
	maxSummons = 2,
	summons = {
		{ name = "dark torturer", chance = 100, interval = 1000, count = 2 },
	},
}

monster.voices = {
	interval = 5000,
	chance = 10,
	{ text = "Harrr, Harrr!", yell = false },
}

monster.loot = {
	{ id = 40062, chance = 100000 }, -- cluster of solace
	{ id = 2148, chance = 100000, maxCount = 197 }, -- gold coin
	{ id = 2152, chance = 100000, maxCount = 50 }, -- platinum coin
	{ id = 5954, chance = 100000 }, -- demon horn
	{ id = 40264, chance = 60000 }, -- unrealized dream
	{ id = 6500, chance = 60000 }, -- demonic essence
	{ id = 7632, chance = 40000 }, -- giant shimmering pearl (green)
	{ id = 36120, chance = 40000, maxCount = 8 }, -- violet crystal shard
	{ id = 7590, chance = 34440, maxCount = 10 }, -- great mana potion
	{ id = 8473, chance = 34440, maxCount = 10 }, -- ultimate health potion
	{ id = 8472, chance = 34440, maxCount = 5 }, -- great spirit potion
	{ id = 36119, chance = 30000, maxCount = 8 }, -- blue crystal shard
	{ id = 36121, chance = 30000, maxCount = 8 }, -- green crystal shard
	{ id = 2155, chance = 20000 }, -- green gem
	{ id = 2515, chance = 15030 }, -- guardian shield
	{ id = 2427, chance = 15030 }, -- guardian halberd
	{ id = 2158, chance = 15030 }, -- blue gem
	{ id = 9971, chance = 15030 }, -- gold ingot
	{ id = 7428, chance = 15030 }, -- bonebreaker
	{ id = 2452, chance = 12940 }, -- heavy mace
	{ id = 2519, chance = 11540 }, -- crown shield
	{ id = 40276, chance = 10000 }, -- dream warden mask
	{ id = 8891, chance = 9620 }, -- paladin armor
	{ id = 7387, chance = 8390 }, -- diamond sceptre
	{ id = 2520, chance = 6290 }, -- demon shield
	{ id = 2514, chance = 1400 }, -- mastermind shield
	{ id = 7431, chance = 700 }, -- demonbone
	{ id = 8877, chance = 350 }, -- lavos armor
	{ id = 8928, chance = 170 }, -- obsidian truncheon
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -600 },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_PHYSICALDAMAGE, minDamage = 0, maxDamage = -6000, range = 7, shootEffect = CONST_ANI_THROWINGKNIFE, target = false },
}

monster.defenses = {
	defense = 65,
	armor = 55,
	--	mitigation = ???,
	{ name = "combat", interval = 2000, chance = 30, type = COMBAT_HEALING, minDamage = 400, maxDamage = 600, radius = 8, effect = CONST_ME_MAGIC_BLUE, target = false },
	{ name = "speed", interval = 2000, chance = 18, speedChange = 784, effect = CONST_ME_MAGIC_GREEN, target = false, duration = 7000 },
	{ name = "invisible", interval = 2000, chance = 20, effect = CONST_ME_MAGIC_BLUE },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 10 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 40 },
	{ type = COMBAT_EARTHDAMAGE, percent = 40 },
	{ type = COMBAT_FIREDAMAGE, percent = 30 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 40 },
	{ type = COMBAT_HOLYDAMAGE, percent = -20 },
	{ type = COMBAT_DEATHDAMAGE, percent = 35 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = true },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
