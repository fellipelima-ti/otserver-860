-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Izcandar the Banished")
local monster = {}

monster.description = "Izcandar the Banished"
monster.experience = 55000
monster.outfit = {
	lookType = 1137,
	lookHead = 19,
	lookBody = 95,
	lookLegs = 76,
	lookFeet = 38,
	lookAddons = 2,
	lookMount = 0,
}

monster.bosstiary = {
	bossRaceId = 1699,
	bossRace = RARITY_NEMESIS,
}

monster.health = 320000
monster.maxHealth = 320000
monster.race = "blood"
monster.corpse = 6068
monster.speed = 125
monster.manaCost = 0


monster.changeTarget = {
	interval = 4000,
	chance = 10,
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
	targetDistance = 1,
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

monster.voices = {
	interval = 5000,
	chance = 10,
}

monster.loot = {
	{ id = 43529, chance = 6250 }, -- ring of blue plasma
	{ id = 43531, chance = 16670 }, -- ring of green plasma
	{ id = 43531, chance = 3130 }, -- ring of green plasma
	{ id = 43542, chance = 33330 }, -- collar of blue plasma
	{ id = 43542, chance = 9380 }, -- collar of blue plasma
	{ id = 43543, chance = 12500 }, -- collar of green plasma
	{ id = 43544, chance = 9380 }, -- collar of red plasma
	{ id = 2156, chance = 33330 }, -- red gem
	{ id = 2453, chance = 3130 }, -- arcane staff
	{ id = "berserk potion", chance = 18750 },
	{ id = "blue gem", chance = 50000 },
	{ id = "bullseye potion", chance = 25000 },
	{ id = "chaos mace", chance = 9380 },
	{ id = "crystal coin", chance = 33330, maxCount = 3 },
	{ id = "energy bar", chance = 100000 },
	{ id = "energy bar", chance = 93750 },
	{ id = "giant sapphire", chance = 3130 },
	{ id = 7633, chance = 33330 }, -- giant shimmering pearl
	{ id = "gold ingot", chance = 33330 },
	{ id = "gold token", chance = 71880 },
	{ id = "green gem", chance = 21880, maxCount = 2 },
	{ id = "huge chunk of crude iron", chance = 33330 },
	{ id = "izcandar's snow globe", chance = 3130 },
	{ id = "izcandar's sundial", chance = 3130 },
	{ id = "magic sulphur", chance = 16670 },
	{ id = "mastermind potion", chance = 9380 },
	{ id = "mysterious remains", chance = 93750 },
	{ id = "piggy bank", chance = 93750 },
	{ id = "platinum coin", chance = 100000, maxCount = 9 },
	{ id = "pomegranate", chance = 16670 },
	{ id = "ring of the sky", chance = 12500 },
	{ id = "royal star", chance = 50000, maxCount = 199 },
	{ id = "silver token", chance = 100000, maxCount = 2 },
	{ id = "skull staff", chance = 6250 },
	{ id = "soul stone", chance = 16670 },
	{ id = "summerblade", chance = 3130 },
	{ id = "supreme health potion", chance = 66670, maxCount = 14 },
	{ id = "ultimate mana potion", chance = 56250, maxCount = 20 },
	{ id = "ultimate spirit potion", chance = 66670, maxCount = 5 },
	{ id = "violet gem", chance = 3130 },
	{ id = "winterblade", chance = 6250 },
	{ id = "yellow gem", chance = 34380, maxCount = 2 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -1000 },
	{ name = "combat", interval = 3600, chance = 17, type = COMBAT_FIREDAMAGE, minDamage = -500, maxDamage = -1500, length = 5, spread = 2, effect = CONST_ME_FIREAREA, target = false },
	{ name = "combat", interval = 4100, chance = 20, type = COMBAT_FIREDAMAGE, minDamage = -500, maxDamage = -2000, length = 8, spread = 0, effect = CONST_ME_FIREAREA, target = false },
	{ name = "combat", interval = 4700, chance = 17, type = COMBAT_ICEDAMAGE, minDamage = -500, maxDamage = -1500, length = 5, spread = 2, effect = CONST_ME_ICEATTACK, target = false },
	{ name = "combat", interval = 3100, chance = 20, type = COMBAT_ICEDAMAGE, minDamage = -500, maxDamage = -2000, length = 8, spread = 0, effect = CONST_ME_ICETORNADO, target = false },
	{ name = "speed", interval = 2000, chance = 15, speedChange = -700, radius = 1, effect = CONST_ME_MAGIC_RED, target = true, duration = 30000 },
}

monster.defenses = {
	defense = 60,
	armor = 60,
	--	mitigation = ???,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 5 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 0 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_DEATHDAMAGE, percent = 10 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
