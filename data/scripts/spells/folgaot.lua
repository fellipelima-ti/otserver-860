--[[
	FolgaOt - magias exclusivas (2 por vocacao), a partir do level 450: dano alto e areas grandes.
	Usam efeitos visuais do pacote de sprites estendido. No Tibia 8.60 original (ou OTClient sem o mod)
	o servidor troca esses efeitos por um efeito classico, e a magia funciona igual.

	Knight:   Golpe da Lua Vermelha (exori lua)        | Grito do Guerreiro (utito folga)
	Paladin:  Chuva de Flechas (exevo flecha)          | Luz Divina (exura folga)
	Sorcerer: Tempestade Eletrica (exevo folga vis)    | Explosao Rubra (exori folga flam)
	Druid:    Raizes da Terra (exevo folga tera)       | Bencao da Floresta (exura gran folga)
]]

-- efeitos do pacote estendido (numeracao do TFS atual)
local EF_TROVAO = 73
local EF_FUMACA_VERMELHA = 167
local EF_CRITICO = 173
local EF_BRILHO_AMARELO = 182
local EF_BRILHO_PRISMATICO = 203
local EF_RAIZES = 210
local EF_CORTE = 216
local EF_CLARAO_DIVINO = 220
local EF_FAISCA_ELETRICA = 221

local KNIGHT = {"knight;true", "elite knight;true", "supreme knight;true"}
local PALADIN = {"paladin;true", "royal paladin;true", "divine paladin;true"}
local SORCERER = {"sorcerer;true", "master sorcerer;true", "arch sorcerer;true"}
local DRUID = {"druid;true", "elder druid;true", "ancient druid;true"}

local function registrar(spell, cfg)
	spell:name(cfg.nome)
	spell:words(cfg.palavras)
	spell:group(cfg.grupo or "attack")
	spell:id(cfg.id)
	spell:level(cfg.level)
	spell:mana(cfg.mana)
	spell:cooldown(cfg.cooldown)
	spell:groupCooldown(cfg.grupoCooldown or (cfg.grupo == "healing" and 1000 or 2000))
	spell:needLearn(false)
	spell:isAggressive(cfg.agressiva ~= false)
	spell:isSelfTarget(cfg.alvoProprio or false)
	if cfg.alcance then
		spell:range(cfg.alcance)
		spell:needCasterTargetOrDirection(true)
		spell:blockWalls(true)
	end
	spell:vocation(unpack(cfg.vocacoes))
	spell:register()
end

-- ===================== KNIGHT =====================

-- Golpe da Lua Vermelha: corte giratorio em volta (circulo de 3), dano fisico forte pelo skill e ataque da arma
local golpeLua = Combat()
golpeLua:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
golpeLua:setParameter(COMBAT_PARAM_EFFECT, EF_CORTE)
golpeLua:setParameter(COMBAT_PARAM_BLOCKARMOR, true)
golpeLua:setParameter(COMBAT_PARAM_USECHARGES, true)
golpeLua:setArea(createCombatArea(AREA_CIRCLE3X3))

function folgaotGolpeLuaFormula(player, skill, attack, factor)
	local min = (player:getLevel() / 4) + (skill * attack * 0.07) + 200
	local max = (player:getLevel() / 4) + (skill * attack * 0.11) + 400
	return -min, -max
end
golpeLua:setCallback(CALLBACK_PARAM_SKILLVALUE, "folgaotGolpeLuaFormula")

local s = Spell(SPELL_INSTANT)
function s.onCastSpell(creature, variant)
	creature:getPosition():sendMagicEffect(EF_CRITICO)
	return golpeLua:execute(creature, variant)
end
registrar(s, {nome = "Golpe da Lua Vermelha", palavras = "exori lua", id = 400, level = 450, mana = 400, cooldown = 6000, vocacoes = KNIGHT})

-- Grito do Guerreiro: +20% de skill de combate corpo a corpo por 12 segundos
local grito = Combat()
grito:setParameter(COMBAT_PARAM_EFFECT, EF_CRITICO)
grito:setParameter(COMBAT_PARAM_AGGRESSIVE, false)
local gritoCond = Condition(CONDITION_ATTRIBUTES)
gritoCond:setParameter(CONDITION_PARAM_TICKS, 12000)
gritoCond:setParameter(CONDITION_PARAM_SKILL_MELEEPERCENT, 120)
gritoCond:setParameter(CONDITION_PARAM_SUBID, 47)
gritoCond:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
grito:addCondition(gritoCond)

s = Spell(SPELL_INSTANT)
function s.onCastSpell(creature, variant)
	creature:say("RAAAAH!", TALKTYPE_MONSTER_SAY)
	return grito:execute(creature, variant)
end
registrar(s, {nome = "Grito do Guerreiro", palavras = "utito folga", grupo = "support", id = 401, level = 450, mana = 400, cooldown = 30000, agressiva = false, alvoProprio = true, vocacoes = KNIGHT})

-- ===================== PALADIN =====================

-- Chuva de Flechas: flechas caem em area no alvo (circulo 3), dano fisico pelo distance
local chuva = Combat()
chuva:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
chuva:setParameter(COMBAT_PARAM_EFFECT, EF_CLARAO_DIVINO)
chuva:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_ARROW)
chuva:setParameter(COMBAT_PARAM_BLOCKARMOR, true)
chuva:setArea(createCombatArea(AREA_CIRCLE3X3))

function folgaotChuvaFormula(player, level, magicLevel)
	local dist = player:getEffectiveSkillLevel(SKILL_DISTANCE)
	local min = (level / 4) + dist * 3.6 + 200
	local max = (level / 4) + dist * 6.4 + 400
	return -min, -max
end
chuva:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "folgaotChuvaFormula")

s = Spell(SPELL_INSTANT)
function s.onCastSpell(creature, variant)
	return chuva:execute(creature, variant)
end
registrar(s, {nome = "Chuva de Flechas", palavras = "exevo flecha", id = 402, level = 450, mana = 600, cooldown = 8000, alcance = 6, vocacoes = PALADIN})

-- Luz Divina: cura forte em si mesmo
local luz = Combat()
luz:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
luz:setParameter(COMBAT_PARAM_EFFECT, EF_BRILHO_PRISMATICO)
luz:setParameter(COMBAT_PARAM_DISPEL, CONDITION_PARALYZE)
luz:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

function folgaotLuzFormula(player, level, magicLevel)
	local min = (level / 4) + (magicLevel * 12) + 300
	local max = (level / 4) + (magicLevel * 18) + 500
	return min, max
end
luz:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "folgaotLuzFormula")

s = Spell(SPELL_INSTANT)
function s.onCastSpell(creature, variant)
	return luz:execute(creature, variant)
end
registrar(s, {nome = "Luz Divina", palavras = "exura folga", grupo = "healing", id = 403, level = 450, mana = 500, cooldown = 10000, agressiva = false, alvoProprio = true, vocacoes = PALADIN})

-- ===================== SORCERER =====================

-- Tempestade Eletrica: area enorme de energia em volta (circulo 5)
local tempestade = Combat()
tempestade:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
tempestade:setParameter(COMBAT_PARAM_EFFECT, EF_FAISCA_ELETRICA)
tempestade:setArea(createCombatArea(AREA_CIRCLE5X5))

function folgaotTempestadeFormula(player, level, magicLevel)
	local min = (level / 4) + (magicLevel * 10) + 300
	local max = (level / 4) + (magicLevel * 22) + 500
	return -min, -max
end
tempestade:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "folgaotTempestadeFormula")

s = Spell(SPELL_INSTANT)
function s.onCastSpell(creature, variant)
	creature:getPosition():sendMagicEffect(EF_TROVAO)
	return tempestade:execute(creature, variant)
end
registrar(s, {nome = "Tempestade Eletrica", palavras = "exevo folga vis", id = 404, level = 450, mana = 1400, cooldown = 30000, vocacoes = SORCERER})

-- Explosao Rubra: golpe de fogo forte no alvo, que explode em volta dele (circulo 2)
local explosao = Combat()
explosao:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
explosao:setParameter(COMBAT_PARAM_EFFECT, EF_FUMACA_VERMELHA)
explosao:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_FIRE)
explosao:setArea(createCombatArea(AREA_CIRCLE2X2))

function folgaotExplosaoFormula(player, level, magicLevel)
	local min = (level / 4) + (magicLevel * 5.2) + 200
	local max = (level / 4) + (magicLevel * 8.8) + 350
	return -min, -max
end
explosao:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "folgaotExplosaoFormula")

s = Spell(SPELL_INSTANT)
function s.onCastSpell(creature, variant)
	return explosao:execute(creature, variant)
end
registrar(s, {nome = "Explosao Rubra", palavras = "exori folga flam", id = 405, level = 450, mana = 500, cooldown = 4000, alcance = 5, vocacoes = SORCERER})

-- ===================== DRUID =====================

-- Raizes da Terra: dano de terra em volta (circulo 5) e prende os inimigos (lentidao forte por 3 s)
local raizes = Combat()
raizes:setParameter(COMBAT_PARAM_TYPE, COMBAT_EARTHDAMAGE)
raizes:setParameter(COMBAT_PARAM_EFFECT, EF_RAIZES)
raizes:setArea(createCombatArea(AREA_CIRCLE5X5))
local raizesCond = Condition(CONDITION_PARALYZE)
raizesCond:setParameter(CONDITION_PARAM_TICKS, 3000)
raizesCond:setFormula(-0.7, 0, -0.8, 0)
raizes:addCondition(raizesCond)

function folgaotRaizesFormula(player, level, magicLevel)
	local min = (level / 4) + (magicLevel * 9) + 280
	local max = (level / 4) + (magicLevel * 20) + 480
	return -min, -max
end
raizes:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "folgaotRaizesFormula")

s = Spell(SPELL_INSTANT)
function s.onCastSpell(creature, variant)
	return raizes:execute(creature, variant)
end
registrar(s, {nome = "Raizes da Terra", palavras = "exevo folga tera", id = 406, level = 450, mana = 1300, cooldown = 30000, vocacoes = DRUID})

-- Bencao da Floresta: cura forte em si mesmo e tira veneno/paralisia
local bencao = Combat()
bencao:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
bencao:setParameter(COMBAT_PARAM_EFFECT, EF_BRILHO_AMARELO)
bencao:setParameter(COMBAT_PARAM_DISPEL, CONDITION_PARALYZE)
bencao:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

function folgaotBencaoFormula(player, level, magicLevel)
	local min = (level / 4) + (magicLevel * 13) + 350
	local max = (level / 4) + (magicLevel * 20) + 550
	return min, max
end
bencao:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "folgaotBencaoFormula")

s = Spell(SPELL_INSTANT)
function s.onCastSpell(creature, variant)
	creature:removeCondition(CONDITION_POISON)
	return bencao:execute(creature, variant)
end
registrar(s, {nome = "Bencao da Floresta", palavras = "exura gran folga", grupo = "healing", id = 407, level = 450, mana = 600, cooldown = 10000, agressiva = false, alvoProprio = true, vocacoes = DRUID})
