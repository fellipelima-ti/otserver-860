-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Alptramun")
local monster = {}

monster.description = "Alptramun"
monster.experience = 55000
monster.outfit = {
	lookType = 1143,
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
monster.corpse = 50155
monster.speed = 125
monster.manaCost = 0


monster.changeTarget = {
	interval = 4000,
	chance = 10,
}

monster.bosstiary = {
	bossRaceId = 1698, -- or 1715 need test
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
}

monster.loot = {
	{ id = 43529, chance = 7500 }, -- ring of blue plasma
	{ id = 43531, chance = 8330 }, -- ring of green plasma
	{ id = 43533, chance = 7500 }, -- ring of red plasma
	{ id = 43542, chance = 10000 }, -- collar of blue plasma
	{ id = 43542, chance = 20000 }, -- collar of blue plasma
	{ id = 43543, chance = 15000 }, -- collar of green plasma
	{ id = 2156, chance = 27500, maxCount = 2 }, -- red gem
	{ id = "abyss hammer", chance = 2500 },
	{ id = "alptramun's toothbrush", chance = 7500 },
	{ id = "berserk potion", chance = 12500 },
	{ id = "blue gem", chance = 20000, maxCount = 2 },
	{ id = "bullseye potion", chance = 12500 },
	{ id = "chaos mace", chance = 10000 },
	{ id = "crunor idol", chance = 7500 },
	{ id = "crystal coin", chance = 20000 },
	{ id = "dream shroud", chance = 10000 },
	{ id = "energy bar", chance = 92500 },
	{ id = "giant ruby", chance = 2500 },
	{ id = 7633, chance = 7500 }, -- giant shimmering pearl
	{ id = "gold ingot", chance = 20000 },
	{ id = "gold token", chance = 75000, maxCount = 2 },
	{ id = "green gem", chance = 20000, maxCount = 2 },
	{ id = "huge chunk of crude iron", chance = 37500 },
	{ id = "magic sulphur", chance = 7500 },
	{ id = "mastermind potion", chance = 60000, maxCount = 11 },
	{ id = "mysterious remains", chance = 92500 },
	{ id = "pair of dreamwalkers", chance = 5000 },
	{ id = "piggy bank", chance = 92500 },
	{ id = "platinum coin", chance = 100000, maxCount = 7 },
	{ id = "pomegranate", chance = 22500 },
	{ id = "purple tendril lantern", chance = 2500 },
	{ id = "ring of the sky", chance = 5000 },
	{ id = "royal star", chance = 60000, maxCount = 194 },
	{ id = "silver token", chance = 100000, maxCount = 5 },
	{ id = "skull staff", chance = 32500 },
	{ id = "soul stone", chance = 5000 },
	{ id = "supreme health potion", chance = 60000, maxCount = 24 },
	{ id = "ultimate mana potion", chance = 52500, maxCount = 20 },
	{ id = "ultimate spirit potion", chance = 80000, maxCount = 24 },
	{ id = "violet gem", chance = 17500 },
	{ id = "yellow gem", chance = 32500, maxCount = 2 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -200, maxDamage = -1000 },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_DEATHDAMAGE, minDamage = -700, maxDamage = -2000, range = 7, length = 6, spread = 0, shootEffect = CONST_ANI_POISON, effect = CONST_ME_HITBYPOISON, target = false },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_DEATHDAMAGE, minDamage = -400, maxDamage = -700, range = 3, length = 6, spread = 0, effect = CONST_ME_MORTAREA, target = false },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_FIREDAMAGE, minDamage = -200, maxDamage = -500, range = 3, length = 6, spread = 0, effect = CONST_ME_HITBYFIRE, target = false },
	{ name = "stone shower rune", interval = 2000, chance = 10, minDamage = -230, maxDamage = -450, range = 7, target = false },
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
	{ type = COMBAT_ICEDAMAGE, percent = 20 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_DEATHDAMAGE, percent = 100 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
