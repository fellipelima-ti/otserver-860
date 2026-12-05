-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("The Nightmare Beast")
local monster = {}

monster.description = "The Nightmare Beast"
monster.experience = 75000
monster.outfit = {
	lookType = 1144,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.health = 850000
monster.maxHealth = 850000
monster.race = "blood"
monster.corpse = 50159
monster.speed = 125
monster.manaCost = 0


monster.changeTarget = {
	interval = 4000,
	chance = 10,
}

monster.bosstiary = {
	bossRaceId = 1718,
	bossRace = RARITY_ARCHFOE,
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
	{ id = 43542, chance = 6450 }, -- collar of blue plasma
	{ id = 43529, chance = 3230 }, -- ring of blue plasma
	{ id = 43531, chance = 16129 }, -- ring of green plasma
	{ id = 43533, chance = 9680 }, -- ring of red plasma
	{ id = 43543, chance = 9680 }, -- collar of green plasma
	{ id = 43544, chance = 12900 }, -- collar of red plasma
	{ id = 50342, chance = 2830 }, -- enchanted sleep shawl
	{ id = 2156, chance = 41940, maxCount = 2 }, -- red gem
	{ id = "abyss hammer", chance = 2830 },
	{ id = 2453, chance = 3130 }, -- arcane staff
	{ id = "beast's nightmare-cushion", chance = 3770 },
	{ id = "berserk potion", chance = 16129, maxCount = 9 },
	{ id = "blue gem", chance = 6450 },
	{ id = "bullseye potion", chance = 32259, maxCount = 19 },
	{ id = "chaos mace", chance = 10380 },
	{ id = "crystal coin", chance = 22580, maxCount = 3 },
	{ id = "dark whispers", chance = 3230 },
	{ id = "dragon figurine", chance = 7550 },
	{ id = "energy bar", chance = 91510 },
	{ id = "giant emerald", chance = 1890 },
	{ id = "giant ruby", chance = 6450 },
	{ id = "giant sapphire", chance = 2830 },
	{ id = 7633, chance = 9680 }, -- giant shimmering pearl
	{ id = "gold ingot", chance = 16129 },
	{ id = "gold token", chance = 64150 },
	{ id = "green gem", chance = 19350 },
	{ id = "huge chunk of crude iron", chance = 38710 },
	{ id = "ice shield", chance = 9680 },
	{ id = "magic sulphur", chance = 8490 },
	{ id = "mastermind potion", chance = 12900, maxCount = 18 },
	{ id = "mysterious remains", chance = 93400 },
	{ id = "piggy bank", chance = 100000 },
	{ id = "piggy bank", chance = 94340 },
	{ id = "platinum coin", chance = 100000, maxCount = 9 },
	{ id = "purple tendril lantern", chance = 6600 },
	{ id = "ring of the sky", chance = 4720 },
	{ id = "royal star", chance = 48390, maxCount = 193 },
	{ id = "silver token", chance = 98110, maxCount = 4 },
	{ id = "skull staff", chance = 12900 },
	{ id = "soul stone", chance = 4720 },
	{ id = "supreme health potion", chance = 58060, maxCount = 29 },
	{ id = "turquoise tendril lantern", chance = 7550 },
	{ id = "ultimate mana potion", chance = 64519, maxCount = 29 },
	{ id = "ultimate spirit potion", chance = 58060, maxCount = 24 },
	{ id = "violet gem", chance = 6450 },
	{ id = "yellow gem", chance = 45160, maxCount = 2 },
}

monster.attacks = {
	{ name = "combat", interval = 2000, chance = 100, type = COMBAT_PHYSICALDAMAGE, minDamage = -1000, maxDamage = -3500, target = true }, -- basic attack (1000-3500)
	{ name = "death beam", interval = 2000, chance = 25, minDamage = -1000, maxDamage = -2100, target = false }, -- -_death_beam(1000-2100)
	{ name = "big death wave", interval = 2000, chance = 25, minDamage = -1000, maxDamage = -2000, target = false }, -- -_death_wave(1000-2000)
	{ name = "combat", interval = 2000, chance = 25, type = COMBAT_DEATHDAMAGE, minDamage = -700, maxDamage = -1000, radius = 5, effect = CONST_ME_MORTAREA, target = false }, -- -_great_death_bomb(700-1000)
}

monster.defenses = {
	defense = 160,
	armor = 160,
	--	mitigation = ???,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 20 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 35 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = 15 },
	{ type = COMBAT_DEATHDAMAGE, percent = 0 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
