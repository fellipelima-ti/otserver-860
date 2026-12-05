-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Dragon Hoard")
local monster = {}

monster.description = "Dragon Hoard"
monster.experience = 0
monster.outfit = {
	lookTypeEx = 5675,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}


monster.bosstiary = {
	bossRace = RARITY_ARCHFOE,
	bossRaceId = 2466,
}

monster.health = 999999
monster.maxHealth = 999999
monster.race = "blood"
monster.corpse = 5999
monster.speed = 0
monster.manaCost = 0

monster.changeTarget = {
	interval = 4000,
	chance = 4,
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
	hostile = false,
	convinceable = false,
	pushable = false,
	boss = true,
	rewardBoss = true,
	illusionable = false,
	canPushItems = false,
	canPushCreatures = false,
	staticAttackChance = 100,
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

monster.loot = {
	{ id = 2160, chance = 100000, maxCount = 4 }, -- Crystal coin
	{ id = 2152, chance = 100000, maxCount = 199 }, -- Platinum coin
	{ id = 2148, chance = 100000, maxCount = 384 }, -- Gold Coin
	{ id = 2158, chance = 31818, maxCount = 2 }, -- Blue Gem
	{ id = 52769, chance = 31818, maxCount = 2 }, -- White Gem
	{ id = 7441, chance = 27273 }, -- ice Cube
	{ id = 2479, chance = 22727 }, -- Strange Helmet
	{ id = 6500, chance = 22727, maxCount = 2 }, -- Demonic Essence
	{ id = 2177, chance = 22727 }, -- Life Crystal
	{ id = 2154, chance = 22727, maxCount = 2 }, -- Yellow Gem
	{ id = 2498, chance = 18182 }, -- Royal Helmet
	{ id = 2187, chance = 13636 }, -- Wand of Inferno
	{ id = 7290, chance = 9091 }, -- Shard
	{ id = 2409, chance = 9091 }, -- Serpent Sword
	{ id = 11305, chance = 9091 }, -- Drakinata
	{ id = 7402, chance = 9091 }, -- Dragon Slayer
	{ id = 2392, chance = 9091 }, -- Fire Sword
	{ id = 7430, chance = 4545 }, -- Dragonbone Staff
	{ id = 8885, chance = 4545 }, -- Divine Plate
	{ id = 52622, chance = 4245 }, -- Giant Amethyst
	{ id = 52623, chance = 3245 }, -- Giant Topaz
	{ id = 11368, chance = 2745 }, -- Jade Hat
	{ id = 50061, chance = 4545 }, -- Giant Sapphire
	{ id = 2528, chance = 7545 }, -- Tower Shield
}

monster.attacks = {}

monster.defenses = {
	defense = 40,
	armor = 40,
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
	{ type = "outfit", condition = true },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = true },
}






mType:register(monster)
