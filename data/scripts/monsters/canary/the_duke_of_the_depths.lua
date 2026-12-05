-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("The Duke of the Depths")
local monster = {}

monster.description = "The Duke Of The Depths"
monster.experience = 300000
monster.outfit = {
	lookType = 1047,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}


monster.health = 350000
monster.maxHealth = 350000
monster.race = "blood"
monster.corpse = 47641
monster.speed = 135
monster.manaCost = 0

monster.changeTarget = {
	interval = 5000,
	chance = 50,
}

monster.bosstiary = {
	bossRaceId = 1520,
	bossRace = RARITY_BANE,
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
	{ text = "SzzzSzzz!", yell = false },
	{ text = "Chhhhhh!", yell = false },
}

monster.loot = {
	{ id = "platinum coin", chance = 100000, maxCount = 63 },
	{ id = "mastermind potion", chance = 100000 },
	{ id = "stone skin amulet", chance = 100000 },
	{ id = 47713, chance = 100000 }, -- heavy crystal fragment
	{ id = "wand of inferno", chance = 75000 },
	{ id = "great mana potion", chance = 64580, maxCount = 18 },
	{ id = "blue crystal shard", chance = 60420 },
	{ id = "fire axe", chance = 58330 },
	{ id = "ultimate health potion", chance = 52080, maxCount = 18 },
	{ id = "fire sword", chance = 52080 },
	{ id = "great spirit potion", chance = 45830, maxCount = 18 },
	{ id = "luminous orb", chance = 37500 },
	{ id = "damaged worm head", chance = 27080 },
	{ id = "small amethyst", chance = 25000 },
	{ id = "small diamond", chance = 20830 },
	{ id = 9822, chance = 20830 },
	{ id = "green gem", chance = 18750 },
	{ id = 9816, chance = 18750 },
	{ id = "silver token", chance = 16670 },
	{ id = "giant tentacle", chance = 16670 },
	{ id = "yellow gem", chance = 16670 },
	{ id = "blue gem", chance = 16670 },
	{ id = "small ruby", chance = 14580 },
	{ id = 7632, chance = 14580 }, -- giant shimmering pearl
	{ id = "magic sulphur", chance = 14580 },
	{ id = "huge chunk of crude iron", chance = 12500 },
	{ id = 2156, chance = 12500 }, -- red gem
	{ id = "small topaz", chance = 10420 },
	{ id = "small emerald", chance = 10420 },
	{ id = "muck rod", chance = 10420 },
	{ id = "gold token", chance = 10420 },
	{ id = "crystal coin", chance = 6250 },
	{ id = "gnome shield", chance = 4170 },
	{ id = "crystalline armor", chance = 4170 },
	{ id = "gnome sword", chance = 4170 },
	{ id = "terra mantle", chance = 2080 },
	{ id = "violet gem", chance = 2080 },
	{ id = "gnome legs", chance = 3390 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -800 },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_FIREDAMAGE, minDamage = 0, maxDamage = -1000, range = 3, length = 6, spread = 8, effect = CONST_ME_FIREAREA, target = false },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_FIREDAMAGE, minDamage = 0, maxDamage = -1000, range = 3, length = 9, spread = 4, effect = CONST_ME_HITBYFIRE, target = false },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_PHYSICALDAMAGE, minDamage = -135, maxDamage = -1000, radius = 2, effect = CONST_ME_EXPLOSIONAREA, target = false },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_PHYSICALDAMAGE, minDamage = 0, maxDamage = -1000, radius = 8, effect = CONST_ME_HITAREA, target = false },
}

monster.defenses = {
	defense = 160,
	armor = 160,
	--	mitigation = ???,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 0 },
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

monster.heals = {
	{ type = COMBAT_FIREDAMAGE, percent = 100 },
}

mType:register(monster)
