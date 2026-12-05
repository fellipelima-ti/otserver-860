-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Sister Hetai")
local monster = {}

monster.description = "Sister Hetai"
monster.experience = 20500
monster.outfit = {
	lookType = 1199,
	lookHead = 114,
	lookBody = 19,
	lookLegs = 94,
	lookFeet = 78,
	lookAddons = 0,
	lookMount = 0,
}

monster.health = 25000
monster.maxHealth = 25000
monster.race = "blood"
monster.corpse = 51419
monster.speed = 115
monster.manaCost = 0

monster.changeTarget = {
	interval = 4000,
	chance = 10,
}

monster.bosstiary = {
	bossRaceId = 2104,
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
	rewardBoss = false,
	illusionable = false,
	canPushItems = true,
	canPushCreatures = true,
	staticAttackChance = 70,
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
	{ id = "dagger", chance = 5052 },
	{ id = "crystal coin", chance = 4323, maxCount = 1 },
	{ id = "sacred tree amulet", chance = 781 },
	{ id = "gold ingot", chance = 677, maxCount = 1 },
	{ id = "lightning headband", chance = 469 },
	{ id = "underworld rod", chance = 469 },
	{ id = "violet gem", chance = 469 },
	{ id = "wand of cosmic energy", chance = 469 },
	{ id = "onyx chip", chance = 417 },
	{ id = "rainbow quartz", chance = 417 },
	{ id = "small diamond", chance = 417 },
	{ id = "wand of inferno", chance = 417 },
	{ id = "knight armor", chance = 365 },
	{ id = "lightning pendant", chance = 365 },
	{ id = "small emerald", chance = 365 },
	{ id = "focus cape", chance = 313 },
	{ id = "magma coat", chance = 313 },
	{ id = 2214, chance = 313 }, -- ring of healing
	{ id = "wand of starstorm", chance = 313 },
	{ id = "magma boots", chance = 260 },
	{ id = "metal spats", chance = 260 },
	{ id = "warrior's shield", chance = 260 },
	{ id = 2213, chance = 208 }, -- dwarven ring
	{ id = "golden mask", chance = 208 },
	{ id = "terra hood", chance = 208 },
	{ id = "eye-embroidered veil", chance = 156 },
	{ id = 43531, chance = 156 }, -- ring of green plasma
	{ id = "terra boots", chance = 156 },
	{ id = "yellow gem", chance = 156 },
	{ id = "lightning legs", chance = 104 },
	{ id = "sea horse figurine", chance = 104 },
	{ id = "tagralt-inlaid scabbard", chance = 52 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -270, maxDamage = -500 },
	{ name = "targetfirering", interval = 2000, chance = 40, minDamage = -500, maxDamage = -650, target = true },
	{ name = "combat", interval = 2000, chance = 70, type = COMBAT_FIREDAMAGE, minDamage = -350, maxDamage = -500, radius = 2, shootEffect = CONST_ANI_FIRE, effect = CONST_ME_EXPLOSIONHIT, target = true },
	{ name = "combat", interval = 2000, chance = 30, type = COMBAT_ENERGYDAMAGE, minDamage = -500, maxDamage = -750, radius = 4, effect = CONST_ME_ENERGYAREA, target = false },
}

monster.defenses = {
	defense = 60,
	armor = 82,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 5 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 15 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 10 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = -25 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_DEATHDAMAGE, percent = 0 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = true },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
