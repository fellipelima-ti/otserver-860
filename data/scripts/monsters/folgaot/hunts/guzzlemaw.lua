-- FolgaOt: Guzzlemaw (Hunt 3 - Boquinhas da Felicidade, level 350+). Aparencia 584 (a original).
local mType = Game.createMonsterType("Guzzlemaw")
local monster = {}
monster.description = "a guzzlemaw"
monster.experience = 6050
monster.outfit = {lookType = 584}

monster.health = 6400
monster.maxHealth = monster.health
monster.race = "blood"
monster.corpse = 6080
monster.speed = 200

monster.changeTarget = {interval = 4000, chance = 10}

monster.flags = {
	summonable = false,
	attackable = true,
	hostile = true,
	illusionable = false,
	convinceable = false,
	pushable = false,
	canpushitems = true,
	canpushcreatures = true,
	targetDistance = 1,
	staticAttackChance = 90,
}

monster.voices = {
	interval = 5000,
	chance = 10,
	{text = "Gmmmoooooh! *chomp*", yell = false},
	{text = "MWAAAH! *gurgle*", yell = false},
	{text = "MMMWAHMWAHMWAAAAH!", yell = true},
	{text = "*chomp* Mmmoh! *chomp*", yell = false},
}

monster.loot = {
	{id = "gold coin", chance = 100000, maxCount = 100},
	{id = "platinum coin", chance = 70000, maxCount = 7},
	{id = "great health potion", chance = 20000, maxCount = 2},
	{id = "great mana potion", chance = 20000, maxCount = 3},
	{id = "ham", chance = 15000, maxCount = 3},
	{id = "fish", chance = 8000, maxCount = 3},
	{id = "banana skin", chance = 10000},
	{id = "piece of iron", chance = 10000},
	{id = "fishbone", chance = 10000},
	{id = "fish tail", chance = 8000},
	{id = "skull", chance = 8000},
	{id = "bone", chance = 8000},
	{id = "big bone", chance = 3000},
	{id = "two handed sword", chance = 3000},
	{id = "iron ore", chance = 3000},
	{id = "fish fin", chance = 2500},
	{id = "hardened bone", chance = 2500},
	{id = "haunted blade", chance = 2000},
	{id = "assassin dagger", chance = 600},
	{id = "nightmare blade", chance = 500},
}

monster.attacks = {
	{name = "melee", interval = 2000, attack = 70, skill = 125, effect = CONST_ME_DRAWBLOOD},
	-- blood berserk: mordida em volta
	{name = "combat", interval = 2000, chance = 15, minDamage = -400, maxDamage = -500, radius = 1, target = false, type = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_DRAWBLOOD},
	-- terra cross: terra em cruz e sangramento de 35 por turno
	{name = "combat", interval = 2000, chance = 12, minDamage = -150, maxDamage = -300, radius = 1, target = true, range = 7, type = COMBAT_EARTHDAMAGE, shootEffect = CONST_ANI_SMALLEARTH, effect = CONST_ME_HITAREA,
		condition = {type = CONDITION_BLEEDING, startDamage = 35, minDamage = -35, maxDamage = -35, duration = 20000, interval = 4000}},
	-- explosion wave: roubo de vida em onda
	{name = "combat", interval = 2000, chance = 10, minDamage = -650, maxDamage = -800, length = 6, spread = 3, type = COMBAT_LIFEDRAIN, effect = CONST_ME_EXPLOSIONAREA},
	-- paralisa
	{name = "speed", interval = 2000, chance = 8, speed = -600, range = 7, target = true, duration = 4000, effect = CONST_ME_MAGIC_RED},
}

monster.defenses = {
	defense = 40,
	armor = 74,
	{name = "combat", interval = 2000, chance = 15, type = COMBAT_HEALING, minDamage = 0, maxDamage = 400, effect = CONST_ME_MAGIC_BLUE},
}

-- dano recebido da imagem: fisico 95%, terra 80%, fogo 90%, morte 90%, energia 85%, sagrado 105%, gelo 95%
monster.elements = {
	{type = COMBAT_PHYSICALDAMAGE, percent = 5},
	{type = COMBAT_EARTHDAMAGE, percent = 20},
	{type = COMBAT_FIREDAMAGE, percent = 10},
	{type = COMBAT_DEATHDAMAGE, percent = 10},
	{type = COMBAT_ENERGYDAMAGE, percent = 15},
	{type = COMBAT_HOLYDAMAGE, percent = -5},
	{type = COMBAT_ICEDAMAGE, percent = 5},
}

monster.immunities = {
	{type = "invisible", condition = true},
}

mType:register(monster)
