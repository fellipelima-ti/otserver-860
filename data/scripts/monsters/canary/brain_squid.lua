-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Brain Squid")
local monster = {}

monster.description = "a brain squid"
monster.experience = 17672
monster.outfit = {
	lookType = 1059,
	lookHead = 17,
	lookBody = 41,
	lookLegs = 77,
	lookFeet = 57,
	lookAddons = 0,
	lookMount = 0,
}

monster.raceId = 1653
monster.Bestiary = {
	class = "Magical",
	race = BESTY_RACE_MAGICAL,
	toKill = 2500,
	FirstUnlock = 100,
	SecondUnlock = 1000,
	CharmsPoints = 50,
	Stars = 4,
	Occurrence = 0,
	Locations = "Secret Library (energy section).",
}

monster.health = 18000
monster.maxHealth = 18000
monster.race = "undead"
monster.corpse = 48582
monster.speed = 215
monster.manaCost = 0

monster.changeTarget = {
	interval = 5000,
	chance = 8,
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
	{ text = "tzzzz tzzzzz tzzzzz", yell = false },
	{ text = "tzuuuumme tzuuummmmee", yell = false },
}

monster.loot = {
	{ id = "violet crystal shard", chance = 900, maxCount = 4 },
	{ id = "platinum coin", chance = 100000, maxCount = 12 },
	{ id = "glowing rune", chance = 900, maxCount = 4 },
	{ id = "instable proto matter", chance = 1200, maxCount = 4 },
	{ id = "energy ball", chance = 1200, maxCount = 4 },
	{ id = "energy bar", chance = 1200, maxCount = 4 },
	{ id = "energy drink", chance = 1200, maxCount = 4 },
	{ id = "odd organ", chance = 1200, maxCount = 4 },
	{ id = "frozen lightning", chance = 1200, maxCount = 4 },
	{ id = 48568, chance = 1200, maxCount = 3 }, -- inkwell
	{ id = "small ruby", chance = 1200, maxCount = 4 },
	{ id = "violet gem", chance = 1200, maxCount = 4 },
	{ id = "blue crystal splinter", chance = 1200, maxCount = 4 },
	{ id = "cyan crystal fragment", chance = 1200, maxCount = 4 },
	{ id = "ultimate mana potion", chance = 1200, maxCount = 4 },
	{ id = "piece of dead brain", chance = 1200, maxCount = 4 },
	{ id = "wand of defiance", chance = 800 },
	{ id = "lightning headband", chance = 950 },
	{ id = "lightning pendant", chance = 850 },
	{ id = "might ring", chance = 1300 },
	{ id = "slime heart", chance = 1200, maxCount = 4 },
	{ id = 43544, chance = 560 }, -- collar of red plasma
	{ id = 43542, chance = 560 }, -- collar of blue plasma
	{ id = 43543, chance = 560 }, -- collar of green plasma
	{ id = 43533, chance = 560 }, -- ring of red plasma
	{ id = 43529, chance = 560 }, -- ring of blue plasma
	{ id = 43531, chance = 560 }, -- ring of green plasma
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -100, maxDamage = -200 },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_ENERGYDAMAGE, minDamage = -200, maxDamage = -470, range = 7, shootEffect = CONST_ANI_ENERGY, target = false },
	{ name = "combat", interval = 2000, chance = 13, type = COMBAT_ENERGYDAMAGE, minDamage = -200, maxDamage = -505, radius = 3, effect = CONST_ME_ENERGYAREA, target = false },
}

monster.defenses = {
	defense = 40,
	armor = 78,
	mitigation = 2.16,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 100 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 0 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = 100 },
	{ type = COMBAT_DEATHDAMAGE, percent = -15 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
