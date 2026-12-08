-- FolgaOt: Cristal do Castelo (guerra pelo castelo, castelo_guild.lua). Parado, nao ataca; a guild que destruir domina o castelo.
local mType = Game.createMonsterType("Cristal do Castelo")
local monster = {}
monster.description = "o Cristal do Castelo"
monster.experience = 0
monster.outfit = {lookTypeEx = 8633}
monster.health = 300000
monster.maxHealth = 300000
monster.race = "undead"
monster.corpse = 0
monster.speed = 0
monster.changeTarget = {interval = 60000, chance = 0}
monster.flags = {
	summonable = false,
	attackable = true,
	hostile = false,
	illusionable = false,
	convinceable = false,
	pushable = false,
	canpushitems = false,
	canpushcreatures = false,
	targetDistance = 1,
	staticAttackChance = 100,
}
monster.loot = {}
monster.attacks = {}
monster.defenses = {defense = 0, armor = 0}
monster.immunities = {
	{type = "paralyze", condition = true},
	{type = "invisible", condition = true},
	{type = "drunk", condition = true},
	{type = "outfit", condition = true},
	{type = "fire", condition = true},
	{type = "poison", condition = true},
	{type = "energy", condition = true},
	{type = "bleed", condition = true},
}
mType:register(monster)
