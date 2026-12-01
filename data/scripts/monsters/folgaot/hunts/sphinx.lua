-- FolgaOt: Sphinx (Hunt 5 - Sou de Isave). Aparencia 1190 com asas cinza e corpo marrom.
local mType = Game.createMonsterType("Sphinx")
local monster = {}
monster.description = "a sphinx"
monster.experience = 6980
monster.outfit = {lookType = 1190, lookHead = 57, lookBody = 58, lookLegs = 57, lookFeet = 58}

monster.health = 8500
monster.maxHealth = monster.health
monster.race = "blood"
monster.corpse = 6080
monster.speed = 145
monster.runHealth = 400

monster.changeTarget = {interval = 4000, chance = 10}

monster.flags = {
	summonable = false, attackable = true, hostile = true, illusionable = false,
	convinceable = false, pushable = false, canpushitems = true, canpushcreatures = true,
	targetDistance = 1, staticAttackChance = 90,
}

monster.voices = {
	interval = 5000,
	chance = 10,
	{text = "Mortais nao sao tolerados aqui!", yell = false},
}

monster.loot = {
	{id = "platinum coin", chance = 100000, maxCount = 3},
	{id = "magma amulet", chance = 8000},
	{id = "green gem", chance = 8000},
	{id = "lightning pendant", chance = 3000},
	{id = "magma boots", chance = 3000},
	{id = "magma legs", chance = 3000},
	{id = "magma monocle", chance = 3000},
	{id = "lightning headband", chance = 3000},
	{id = "white pearl", chance = 3000},
	{id = "blue gem", chance = 3000},
	{id = "wand of starstorm", chance = 3000},
}

monster.attacks = {
	{name = "melee", interval = 2000, attack = 60, skill = 110, effect = CONST_ME_DRAWBLOOD},
	{name = "combat", interval = 2000, chance = 14, minDamage = -200, maxDamage = -500, length = 7, spread = 0, type = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA},
	{name = "combat", interval = 2000, chance = 12, minDamage = -200, maxDamage = -400, radius = 3, target = false, type = COMBAT_ENERGYDAMAGE, effect = CONST_ME_ENERGYAREA},
	{name = "combat", interval = 2000, chance = 12, minDamage = -100, maxDamage = -350, range = 7, radius = 2, target = true, type = COMBAT_HOLYDAMAGE, shootEffect = CONST_ANI_HOLY, effect = CONST_ME_HOLYAREA},
}

monster.defenses = {
	defense = 40,
	armor = 82,
}

-- dano recebido da imagem: fogo 90%, morte 112%, sagrado 85%, gelo 115%
monster.elements = {
	{type = COMBAT_FIREDAMAGE, percent = 10},
	{type = COMBAT_DEATHDAMAGE, percent = -12},
	{type = COMBAT_HOLYDAMAGE, percent = 15},
	{type = COMBAT_ICEDAMAGE, percent = -15},
}

monster.immunities = {
	{type = "paralyze", condition = true},
	{type = "invisible", condition = true},
}

mType:register(monster)
