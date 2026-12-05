-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("The Count of the Core")
local monster = {}

monster.description = "The Count Of The Core"
monster.experience = 300000
monster.outfit = {
	lookType = 1046,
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
monster.corpse = 47637
monster.speed = 135
monster.manaCost = 0

monster.changeTarget = {
	interval = 5000,
	chance = 10,
}

monster.bosstiary = {
	bossRaceId = 1519,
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
	{ text = "Shluush!", yell = false },
	{ text = "Sluuurp!", yell = false },
}

monster.loot = {
	{ id = "platinum coin", chance = 100000, maxCount = 54 },
	{ id = 47713, chance = 100000, maxCount = 7 }, -- heavy crystal fragment
	{ id = "mastermind potion", chance = 100000, maxCount = 3 },
	{ id = "stone skin amulet", chance = 100000 },
	{ id = "amber staff", chance = 100000 },
	{ id = "ultimate health potion", chance = 80000, maxCount = 15 },
	{ id = "great mana potion", chance = 60000, maxCount = 23 },
	{ id = "small topaz", chance = 60000, maxCount = 10 },
	{ id = "green crystal shard", chance = 60000 },
	{ id = "wand of inferno", chance = 60000 },
	{ id = "huge spiky snail shell", chance = 60000 },
	{ id = "small diamond", chance = 40000 },
	{ id = "huge chunk of crude iron", chance = 40000, maxCount = 3 },
	{ id = 7633, chance = 40000 }, -- giant shimmering pearl
	{ id = "great spirit potion", chance = 20000 },
	{ id = "silver token", chance = 20000 },
	{ id = "yellow gem", chance = 20000 },
	{ id = "fire sword", chance = 20000 },
	{ id = 2156, chance = 20000 }, -- red gem
	{ id = "green gem", chance = 20000 },
	{ id = 9822, chance = 20000 },
	{ id = "gold token", chance = 20000 },
	{ id = "magic sulphur", chance = 40680 },
	{ id = 47626, chance = 23730 }, -- chitinous mouth (count)
	{ id = "blue gem", chance = 22030 },
	{ id = "small emerald", chance = 18640 },
	{ id = 9816, chance = 16950 },
	{ id = "small ruby", chance = 13560 },
	{ id = "small amethyst", chance = 11860 },
	{ id = "luminous orb", chance = 8470 },
	{ id = "crystal coin", chance = 6780 },
	{ id = "harpoon of a giant snail", chance = 5080 },
	{ id = "gnome shield", chance = 5080 },
	{ id = "gnome helmet", chance = 3390 },
	{ id = "magma coat", chance = 3390 },
	{ id = "gnome sword", chance = 3390 },
	{ id = "violet gem", chance = 3390 },
	{ id = "crystalline armor", chance = 1690 },
	{ id = "giant sword", chance = 1690 },
	{ id = "guardian axe", chance = 1690 },
	{ id = "twiceslicer", chance = 1690 },
	{ id = "tinged pot", chance = 1690 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -900 },
	{ name = "combat", interval = 6000, chance = 20, type = COMBAT_DEATHDAMAGE, minDamage = 0, maxDamage = -1500, range = 3, length = 9, spread = 0, effect = CONST_ME_MORTAREA, target = false },
	{ name = "combat", interval = 4000, chance = 20, type = COMBAT_DEATHDAMAGE, minDamage = 0, maxDamage = -1500, range = 3, length = 9, spread = 4, effect = CONST_ME_SMALLCLOUDS, target = false },
	{ name = "combat", interval = 4000, chance = 15, type = COMBAT_PHYSICALDAMAGE, minDamage = 0, maxDamage = -1500, radius = 8, effect = CONST_ME_HITAREA, target = false },
	{ name = "combat", interval = 4000, chance = 15, type = COMBAT_DEATHDAMAGE, minDamage = 0, maxDamage = -1500, radius = 8, effect = CONST_ME_BLACKSMOKE, target = false },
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
	{ type = COMBAT_FIREDAMAGE, percent = 25 },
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
