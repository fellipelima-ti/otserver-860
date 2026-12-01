-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Glooth Bandit")
local monster = {}

monster.description = "a glooth bandit"
monster.experience = 2000
monster.outfit = {
	lookType = 129,
	lookHead = 115,
	lookBody = 80,
	lookLegs = 114,
	lookFeet = 114,
	lookAddons = 0,
	lookMount = 0,
}

monster.raceId = 1119
monster.Bestiary = {
	class = "Human",
	race = BESTY_RACE_HUMAN,
	toKill = 1000,
	FirstUnlock = 50,
	SecondUnlock = 500,
	CharmsPoints = 25,
	Stars = 3,
	Occurrence = 0,
	Locations = "Underground Glooth Factory.",
}

monster.health = 2600
monster.maxHealth = 2600
monster.race = "blood"
monster.corpse = 41882
monster.speed = 150
monster.manaCost = 0

monster.changeTarget = {
	interval = 5000,
	chance = 5,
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
	canPushCreatures = false,
	staticAttackChance = 90,
	targetDistance = 1,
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

monster.voices = {
	interval = 5000,
	chance = 10,
}

monster.loot = {
	{ id = 2148, chance = 100000, maxCount = 100 }, -- gold coin
	{ id = 2152, chance = 100000, maxCount = 3 }, -- platinum coin
	{ id = 41816, chance = 9090 }, -- tainted glooth capsule
	{ id = 7590, chance = 7142 }, -- great mana potion
	{ id = 41203, chance = 5555 }, -- glooth bag
	{ id = 9970, chance = 5555, maxCount = 2 }, -- small topaz
	{ id = 8472, chance = 5000 }, -- great spirit potion
	{ id = 7591, chance = 4545 }, -- great health potion
	{ id = 41143, chance = 4000 }, -- glooth sandwich
	{ id = 41814, chance = 3030 }, -- glooth capsule
	{ id = 41179, chance = 2500 }, -- glooth blade
	{ id = 41178, chance = 2500 }, -- glooth club
	{ id = 41165, chance = 2000 }, -- rubber cap
	{ id = 2149, chance = 1492, maxCount = 2 }, -- small emerald
	{ id = 41158, chance = 1492 }, -- glooth spear
	{ id = 8473, chance = 1492 }, -- ultimate health potion
	{ id = 41146, chance = 1000 }, -- glooth steak
	{ id = 2436, chance = 1000 }, -- skull staff
	{ id = 41164, chance = 1000 }, -- glooth cape
	{ id = 2155, chance = 1000 }, -- green gem
	{ id = 41180, chance = 1000 }, -- glooth axe
	{ id = 2454, chance = 1000 }, -- war axe
	{ id = 7884, chance = 1000 }, -- terra mantle
	{ id = 3962, chance = 1000 }, -- beastslayer axe
	{ id = 41183, chance = 500 }, -- glooth amulet
	{ id = 7886, chance = 500 }, -- terra boots
	{ id = 7885, chance = 500 }, -- terra legs
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, skill = 80, attack = 68 },
	{ name = "combat", interval = 2000, chance = 50, type = COMBAT_PHYSICALDAMAGE, minDamage = -60, maxDamage = -200, range = 8, shootEffect = CONST_ANI_ARROW, target = false },
}

monster.defenses = {
	defense = 32,
	armor = 46,
	mitigation = 1.65,
	{ name = "combat", interval = 3000, chance = 35, type = COMBAT_HEALING, minDamage = 200, maxDamage = 250, effect = CONST_ME_MAGIC_BLUE, target = false },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 15 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 20 },
	{ type = COMBAT_EARTHDAMAGE, percent = 100 },
	{ type = COMBAT_FIREDAMAGE, percent = -5 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 10 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_DEATHDAMAGE, percent = 20 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
