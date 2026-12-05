-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Malofur Mangrinder")
local monster = {}

monster.description = "Malofur Mangrinder"
monster.experience = 55000
monster.outfit = {
	lookType = 1120,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.health = 320000
monster.maxHealth = 320000
monster.race = "blood"
monster.corpse = 50017
monster.speed = 125
monster.manaCost = 0


monster.changeTarget = {
	interval = 4000,
	chance = 10,
}

monster.bosstiary = {
	bossRaceId = 1696,
	bossRace = RARITY_NEMESIS,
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
	{ text = "RAAAARGH! I'M MASHING YE TO DUST BOOM!", yell = true },
	{ text = "BOOOM!", yell = true },
	{ text = "BOOOOM!!!", yell = true },
	{ text = "BOOOOOM!!!", yell = true },
}

monster.loot = {
	{ id = 43544, chance = 22220 }, -- collar of red plasma
	{ id = 43529, chance = 13890 }, --  ring of blue plasma
	{ id = 43531, chance = 8330 }, -- ring of green plasma
	{ id = 43542, chance = 8330 }, -- collar of blue plasma
	{ id = 43543, chance = 16670 }, -- collar of green plasma
	{ id = 2156, chance = 47220 }, -- red gem
	{ id = "berserk potion", chance = 20000 },
	{ id = "blue gem", chance = 20000 },
	{ id = "bullseye potion", chance = 20000 },
	{ id = "chaos mace", chance = 8330 },
	{ id = "crystal coin", chance = 25000, maxCount = 2 },
	{ id = "energy bar", chance = 88890 },
	{ id = 7633, chance = 8330 }, -- giant shimmering pearl
	{ id = "gold ingot", chance = 22220 },
	{ id = "gold token", chance = 60000, maxCount = 3 },
	{ id = "green gem", chance = 11110 },
	{ id = "huge chunk of crude iron", chance = 40000 },
	{ id = "magic sulphur", chance = 5560 },
	{ id = "mastermind potion", chance = 22220 },
	{ id = "mysterious remains", chance = 88890 },
	{ id = "piggy bank", chance = 97220 },
	{ id = "platinum coin", chance = 100000, maxCount = 8 },
	{ id = "pomegranate", chance = 16670 },
	{ id = "resizer", chance = 2780 },
	{ id = 43533, chance = 5560 }, -- ring of red plasma
	{ id = "ring of the sky", chance = 2780 },
	{ id = "royal star", chance = 52780 },
	{ id = "silver token", chance = 91670, maxCount = 3 },
	{ id = "skull staff", chance = 8330 },
	{ id = "soul stone", chance = 8330 },
	{ id = "supreme health potion", chance = 80000, maxCount = 29 },
	{ id = "ultimate mana potion", chance = 55560, maxCount = 20 },
	{ id = "ultimate spirit potion", chance = 80000, maxCount = 13 },
	{ id = "violet gem", chance = 8330 },
	{ id = "yellow gem", chance = 44440, maxCount = 2 },
}

monster.attacks = {
	{ name = "combat", interval = 2000, chance = 100, type = COMBAT_PHYSICALDAMAGE, minDamage = -400, maxDamage = -2500, target = true }, -- basic attack
	{ name = "combat", interval = 2000, chance = 10, type = COMBAT_PHYSICALDAMAGE, minDamage = -400, maxDamage = -5500, effect = CONST_ME_GROUNDSHAKER, radius = 4, target = false }, -- groundshaker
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
	{ type = COMBAT_FIREDAMAGE, percent = 100 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_DEATHDAMAGE, percent = 0 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
