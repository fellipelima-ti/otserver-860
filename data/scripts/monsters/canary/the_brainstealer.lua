-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("The Brainstealer")
local monster = {}

monster.description = "The Brainstealer"
monster.experience = 72000
monster.outfit = {
	lookType = 1412,
	lookHead = 94,
	lookBody = 88,
	lookLegs = 88,
	lookFeet = 114,
	lookAddons = 0,
	lookMount = 0,
}

monster.bosstiary = {
	bossRaceId = 2055,
	bossRace = RARITY_ARCHFOE,
}

monster.health = 300000
monster.maxHealth = monster.health
monster.race = "undead"
monster.corpse = 56843
monster.speed = 425

monster.summon = {
	maxSummons = 2,
	summons = {
		{ name = "brain parasite", chance = 20, interval = 4000, count = 1 },
	},
}

monster.changeTarget = {
	interval = 4000,
	chance = 10,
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
	canWalkOnEnergy = true,
	canWalkOnFire = true,
	canWalkOnPoison = true,
}

monster.loot = {
	{ id = "platinum coin", mincount = 10, maxcount = 50, chance = 100000 },
	{ id = "crystal coin", mincount = 1, maxcount = 5, chance = 100000 },
	{ id = "violet gem", chance = 50000 },
	{ id = "mastermind potion", chance = 50000 },
	{ id = "moonstone", chance = 50000 },
	{ id = "ultimate spirit potion", chance = 50000 },
	{ id = "white gem", chance = 50000 },
	{ id = "brainstealer's tissue", chance = 6000 },
	{ id = "brainstealer's brain", chance = 5000 },
	{ id = "brainstealer's brainwave", chance = 2500 },
	{ id = "eldritch breeches", chance = 180 },
	{ id = "eldritch cowl", chance = 240 },
	{ id = "eldritch hood", chance = 225 },
	{ id = "eldritch bow", chance = 210 },
	{ id = "eldritch quiver", chance = 250 },
	{ id = "eldritch claymore", chance = 130 },
	{ id = "eldritch greataxe", chance = 110 },
	{ id = "eldritch warmace", chance = 320 },
	{ id = "eldritch shield", chance = 180 },
	{ id = "eldritch cuirass", chance = 160 },
	{ id = "eldritch folio", chance = 170 },
	{ id = "eldritch tome", chance = 190 },
	{ id = "eldritch rod", chance = 200 },
	{ id = "eldritch wand", chance = 180 },
	{ id = "gilded eldritch claymore", chance = 140 },
	{ id = "gilded eldritch greataxe", chance = 120 },
	{ id = "gilded eldritch warmace", chance = 100 },
	{ id = "gilded eldritch wand", chance = 80 },
	{ id = "gilded eldritch rod", chance = 60 },
	{ id = "gilded eldritch bow", chance = 50 },
	{ id = "eldritch crystal", chance = 30 },
}

monster.attacks = {
	{ name = "melee", type = COMBAT_PHYSICALDAMAGE, interval = 2000, minDamage = 0, maxDamage = -900 },
	{ name = "combat", type = COMBAT_DEATHDAMAGE, interval = 2000, chance = 20, radius = 4, minDamage = -1200, maxDamage = -1900, effect = CONST_ME_MORTAREA, shootEffect = CONST_ANI_SUDDENDEATH, target = true, range = 7 },
	{ name = "combat", type = COMBAT_LIFEDRAIN, interval = 2000, chance = 20, radius = 4, minDamage = -700, maxDamage = -1000, effect = CONST_ME_DRAWBLOOD },
	{ name = "combat", type = COMBAT_LIFEDRAIN, interval = 2000, chance = 10, length = 8, spread = 0, minDamage = -1200, maxDamage = -1600, effect = CONST_ME_ELECTRICALSPARK },
}

monster.defenses = {
	defense = 78,
	armor = 78,
	mitigation = 3.27,
	{ name = "combat", type = COMBAT_HEALING, chance = 15, interval = 2000, minDamage = 1450, maxDamage = 5350, effect = CONST_ME_MAGIC_BLUE },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 10 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 3 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 5 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_DEATHDAMAGE, percent = 100 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "invisible", condition = true },
}

monster.voices = {
	interval = 5000,
	chance = 10,
	{ text = "Feel the power of death unleashed!", yell = false },
	{ text = "I will rule again and my realm of death will span the world!", yell = false },
	{ text = "My lich-knights will conquer this world for me!", yell = false },
}

mType:register(monster)
