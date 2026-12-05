-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Count Vlarkorth")
local monster = {}

monster.description = "Count Vlarkorth"
monster.experience = 55000
monster.outfit = {
	lookType = 1221,
	lookHead = 19,
	lookBody = 0,
	lookLegs = 83,
	lookFeet = 20,
	lookAddons = 1,
	lookMount = 0,
}


monster.health = 75000
monster.maxHealth = 75000
monster.race = "venom"
monster.corpse = 51599
monster.speed = 125
monster.manaCost = 0

monster.changeTarget = {
	interval = 4000,
	chance = 10,
}

monster.bosstiary = {
	bossRaceId = 1753,
	bossRace = RARITY_ARCHFOE,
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

monster.summon = {
	maxSummons = 4,
	summons = {
		{ name = "Soulless Minion", chance = 70, interval = 5500, count = 4 },
	},
}

monster.voices = {
	interval = 5000,
	chance = 10,
}

monster.loot = {
	{ id = "platinum coin", minCount = 1, maxCount = 5, chance = 100000 },
	{ id = "crystal coin", minCount = 0, maxCount = 2, chance = 50000 },
	{ id = "supreme health potion", minCount = 0, maxCount = 6, chance = 35000 },
	{ id = "ultimate mana potion", minCount = 0, maxCount = 20, chance = 32000 },
	{ id = "ultimate spirit potion", minCount = 0, maxCount = 20, chance = 32000 },
	{ id = "bullseye potion", minCount = 0, maxCount = 10, chance = 12000 },
	{ id = "mastermind potion", minCount = 0, maxCount = 10, chance = 12000 },
	{ id = "silver token", minCount = 0, maxCount = 2, chance = 8000 },
	{ id = "blue gem", chance = 9000 },
	{ id = 43542, chance = 5200 }, -- collar of blue plasma
	{ id = 43544, chance = 5200 }, -- collar of red plasma
	{ id = "blue gem", chance = 8500 },
	{ id = "gold ingot", minCount = 0, maxCount = 1, chance = 10000 },
	{ id = "green gem", chance = 8200 },
	{ id = "magic sulphur", chance = 6500 },
	{ id = 2156, chance = 8000 }, -- red gem
	{ id = 43529, chance = 5000 }, -- ring of blue plasma
	{ id = 43533, chance = 5000 }, -- ring of red plasma
	{ id = 43531, chance = 5000 }, -- ring of green plasma
	{ id = "skull staff", chance = 7000 },
	{ id = "yellow gem", chance = 8500 },
	{ id = "young lich worm", chance = 5500 },
	{ id = "bear skin", chance = 1600 },
	{ id = "embrace of nature", chance = 1100 },
	{ id = "giant emerald", chance = 1700 },
	{ id = "giant ruby", chance = 1900 },
	{ id = "giant sapphire", chance = 1800 },
	{ id = "medal of valiance", chance = 1200 },
	{ id = "terra helmet", chance = 700 },
	{ id = "final judgement", chance = 400 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -800, effect = CONST_ME_DRAWBLOOD },
	{ name = "combat", interval = 2300, chance = 20, type = COMBAT_LIFEDRAIN, minDamage = -250, maxDamage = -350, range = 1, effect = CONST_ME_MAGIC_RED, target = true },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_MANADRAIN, minDamage = -1, maxDamage = -250, length = 7, spread = 0, effect = CONST_ME_SMALLCLOUDS, target = false },
	{ name = "combat", interval = 2500, chance = 20, type = COMBAT_FIREDAMAGE, minDamage = -500, maxDamage = -1500, length = 7, spread = 0, effect = CONST_ME_HITBYFIRE, target = false },
}

monster.defenses = {
	defense = 25,
	armor = 78,
	--	mitigation = ???,
	{ name = "combat", interval = 2000, chance = 14, type = COMBAT_HEALING, minDamage = 150, maxDamage = 350, effect = CONST_ME_MAGIC_BLUE, target = false },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 5 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 5 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_DEATHDAMAGE, percent = -10 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
