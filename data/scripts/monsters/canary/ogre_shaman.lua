-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Ogre Shaman")
local monster = {}

monster.description = "an ogre shaman"
monster.experience = 625
monster.outfit = {
	lookType = 859,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.raceId = 1163
monster.Bestiary = {
	class = "Giant",
	race = BESTY_RACE_GIANT,
	toKill = 1000,
	FirstUnlock = 50,
	SecondUnlock = 500,
	CharmsPoints = 25,
	Stars = 3,
	Occurrence = 0,
	Locations = "Krailos Steppe.",
}

monster.health = 800
monster.maxHealth = 800
monster.race = "blood"
monster.corpse = 42139
monster.speed = 105
monster.manaCost = 0

monster.changeTarget = {
	interval = 4000,
	chance = 10,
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
	rewardBoss = false,
	illusionable = false,
	canPushItems = true,
	canPushCreatures = true,
	staticAttackChance = 90,
	targetDistance = 4,
	runHealth = 0,
	healthHidden = false,
	isBlockable = false,
	canWalkOnEnergy = false,
	canWalkOnFire = false,
	canWalkOnPoison = true,
}

monster.light = {
	level = 0,
	color = 0,
}

monster.summon = {
	maxSummons = 2,
	summons = {
		{ name = "Dworc Fleshhunter", chance = 30, interval = 1000, count = 1 },
		{ name = "Terror Bird", chance = 30, interval = 1000, count = 1 },
	},
}

monster.voices = {
	interval = 5000,
	chance = 10,
	{ text = "Stay here, soul food!", yell = false },
	{ text = "You more delicate than clomp!", yell = false },
	{ text = "The spirits hunger!", yell = false },
	{ text = "A sacrifice for Great Hunger!", yell = false },
}

monster.loot = {
	{ id = 2148, chance = 92000, maxCount = 130 }, -- gold coin
	{ id = 42194, chance = 1200, maxCount = 3 }, -- opal
	{ id = 42185, chance = 6200, maxCount = 2 }, -- prickly pear
	{ id = 2147, chance = 2200, maxCount = 2 }, -- small ruby
	{ id = 2144, chance = 1200, maxCount = 2 }, -- black pearl
	{ id = 37831, chance = 3200 }, -- bone fetish
	{ id = 12408, chance = 1200 }, -- broken shamanic staff
	{ id = 2185, chance = 800 }, -- necrotic rod
	{ id = 42188, chance = 3200 }, -- ogre ear stud
	{ id = 42189, chance = 2200 }, -- ogre nose ring
	{ id = 42184, chance = 1200 }, -- shamanic talisman
	{ id = 2229, chance = 1200 }, -- skull
	{ id = 42191, chance = 1200 }, -- skull fetish
	{ id = 7589, chance = 1000, maxCount = 3 }, -- strong mana potion
	{ id = 2188, chance = 600 }, -- wand of decay
	{ id = 11399, chance = 500 }, -- waterskin
	{ id = 42183, chance = 300 }, -- ogre scepta
	{ id = 42192, chance = 300 }, -- shamanic mask
	{ id = 10018, chance = 100 }, -- voodoo doll
	{ id = 3952, chance = 100, maxCount = 2 }, -- didgeridoo
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -269, condition = { type = CONDITION_FIRE, totalDamage = 6, interval = 9000 } },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_FIREDAMAGE, minDamage = -70, maxDamage = -180, range = 7, shootEffect = CONST_ANI_POISON, target = false },
	{ name = "outfit", interval = 2000, chance = 8, range = 7, effect = CONST_ME_MAGIC_BLUE, target = false, duration = 4000, outfitMonster = "chicken" },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_EARTHDAMAGE, minDamage = -15, maxDamage = -120, length = 8, spread = 0, effect = CONST_ME_CARNIPHILA, target = false },
}

monster.defenses = {
	defense = 20,
	armor = 30,
	mitigation = 1.04,
	{ name = "combat", interval = 2000, chance = 10, type = COMBAT_HEALING, minDamage = 80, maxDamage = 95, effect = CONST_ME_MAGIC_BLUE, target = false },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 20 },
	{ type = COMBAT_EARTHDAMAGE, percent = 100 },
	{ type = COMBAT_FIREDAMAGE, percent = 20 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 20 },
	{ type = COMBAT_HOLYDAMAGE, percent = -10 },
	{ type = COMBAT_DEATHDAMAGE, percent = 100 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
