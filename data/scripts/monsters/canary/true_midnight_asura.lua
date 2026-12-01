-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("True Midnight Asura")
local monster = {}

monster.description = "a true midnight asura"
monster.experience = 8200
monster.outfit = {
	lookType = 1068,
	lookHead = 0,
	lookBody = 76,
	lookLegs = 53,
	lookFeet = 0,
	lookAddons = 1,
	lookMount = 0,
}

monster.raceId = 1621
monster.Bestiary = {
	class = "Demon",
	race = BESTY_RACE_DEMON,
	toKill = 2500,
	FirstUnlock = 100,
	SecondUnlock = 1000,
	CharmsPoints = 50,
	Stars = 4,
	Occurrence = 0,
	Locations = "Asura Palace, Asura Vaults.",
}

monster.health = 9000
monster.maxHealth = 9000
monster.race = "blood"
monster.corpse = 48617
monster.speed = 170
monster.manaCost = 0

monster.changeTarget = {
	interval = 4000,
	chance = 10,
}

monster.strategiesTarget = {
	nearest = 100,
}

monster.flags = {
	summonable = false,
	attackable = true,
	hostile = true,
	convinceable = false,
	pushable = false,
	rewardBoss = false,
	illusionable = false,
	canPushItems = true,
	canPushCreatures = true,
	staticAttackChance = 80,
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
	{ id = "violet gem", chance = 1390 },
	{ id = "crystal coin", chance = 5760, maxCount = 1 },
	{ id = "royal star", chance = 4090, maxCount = 3 },
	{ id = 2152, chance = 100000, maxCount = 8 }, -- platinum coin
	{ id = 7368, chance = 9210, maxCount = 5 }, -- assassin star
	{ id = 2144, chance = 9870, maxCount = 2 }, -- black pearl
	{ id = 6558, chance = 20540 }, -- flask of demonic blood
	{ id = 6500, chance = 10730 }, -- demonic essence
	{ id = 2145, chance = 15630, maxCount = 2 }, -- small diamond
	{ id = 2149, chance = 7750, maxCount = 2 }, -- small emerald
	{ id = 2147, chance = 7830, maxCount = 2 }, -- small ruby
	{ id = 2146, chance = 12690, maxCount = 2 }, -- small sapphire
	{ id = 9970, chance = 8120, maxCount = 2 }, -- small topaz
	{ id = 7591, chance = 19960, maxCount = 2 }, -- great health potion
	{ id = 2143, chance = 8170, maxCount = 2 }, -- white pearl
	{ id = 7404, chance = 980 }, -- assassin dagger
	{ id = 2158, chance = 1020 }, -- blue gem
	{ id = 2656, chance = 900 }, -- blue robe
	{ id = 9971, chance = 900 }, -- gold ingot
	{ id = 41974, chance = 12440 }, -- golden lotus brooch
	{ id = 2185, chance = 3610 }, -- necrotic rod
	{ id = 41981, chance = 1820 }, -- oriental shoes
	{ id = 41975, chance = 12790 }, -- peacock feather fan
	{ id = 8889, chance = 930 }, -- skullcracker armor
	{ id = 2134, chance = 10060 }, -- silver brooch
	{ id = 2170, chance = 2020 }, -- silver amulet
	{ id = 5944, chance = 10020 }, -- soul orb
	{ id = 8902, chance = 900 }, -- spellbook of mind control
	{ id = 3967, chance = 2290 }, -- tribal mask
	{ id = 8910, chance = 990 }, -- underworld rod
	{ id = 2154, chance = 900 }, -- yellow gem
	{ id = 2124, chance = 930 }, -- crystal ring
	{ id = "small enchanted amethyst", chance = 1441, maxCount = 3 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -450 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_DEATHDAMAGE, minDamage = -500, maxDamage = -650, range = 5, effect = CONST_ME_MORTAREA, target = true }, --Death Missile
	{ name = "combat", interval = 2000, chance = 10, type = COMBAT_MANADRAIN, minDamage = -50, maxDamage = -280, range = 7, target = false },
	{ name = "combat", interval = 2000, chance = 10, type = COMBAT_LIFEDRAIN, minDamage = -100, maxDamage = -240, length = 8, spread = 0, effect = CONST_ME_PURPLEENERGY, target = false },
	{ name = "combat", interval = 2000, chance = 10, type = COMBAT_DEATHDAMAGE, minDamage = -500, maxDamage = -700, length = 8, spread = 0, effect = CONST_ME_BLACKSMOKE, target = false },
	{ name = "speed", interval = 2000, chance = 15, speedChange = -100, radius = 1, effect = CONST_ME_MAGIC_RED, target = true, duration = 30000 },
}

monster.defenses = {
	defense = 55,
	armor = 75,
	mitigation = 2.16,
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_HEALING, minDamage = 50, maxDamage = 100, effect = CONST_ME_MAGIC_BLUE, target = false },
	{ name = "speed", interval = 2000, chance = 15, speedChange = 320, effect = CONST_ME_MAGIC_RED, target = false, duration = 5000 },
	{ name = "invisible", interval = 2000, chance = 20, effect = CONST_ME_MAGIC_BLUE },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -10 },
	{ type = COMBAT_EARTHDAMAGE, percent = -10 },
	{ type = COMBAT_FIREDAMAGE, percent = 10 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 10 },
	{ type = COMBAT_HOLYDAMAGE, percent = 30 },
	{ type = COMBAT_DEATHDAMAGE, percent = 100 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
