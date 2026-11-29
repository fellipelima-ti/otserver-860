-- FolgaOt: boss de Edron (cidade VIP). Sala e recompensa em data/scripts/helblazer/bosses.lua
local mType = Game.createMonsterType("Cavaleiro Caido")
local monster = {}
monster.description = "o Cavaleiro Caido"
monster.experience = 40000
monster.outfit = {lookType = 131, lookHead = 0, lookBody = 114, lookLegs = 114, lookFeet = 114, lookAddons = 3}

monster.health = 80000
monster.maxHealth = monster.health
monster.race = "blood"
monster.corpse = 6080
monster.speed = 380

monster.changeTarget = {interval = 5 * 1000, chance = 20}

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
	staticAttackChance = 85,
	isboss = true
}

monster.light = {level = 4, color = 180}

monster.voices = {
	interval = 4000,
	chance = 15,
	{text = "Edron caiu uma vez. Voces cairao agora!", yell = true},
	{text = "Minha espada nunca esquece.", yell = false},
	{text = "Ajoelhem-se diante do ultimo cavaleiro!", yell = false},
}

monster.loot = {
	{id = "crystal coin", chance = 100000, maxCount = 15},
	{id = "great health potion", chance = 80000, maxCount = 20},
	{id = "great mana potion", chance = 80000, maxCount = 20},
	{id = "small diamond", chance = 60000, maxCount = 10},
	{id = "golden legs", chance = 10000},
	{id = "demon helmet", chance = 10000},
	{id = "magic sword", chance = 10000},
	{id = "mastermind shield", chance = 8000},
	{id = "magic plate armor", chance = 6000},
}

monster.attacks = {
	{name = "melee", interval = 2000, attack = 240, skill = 130, effect = CONST_ME_DRAWBLOOD},
	-- golpe giratorio em volta
	{name = "combat", interval = 2000, chance = 15, minDamage = -300, maxDamage = -650, radius = 2, target = false, type = COMBAT_PHYSICALDAMAGE, effect = CONST_ME_GROUNDSHAKER},
	-- onda de morte em linha
	{name = "combat", interval = 2000, chance = 12, minDamage = -250, maxDamage = -600, length = 7, spread = 3, type = COMBAT_DEATHDAMAGE, effect = CONST_ME_MORTAREA},
	-- lanca sombria a distancia
	{name = "combat", interval = 2000, chance = 12, minDamage = -200, maxDamage = -450, range = 7, target = true, type = COMBAT_DEATHDAMAGE, shootEffect = CONST_ANI_SUDDENDEATH, effect = CONST_ME_MORTAREA},
	{name = "combat", interval = 3000, chance = 8, minDamage = -100, maxDamage = -300, radius = 5, target = false, type = COMBAT_LIFEDRAIN, effect = CONST_ME_MAGIC_RED},
}

monster.defenses = {
	defense = 70,
	armor = 70,
	{name = "combat", interval = 3000, chance = 12, type = COMBAT_HEALING, minDamage = 600, maxDamage = 1300, effect = CONST_ME_MAGIC_BLUE},
	{name = "speed", interval = 4000, chance = 10, speed = 400, effect = CONST_ME_MAGIC_RED, duration = 5000},
}

monster.elements = {
	{type = COMBAT_PHYSICALDAMAGE, percent = 20},
	{type = COMBAT_DEATHDAMAGE, percent = 80},
	{type = COMBAT_HOLYDAMAGE, percent = -20},
	{type = COMBAT_FIREDAMAGE, percent = -5},
}

monster.immunities = {
	{type = "paralyze", condition = true},
	{type = "invisible", condition = true},
}

mType:register(monster)
