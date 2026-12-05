-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Lloyd")
local monster = {}

monster.description = "Lloyd"
monster.experience = 50000
monster.outfit = {
	lookType = 940,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}


monster.bosstiary = {
	bossRaceId = 1329,
	bossRace = RARITY_ARCHFOE,
}

monster.health = 64000
monster.maxHealth = 64000
monster.race = "venom"
monster.corpse = 44927
monster.speed = 200
monster.manaCost = 0

monster.changeTarget = {
	interval = 4000,
	chance = 20,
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
	runHealth = 1,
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
	{ id = "gold coin", chance = 100000, maxCount = 329 },
	{ id = "platinum coin", chance = 100000, maxCount = 35 },
	{ id = 2216, chance = 100000 }, -- ring of healing
	{ id = "wand of starstorm", chance = 100000 },
	{ id = "mastermind potion", chance = 100000 },
	{ id = "violet crystal shard", chance = 71790, maxCount = 5 },
	{ id = "blue crystal shard", chance = 69230, maxCount = 5 },
	{ id = "great spirit potion", chance = 61540, maxCount = 10 },
	{ id = "ultimate health potion", chance = 56410, maxCount = 10 },
	{ id = "green crystal shard", chance = 56410, maxCount = 5 },
	{ id = "great mana potion", chance = 46150, maxCount = 10 },
	{ id = "luminous orb", chance = 41030 },
	{ id = 43542, chance = 38460 }, -- collar of blue plasma
	{ id = "gold token", chance = 30770 },
	{ id = 7633, chance = 30770 }, -- giant shimmering pearl
	{ id = 9809, chance = 28210 },
	{ id = 2156, chance = 28210 }, -- red gem
	{ id = "small emerald", chance = 25640, maxCount = 10 },
	{ id = "small amethyst", chance = 25640, maxCount = 12 },
	{ id = "silver token", chance = 25640 },
	{ id = "small topaz", chance = 20510, maxCount = 10 },
	{ id = "small ruby", chance = 17950, maxCount = 18 },
	{ id = "spellbook of warding", chance = 15380 },
	{ id = "yellow gem", chance = 12820 },
	{ id = "small diamond", chance = 10260, maxCount = 10 },
	{ id = "white piece of cloth", chance = 10260, maxCount = 3 },
	{ id = "piece of hell steel", chance = 10260, maxCount = 3 },
	{ id = "blue gem", chance = 10260 },
	{ id = "green gem", chance = 10260 },
	{ id = "lightning legs", chance = 7690 },
	{ id = "violet gem", chance = 7690 },
	{ id = "spellweaver's robe", chance = 5130 },
	{ id = "demon helmet", chance = 5130 },
	{ id = "boots of haste", chance = 2560 },
	{ id = 44959, chance = 500, unique = true }, -- part of a rune
	{ id = "pillow backpack", chance = 256 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -200, maxDamage = -1400 },
	{ name = "combat", interval = 2000, chance = 12, type = COMBAT_ENERGYDAMAGE, minDamage = -330, maxDamage = -660, length = 6, spread = 0, effect = CONST_ME_PURPLEENERGY, target = false },
	{ name = "lloyd wave", interval = 2000, chance = 12, minDamage = -430, maxDamage = -560, target = false },
	{ name = "lloyd wave2", interval = 2000, chance = 12, minDamage = -230, maxDamage = -460, target = false },
	{ name = "lloyd wave3", interval = 2000, chance = 12, minDamage = -430, maxDamage = -660, target = false },
}

monster.defenses = {
	defense = 55,
	armor = 55,
	mitigation = 2.35,
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_HEALING, minDamage = 180, maxDamage = 250, target = false },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 5 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = 10 },
	{ type = COMBAT_DEATHDAMAGE, percent = 50 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
