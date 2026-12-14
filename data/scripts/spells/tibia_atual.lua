--[[
	FolgaOt - magias do Tibia atual que faltavam no 8.60 (planilha Magias_Tibia_Todas_Vocacoes.xlsx)
	Sem a vocacao Monk. Level, mana, cooldown e vocacoes vem da planilha; os efeitos foram feitos
	com a forca parecida com as magias originais do 8.60.
	Efeitos que precisam de evento (avatar, auras, Gift of Life): data/scripts/helblazer/magias_efeitos.lua
	Familiares: data/scripts/monsters/folgaot/familiares.lua
]]

local V = {
	druid = {"druid;true", "elder druid;true", "ancient druid;true"},
	sorcerer = {"sorcerer;true", "master sorcerer;true", "arch sorcerer;true"},
	paladin = {"paladin;true", "royal paladin;true", "divine paladin;true"},
	knight = {"knight;true", "elite knight;true", "supreme knight;true"},
}
local function vocs(...)
	local t = {}
	for _, nome in ipairs({...}) do
		for _, v in ipairs(V[nome]) do
			t[#t + 1] = v
		end
	end
	return t
end
local TODAS = vocs("druid", "sorcerer", "paladin", "knight")

-- frente (3 pisos na frente do jogador) e area em volta do alvo
local AREA_FRENTE = {{1, 1, 1}, {0, 3, 0}}
local AREA_ALVO2 = {
	{0, 1, 1, 1, 0},
	{1, 1, 1, 1, 1},
	{1, 1, 3, 1, 1},
	{1, 1, 1, 1, 1},
	{0, 1, 1, 1, 0},
}

-- Valores oficiais do Tibia atual (Canary): id da magia, grupo e grupo secundario, recarga da magia e do grupo,
-- level e mana. O que nao esta aqui (magias da planilha que nao existem no Canary) usa os valores da lista abaixo.
-- Avatares ficam sem "cd" aqui: no FolgaOt a recarga deles e de 15 minutos.
local OFICIAL = {
	["Chill Out"] = {id = 173, grupo = "attack", grupoCd = 2000, cd = 4000, level = 1, mana = 8},
	["Mud Attack"] = {id = 174, grupo = "attack", grupoCd = 2000, cd = 2000, level = 1, mana = 6},
	["Physical Strike"] = {id = 148, grupo = "attack", grupoCd = 2000, cd = 2000, level = 16, mana = 20},
	["Strong Ice Wave"] = {id = 43, grupo = "attack", grupoCd = 2000, cd = 8000, level = 40, mana = 170},
	["Strong Terra Strike"] = {id = 153, grupo = "attack", grupo2 = "special", grupoCd = 2000, grupo2Cd = 8000, cd = 8000, level = 70, mana = 60},
	["Strong Ice Strike"] = {id = 152, grupo = "attack", grupo2 = "special", grupoCd = 2000, grupo2Cd = 8000, cd = 8000, level = 80, mana = 60},
	["Ultimate Terra Strike"] = {id = 157, grupo = "attack", grupo2 = "ultimatestrikes", grupoCd = 2000, grupo2Cd = 30000, cd = 30000, level = 90, mana = 100},
	["Ultimate Ice Strike"] = {id = 156, grupo = "attack", grupo2 = "ultimatestrikes", grupoCd = 2000, grupo2Cd = 30000, cd = 30000, level = 100, mana = 100},
	["Ice Burst"] = {id = 262, grupo = "attack", grupo2 = "burstsofnature", grupoCd = 2000, grupo2Cd = 22000, cd = 22000, level = 300, mana = 230},
	["Terra Burst"] = {id = 263, grupo = "attack", grupo2 = "burstsofnature", grupoCd = 2000, grupo2Cd = 22000, cd = 22000, level = 300, mana = 230},
	["Apprentice's Strike"] = {id = 169, grupo = "attack", grupoCd = 2000, cd = 2000, level = 8, mana = 6},
	["Buzz"] = {id = 177, grupo = "attack", grupoCd = 2000, cd = 2000, level = 1, mana = 6},
	["Scorch"] = {id = 178, grupo = "attack", grupoCd = 2000, cd = 4000, level = 1, mana = 8},
	["Great Fire Wave"] = {id = 240, grupo = "attack", grupoCd = 2000, cd = 4000, level = 38, mana = 120},
	["Lightning"] = {id = 149, grupo = "attack", grupo2 = "special", grupoCd = 2000, grupo2Cd = 8000, cd = 8000, level = 55, mana = 60},
	["Great Death Beam"] = {id = 260, grupo = "attack", grupo2 = "greatbeams", grupoCd = 2000, grupo2Cd = 6000, cd = 10000, level = 300, mana = 140},
	["Strong Flame Strike"] = {id = 150, grupo = "attack", grupo2 = "special", grupoCd = 2000, grupo2Cd = 8000, cd = 8000, level = 70, mana = 60},
	["Strong Energy Strike"] = {id = 151, grupo = "attack", grupo2 = "special", grupoCd = 2000, grupo2Cd = 8000, cd = 8000, level = 80, mana = 60},
	["Ultimate Flame Strike"] = {id = 154, grupo = "attack", grupo2 = "ultimatestrikes", grupoCd = 2000, grupo2Cd = 30000, cd = 30000, level = 90, mana = 100},
	["Ultimate Energy Strike"] = {id = 155, grupo = "attack", grupo2 = "ultimatestrikes", grupoCd = 2000, grupo2Cd = 30000, cd = 30000, level = 100, mana = 100},
	["Lesser Front Sweep"] = {id = 271, grupo = "attack", grupoCd = 2000, cd = 6000, level = 1, mana = 6},
	["Brutal Strike"] = {id = 61, grupo = "attack", grupoCd = 2000, cd = 6000, level = 16, mana = 30},
	["Front Sweep"] = {id = 59, grupo = "attack", grupoCd = 2000, cd = 6000, level = 70, mana = 200},
	["Annihilation"] = {id = 62, grupo = "attack", grupoCd = 2000, cd = 30000, level = 110, mana = 300},
	["Executioner's Throw"] = {id = 261, grupo = "attack", grupoCd = 2000, cd = 18000, level = 300, mana = 225},
	["Lesser Ethereal Spear"] = {id = 270, grupo = "attack", grupoCd = 2000, cd = 2000, level = 1, mana = 6},
	["Strong Ethereal Spear"] = {id = 57, grupo = "attack", grupoCd = 2000, cd = 8000, level = 90, mana = 55},
	["Divine Grenade"] = {id = 258, grupo = "attack", grupoCd = 2000, level = 300, mana = 160},
	["Envenom"] = {id = 142, grupo = "attack", grupoCd = 2000, cd = 40000, level = 50, mana = 30},
	["Inflict Wound"] = {id = 141, grupo = "attack", grupoCd = 2000, cd = 30000, level = 40, mana = 30},
	["Holy Flash"] = {id = 143, grupo = "attack", grupoCd = 2000, cd = 40000, level = 70, mana = 30},
	["Ignite"] = {id = 138, grupo = "attack", grupoCd = 2000, cd = 30000, level = 26, mana = 30},
	["Electrify"] = {id = 140, grupo = "attack", grupoCd = 2000, cd = 30000, level = 34, mana = 30},
	["Curse"] = {id = 139, grupo = "attack", grupoCd = 2000, cd = 40000, level = 75, mana = 30},
	["Magic Patch"] = {id = 174, grupo = "healing", grupoCd = 1000, cd = 1000, level = 1, mana = 6},
	["Bruise Bane"] = {id = 170, grupo = "healing", grupoCd = 1000, cd = 1000, level = 1, mana = 10},
	["Wound Cleansing"] = {id = 123, grupo = "healing", grupoCd = 1000, cd = 1000, level = 8, mana = 40},
	["Fair Wound Cleansing"] = {id = 239, grupo = "healing", grupoCd = 1000, cd = 1000, level = 300, mana = 90},
	["Intense Wound Cleansing"] = {id = 158, grupo = "healing", grupoCd = 1000, cd = 600000, level = 80, mana = 200},
	["Salvation"] = {id = 36, grupo = "healing", grupoCd = 1000, cd = 1000, level = 60, mana = 210},
	["Restoration"] = {id = 241, grupo = "healing", grupoCd = 1000, cd = 6000, level = 300, mana = 260},
	["Nature's Embrace"] = {id = 242, grupo = "healing", grupoCd = 1000, cd = 60000, level = 300, mana = 400},
	["Recovery"] = {id = 159, grupo = "healing", grupoCd = 1000, cd = 60000, level = 50, mana = 75},
	["Intense Recovery"] = {id = 160, grupo = "healing", grupoCd = 1000, level = 100, mana = 165},
	["Cure Electrification"] = {id = 146, grupo = "healing", grupoCd = 1000, cd = 6000, level = 22, mana = 30},
	["Cure Burning"] = {id = 145, grupo = "healing", grupoCd = 1000, cd = 6000, level = 30, mana = 30},
	["Cure Bleeding"] = {id = 144, grupo = "healing", grupoCd = 1000, cd = 6000, level = 45, mana = 30},
	["Cure Curse"] = {id = 147, grupo = "healing", grupoCd = 1000, cd = 6000, level = 80, mana = 40},
	["Cancel Magic Shield"] = {id = 245, grupo = "support", grupoCd = 2000, cd = 2000, level = 14, mana = 50},
	["Divine Empowerment"] = {id = 268, grupo = "support", grupoCd = 2000, cd = 32000, level = 300, mana = 500},
	["Chivalrous Challenge"] = {id = 237, grupo = "support", grupoCd = 2000, cd = 2000, level = 150, mana = 80},
	["Divine Dazzle"] = {id = 238, grupo = "support", grupoCd = 2000, cd = 16000, level = 250, mana = 80},
	["Expose Weakness"] = {id = 243, grupo = "support", grupo2 = "crippling", grupoCd = 2000, grupo2Cd = 12000, cd = 12000, level = 275, mana = 400},
	["Sap Strength"] = {id = 244, grupo = "support", grupo2 = "crippling", grupoCd = 2000, grupo2Cd = 12000, cd = 12000, level = 275, mana = 300},
	["Avatar of Nature"] = {id = 267, grupo = "support", grupoCd = 2000, level = 300, mana = 2200},
	["Avatar of Steel"] = {id = 264, grupo = "support", grupoCd = 2000, level = 300, mana = 800},
	["Avatar of Light"] = {id = 265, grupo = "support", grupoCd = 2000, level = 300, mana = 1500},
	["Avatar of Storm"] = {id = 266, grupo = "support", grupoCd = 2000, level = 300, mana = 2200},
	["Summon Druid Familiar"] = {grupo = "support", grupoCd = 2000, level = 200, mana = 3000},
	["Summon Knight Familiar"] = {grupo = "support", grupoCd = 2000, level = 200, mana = 1000},
	["Summon Paladin Familiar"] = {grupo = "support", grupoCd = 2000, level = 200, mana = 2000},
	["Summon Sorcerer Familiar"] = {grupo = "support", grupoCd = 2000, level = 200, mana = 3000},
	["Find Fiend"] = {id = 248, grupo = "support", grupoCd = 2000, cd = 2000, level = 25, mana = 20},
	["Light Magic Missile Rune"] = {grupo = "support", grupoCd = 2000, cd = 2000, level = 15, mana = 120},
	["Conjure Wand of Darkness"] = {id = 92, grupo = "support", grupoCd = 2000, cd = 1800000, level = 41, mana = 250},
}

local proximoId = 300 -- magias sem id oficial (fora da faixa do Tibia atual)
-- magias da planilha que nao existem no Tibia 2025: ficam de fora (as magias sao iguais as do Tibia atual)
local FORA_DO_TIBIA = {
	["Forked Thorns"] = true, ["Forked Glacier"] = true, ["Death Echo"] = true, ["Shield Bash"] = true, ["Shield Slam"] = true,
	["Ethereal Barrage"] = true, ["Divine Barrage"] = true, ["Shared Conservation"] = true, ["Elemental Synthesis"] = true,
	["Divine Defiance"] = true, ["Master of Decay"] = true, ["Master of Flames"] = true, ["Master of Thunder"] = true,
}

local function registrar(spell, cfg)
	if FORA_DO_TIBIA[cfg[1]] then
		return
	end
	local o = OFICIAL[cfg[1]] or {}
	spell:name(cfg[1])
	spell:words(cfg[2])
	spell:level(o.level or cfg[3])
	spell:mana(o.mana or cfg[4])
	spell:cooldown(o.cd or cfg[5])
	local grupo = o.grupo or cfg.grupo or "attack"
	local grupoCd = o.grupoCd or cfg.grupoCd or (grupo == "healing" and 1000 or 2000)
	if o.grupo2 then
		spell:group(grupo, o.grupo2)
		spell:groupCooldown(grupoCd, o.grupo2Cd or 0)
	else
		spell:group(grupo)
		spell:groupCooldown(grupoCd)
	end
	if o.id then
		spell:id(o.id)
	else
		spell:id(proximoId)
		proximoId = proximoId + 1
	end
	spell:needLearn(false)
	spell:isPremium(false)
	spell:isAggressive(cfg.agressiva ~= false)
	if cfg.alcance then
		spell:range(cfg.alcance)
		spell:blockWalls(true)
		if cfg.alvo then
			spell:needTarget(true)
		else
			spell:needCasterTargetOrDirection(true)
		end
	end
	if cfg.direcao then
		spell:needDirection(true)
	end
	if cfg.proprio then
		spell:isSelfTarget(true)
	end
	if cfg.nomeParam then
		spell:hasParams(true)
		spell:hasPlayerNameParam(true)
		spell:needTarget(true)
	end
	if cfg.arma then
		spell:needWeapon(true)
	end
	spell:vocation(unpack(cfg.vocs))
	spell:register()
end

local nFormula = 0
local function formula(combat, tipo, f)
	nFormula = nFormula + 1
	local nome = "folgaotFormulaTibia" .. nFormula
	_G[nome] = f
	combat:setCallback(tipo, nome)
end

-- dano por nivel magico: {mlMin, baseMin, mlMax, baseMax}
local function porMagia(k, cura)
	return function(player, level, ml)
		local min = level / 5 + ml * k[1] + k[2]
		local max = level / 5 + ml * k[3] + k[4]
		if cura then
			return min, max
		end
		return -min, -max
	end
end
-- dano por skill e ataque da arma (knight)
local function porArma(k)
	return function(player, skill, attack, factor)
		local lvl = player:getLevel() / 5
		return -(lvl + skill * attack * k[1] + k[2]), -(lvl + skill * attack * k[3] + k[4])
	end
end
-- dano por distance (paladin)
local function porDistancia(k)
	return function(player, level, ml)
		local d = player:getEffectiveSkillLevel(SKILL_DISTANCE)
		return -(level / 5 + d * k[1] + k[2]), -(level / 5 + d * k[3] + k[4])
	end
end

local function novoCombat(tipo, efeito, projetil, area)
	local c = Combat()
	c:setParameter(COMBAT_PARAM_TYPE, tipo)
	if efeito then
		c:setParameter(COMBAT_PARAM_EFFECT, efeito)
	end
	if projetil then
		c:setParameter(COMBAT_PARAM_DISTANCEEFFECT, projetil)
	end
	if area then
		c:setArea(createCombatArea(area))
	end
	if tipo == COMBAT_PHYSICALDAMAGE then
		c:setParameter(COMBAT_PARAM_BLOCKARMOR, true)
	end
	return c
end

-- ============================================================ ATAQUE
-- {nome, palavras, level, mana, cooldown, tipo, efeito, projetil, area, calculo, k, opcoes}
local ATAQUES = {
	-- Druid
	{"Chill Out", "exevo infir frigo hur", 1, 8, 4000, COMBAT_ICEDAMAGE, CONST_ME_ICEAREA, nil, AREA_WAVE3, "ml", {0.4, 3, 0.8, 6}, {vocs = vocs("druid"), direcao = true}},
	{"Mud Attack", "exori infir tera", 1, 6, 2000, COMBAT_EARTHDAMAGE, CONST_ME_CARNIPHILA, CONST_ANI_EARTH, nil, "ml", {0.4, 3, 0.8, 6}, {vocs = vocs("druid"), alcance = 3}},
	{"Physical Strike", "exori moe ico", 16, 20, 2000, COMBAT_PHYSICALDAMAGE, CONST_ME_DRAWBLOOD, CONST_ANI_WHIRLWINDCLUB, nil, "ml", {1.4, 8, 2.2, 14}, {vocs = vocs("druid"), alcance = 3}},
	{"Strong Ice Wave", "exevo gran frigo hur", 40, 170, 8000, COMBAT_ICEDAMAGE, CONST_ME_ICEATTACK, nil, AREA_SQUAREWAVE5, "ml", {4.5, 20, 7.6, 48}, {vocs = vocs("druid"), direcao = true}},
	{"Strong Terra Strike", "exori gran tera", 70, 60, 8000, COMBAT_EARTHDAMAGE, CONST_ME_SMALLPLANTS, CONST_ANI_EARTH, nil, "ml", {2.8, 16, 4.4, 28}, {vocs = vocs("druid"), alcance = 3}},
	{"Strong Ice Strike", "exori gran frigo", 80, 60, 8000, COMBAT_ICEDAMAGE, CONST_ME_ICEATTACK, CONST_ANI_SMALLICE, nil, "ml", {2.8, 16, 4.4, 28}, {vocs = vocs("druid"), alcance = 3}},
	{"Forked Thorns", "exevo fur tera", 80, 180, 12000, COMBAT_EARTHDAMAGE, CONST_ME_SMALLPLANTS, CONST_ANI_EARTH, AREA_ALVO2, "ml", {3, 30, 6, 60}, {vocs = vocs("druid"), alcance = 5, alvo = true}},
	{"Forked Glacier", "exevo fur frigo", 90, 190, 12000, COMBAT_ICEDAMAGE, CONST_ME_ICETORNADO, CONST_ANI_SMALLICE, AREA_ALVO2, "ml", {3, 30, 6, 60}, {vocs = vocs("druid"), alcance = 5, alvo = true}},
	{"Ultimate Terra Strike", "exori max tera", 90, 100, 30000, COMBAT_EARTHDAMAGE, CONST_ME_STONES, CONST_ANI_EARTH, nil, "ml", {4.5, 35, 7.3, 55}, {vocs = vocs("druid"), alcance = 3}},
	{"Ultimate Ice Strike", "exori max frigo", 100, 100, 30000, COMBAT_ICEDAMAGE, CONST_ME_ICETORNADO, CONST_ANI_SMALLICE, nil, "ml", {4.5, 35, 7.3, 55}, {vocs = vocs("druid"), alcance = 3}},
	{"Ice Burst", "exevo ulus frigo", 300, 230, 22000, COMBAT_ICEDAMAGE, CONST_ME_ICETORNADO, nil, AREA_CIRCLE5X5, "ml", {6, 80, 12, 160}, {vocs = vocs("druid"), proprio = true}},
	{"Terra Burst", "exevo ulus tera", 300, 230, 22000, COMBAT_EARTHDAMAGE, CONST_ME_BIGPLANTS, nil, AREA_CIRCLE5X5, "ml", {6, 80, 12, 160}, {vocs = vocs("druid"), proprio = true}},
	-- Druid e Sorcerer
	{"Apprentice's Strike", "exori min flam", 8, 6, 2000, COMBAT_FIREDAMAGE, CONST_ME_FIREATTACK, CONST_ANI_FIRE, nil, "ml", {0.6, 5, 1.2, 10}, {vocs = vocs("druid", "sorcerer"), alcance = 3}},
	-- Sorcerer
	{"Buzz", "exori infir vis", 1, 6, 2000, COMBAT_ENERGYDAMAGE, CONST_ME_ENERGYAREA, CONST_ANI_ENERGY, nil, "ml", {0.4, 3, 0.8, 6}, {vocs = vocs("sorcerer"), alcance = 3}},
	{"Scorch", "exevo infir flam hur", 1, 8, 4000, COMBAT_FIREDAMAGE, CONST_ME_FIREAREA, nil, AREA_WAVE3, "ml", {0.4, 3, 0.8, 6}, {vocs = vocs("sorcerer"), direcao = true}},
	{"Great Fire Wave", "exevo gran flam hur", 38, 120, 4000, COMBAT_FIREDAMAGE, CONST_ME_FIREAREA, nil, AREA_SQUAREWAVE5, "ml", {1.2, 10, 2.8, 20}, {vocs = vocs("sorcerer"), direcao = true}},
	{"Lightning", "exori amp vis", 55, 60, 8000, COMBAT_ENERGYDAMAGE, CONST_ME_PURPLEENERGY, CONST_ANI_ENERGY, AREA_CROSS1X1, "ml", {2.2, 20, 3.8, 40}, {vocs = vocs("sorcerer"), alcance = 4, alvo = true}},
	{"Great Death Beam", "exevo max mort", 300, 140, 10000, COMBAT_DEATHDAMAGE, CONST_ME_MORTAREA, nil, AREA_BEAM8, "ml", {4, 40, 8, 80}, {vocs = vocs("sorcerer"), direcao = true}},
	{"Strong Flame Strike", "exori gran flam", 70, 60, 8000, COMBAT_FIREDAMAGE, CONST_ME_FIREATTACK, CONST_ANI_FIRE, nil, "ml", {2.8, 16, 4.4, 28}, {vocs = vocs("sorcerer"), alcance = 3}},
	{"Strong Energy Strike", "exori gran vis", 80, 60, 8000, COMBAT_ENERGYDAMAGE, CONST_ME_ENERGYHIT, CONST_ANI_ENERGY, nil, "ml", {2.8, 16, 4.4, 28}, {vocs = vocs("sorcerer"), alcance = 3}},
	{"Ultimate Flame Strike", "exori max flam", 90, 100, 30000, COMBAT_FIREDAMAGE, CONST_ME_FIREATTACK, CONST_ANI_FIRE, nil, "ml", {4.5, 35, 7.3, 55}, {vocs = vocs("sorcerer"), alcance = 3}},
	{"Ultimate Energy Strike", "exori max vis", 100, 100, 30000, COMBAT_ENERGYDAMAGE, CONST_ME_ENERGYHIT, CONST_ANI_ENERGY, nil, "ml", {4.5, 35, 7.3, 55}, {vocs = vocs("sorcerer"), alcance = 3}},
	{"Death Echo", "exevo mort ora", 120, 300, 12000, COMBAT_DEATHDAMAGE, CONST_ME_MORTAREA, nil, AREA_CIRCLE3X3, "ml", {4.5, 50, 9, 100}, {vocs = vocs("sorcerer"), proprio = true}},
	-- Knight (skill e arma)
	{"Lesser Front Sweep", "exori infir min", 1, 6, 6000, COMBAT_PHYSICALDAMAGE, CONST_ME_HITAREA, nil, AREA_FRENTE, "arma", {0.015, 4, 0.025, 8}, {vocs = vocs("knight"), direcao = true}},
	{"Brutal Strike", "exori ico", 16, 30, 6000, COMBAT_PHYSICALDAMAGE, CONST_ME_HITAREA, nil, nil, "arma", {0.035, 8, 0.055, 14}, {vocs = vocs("knight"), alcance = 1, alvo = true, arma = true}},
	{"Shield Bash", "exori ico scu", 18, 30, 4000, COMBAT_PHYSICALDAMAGE, CONST_ME_BLOCKHIT, nil, nil, "arma", {0.03, 6, 0.05, 10}, {vocs = vocs("knight"), alcance = 1, alvo = true, atordoa = 1500}},
	{"Shield Slam", "exori scu", 30, 90, 6000, COMBAT_PHYSICALDAMAGE, CONST_ME_BLOCKHIT, nil, AREA_SQUARE1X1, "arma", {0.03, 6, 0.05, 12}, {vocs = vocs("knight"), proprio = true}},
	{"Front Sweep", "exori min", 70, 200, 6000, COMBAT_PHYSICALDAMAGE, CONST_ME_HITAREA, nil, AREA_FRENTE, "arma", {0.04, 10, 0.065, 20}, {vocs = vocs("knight"), direcao = true, arma = true}},
	{"Annihilation", "exori gran ico", 110, 300, 30000, COMBAT_PHYSICALDAMAGE, CONST_ME_DRAWBLOOD, nil, nil, "arma", {0.09, 20, 0.14, 40}, {vocs = vocs("knight"), alcance = 1, alvo = true, arma = true}},
	{"Executioner's Throw", "exori amp kor", 300, 225, 18000, COMBAT_PHYSICALDAMAGE, CONST_ME_DRAWBLOOD, CONST_ANI_WHIRLWINDAXE, nil, "arma", {0.08, 20, 0.12, 40}, {vocs = vocs("knight"), alcance = 5, alvo = true, sangra = true}},
	-- Paladin
	{"Lesser Ethereal Spear", "exori infir con", 1, 6, 2000, COMBAT_PHYSICALDAMAGE, CONST_ME_DRAWBLOOD, CONST_ANI_ETHEREALSPEAR, nil, "dist", {0.4, 2, 0.7, 5}, {vocs = vocs("paladin"), alcance = 7, alvo = true}},
	{"Ethereal Barrage", "exori dir moe", 60, 135, 4000, COMBAT_PHYSICALDAMAGE, CONST_ME_DRAWBLOOD, CONST_ANI_ETHEREALSPEAR, AREA_BEAM5, "dist", {1.2, 10, 2, 20}, {vocs = vocs("paladin"), direcao = true}},
	{"Divine Barrage", "exori dir san", 70, 140, 4000, COMBAT_HOLYDAMAGE, CONST_ME_HOLYDAMAGE, nil, AREA_BEAM5, "ml", {3, 20, 5, 40}, {vocs = vocs("paladin"), direcao = true}},
	{"Strong Ethereal Spear", "exori gran con", 90, 55, 8000, COMBAT_PHYSICALDAMAGE, CONST_ME_DRAWBLOOD, CONST_ANI_ETHEREALSPEAR, nil, "dist", {1.6, 10, 2.4, 20}, {vocs = vocs("paladin"), alcance = 7, alvo = true}},
	{"Divine Grenade", "exevo tempo mas san", 300, 160, 26000, COMBAT_HOLYDAMAGE, CONST_ME_HOLYAREA, CONST_ANI_SMALLHOLY, AREA_ALVO2, "ml", {4.5, 40, 8, 80}, {vocs = vocs("paladin"), alcance = 7, alvo = true}},
}

local atordoar = Condition(CONDITION_PARALYZE)
atordoar:setParameter(CONDITION_PARAM_TICKS, 1500)
atordoar:setFormula(-0.9, 0, -0.9, 0)

local function sangramento(player)
	local c = Condition(CONDITION_BLEEDING)
	c:setParameter(CONDITION_PARAM_DELAYED, true)
	c:setParameter(CONDITION_PARAM_OWNER, player:getId())
	c:addDamage(10, 2000, -math.floor(player:getLevel() / 4 + 10))
	return c
end

for _, a in ipairs(ATAQUES) do
	local nome, palavras, level, mana, cd, tipo, efeito, proj, area, calc, k, op = unpack(a, 1, 12)
	local c = novoCombat(tipo, efeito, proj, area)
	if calc == "ml" then
		formula(c, CALLBACK_PARAM_LEVELMAGICVALUE, porMagia(k))
	elseif calc == "dist" then
		formula(c, CALLBACK_PARAM_LEVELMAGICVALUE, porDistancia(k))
	else
		formula(c, CALLBACK_PARAM_SKILLVALUE, porArma(k))
		c:setParameter(COMBAT_PARAM_USECHARGES, true)
	end
	if op.atordoa then
		c:addCondition(atordoar)
	end
	local s = Spell(SPELL_INSTANT)
	function s.onCastSpell(creature, variant)
		local ok = c:execute(creature, variant)
		if ok and op.sangra then
			local alvo = Creature(variant:getNumber())
			if alvo and alvo:getHealth() > 0 then
				alvo:addCondition(sangramento(creature))
			end
		end
		return ok
	end
	op[1], op[2], op[3], op[4], op[5] = nome, palavras, level, mana, cd
	registrar(s, op)
end

-- ============================================================ DANO CONTINUO (utori)
-- {nome, palavras, level, mana, cooldown, condicao, tipo, efeito, projetil, vocs, rodadas}
local DOTS = {
	{"Envenom", "utori pox", 50, 30, 40000, CONDITION_POISON, COMBAT_EARTHDAMAGE, CONST_ME_GREEN_RINGS, CONST_ANI_POISON, vocs("druid"), 20},
	{"Inflict Wound", "utori kor", 40, 30, 30000, CONDITION_BLEEDING, COMBAT_PHYSICALDAMAGE, CONST_ME_DRAWBLOOD, CONST_ANI_THROWINGKNIFE, vocs("knight"), 12},
	{"Holy Flash", "utori san", 70, 30, 40000, CONDITION_DAZZLED, COMBAT_HOLYDAMAGE, CONST_ME_HOLYDAMAGE, CONST_ANI_SMALLHOLY, vocs("paladin"), 15},
	{"Ignite", "utori flam", 26, 30, 30000, CONDITION_FIRE, COMBAT_FIREDAMAGE, CONST_ME_HITBYFIRE, CONST_ANI_FIRE, vocs("sorcerer"), 12},
	{"Electrify", "utori vis", 34, 30, 30000, CONDITION_ENERGY, COMBAT_ENERGYDAMAGE, CONST_ME_ENERGYHIT, CONST_ANI_ENERGY, vocs("sorcerer"), 12},
	{"Curse", "utori mort", 75, 30, 40000, CONDITION_CURSED, COMBAT_DEATHDAMAGE, CONST_ME_SMALLCLOUDS, CONST_ANI_DEATH, vocs("sorcerer"), 15},
}

for _, d in ipairs(DOTS) do
	local nome, palavras, level, mana, cd, cond, tipo, efeito, proj, vv, rodadas = unpack(d, 1, 11)
	local c = novoCombat(tipo, efeito, proj)
	formula(c, CALLBACK_PARAM_LEVELMAGICVALUE, function(player, lvl, ml) return -(lvl / 10 + 5), -(lvl / 8 + 10) end)
	local s = Spell(SPELL_INSTANT)
	function s.onCastSpell(creature, variant)
		local ok = c:execute(creature, variant)
		local alvo = Creature(variant:getNumber())
		if ok and alvo and alvo:getHealth() > 0 then
			local dot = Condition(cond)
			dot:setParameter(CONDITION_PARAM_DELAYED, true)
			dot:setParameter(CONDITION_PARAM_OWNER, creature:getId())
			local forca = creature:getLevel() / 6 + creature:getMagicLevel() * 1.5 + 10
			if cond == CONDITION_BLEEDING then
				forca = creature:getLevel() / 5 + creature:getEffectiveSkillLevel(SKILL_SWORD) / 2 + 10
			end
			dot:addDamage(rodadas, 2000, -math.floor(forca))
			alvo:addCondition(dot)
		end
		return ok
	end
	registrar(s, {nome, palavras, level, mana, cd, vocs = vv, alcance = 3, alvo = true})
end

-- ============================================================ CURA
-- {nome, palavras, level, mana, cooldown, k(ml ou level), efeito, vocs, por level?}
local CURAS = {
	{"Magic Patch", "exura infir", 1, 6, 1000, {1.2, 10, 2, 20}, CONST_ME_MAGIC_BLUE, vocs("druid", "paladin", "sorcerer")},
	{"Bruise Bane", "exura infir ico", 1, 10, 1000, {0, 10, 0, 25}, CONST_ME_MAGIC_GREEN, vocs("knight"), porLevel = {0.5, 0.8}},
	{"Wound Cleansing", "exura ico", 8, 40, 1000, {4, 25, 7.95, 51}, CONST_ME_MAGIC_GREEN, vocs("knight")},
	{"Fair Wound Cleansing", "exura med ico", 300, 90, 1000, {15, 200, 22, 350}, CONST_ME_MAGIC_GREEN, vocs("knight")},
	{"Intense Wound Cleansing", "exura gran ico", 80, 200, 600000, {25, 300, 35, 500}, CONST_ME_MAGIC_GREEN, vocs("knight")},
	{"Salvation", "exura gran san", 60, 210, 1000, {12, 75, 16, 125}, CONST_ME_HOLYAREA, vocs("paladin")},
	{"Restoration", "exura max vita", 300, 260, 6000, {15, 200, 25, 350}, CONST_ME_MAGIC_BLUE, vocs("druid", "sorcerer")},
}

for _, h in ipairs(CURAS) do
	local nome, palavras, level, mana, cd, k, efeito, vv = unpack(h)
	local c = Combat()
	c:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
	c:setParameter(COMBAT_PARAM_EFFECT, efeito)
	c:setParameter(COMBAT_PARAM_DISPEL, CONDITION_PARALYZE)
	c:setParameter(COMBAT_PARAM_AGGRESSIVE, false)
	if h.porLevel then
		local pl = h.porLevel
		formula(c, CALLBACK_PARAM_LEVELMAGICVALUE, function(player, lvl, ml) return lvl * pl[1] + k[2], lvl * pl[2] + k[4] end)
	else
		formula(c, CALLBACK_PARAM_LEVELMAGICVALUE, porMagia(k, true))
	end
	local s = Spell(SPELL_INSTANT)
	function s.onCastSpell(creature, variant)
		return c:execute(creature, variant)
	end
	registrar(s, {nome, palavras, level, mana, cd, vocs = vv, grupo = "healing", agressiva = false, proprio = true})
end

-- Nature's Embrace: cura forte em outro jogador (exura gran sio "nome")
do
	local c = Combat()
	c:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
	c:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_GREEN)
	c:setParameter(COMBAT_PARAM_DISPEL, CONDITION_PARALYZE)
	c:setParameter(COMBAT_PARAM_AGGRESSIVE, false)
	formula(c, CALLBACK_PARAM_LEVELMAGICVALUE, porMagia({10, 100, 20, 200}, true))
	local s = Spell(SPELL_INSTANT)
	function s.onCastSpell(creature, variant)
		creature:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
		return c:execute(creature, variant)
	end
	registrar(s, {"Nature's Embrace", "exura gran sio", 300, 400, 60000, vocs = vocs("druid"), grupo = "healing", agressiva = false, nomeParam = true})
end

-- Recuperacao (vida aos poucos)
for _, r in ipairs({{"Recovery", "utura", 50, 75, 60000, 20, 10}, {"Intense Recovery", "utura gran", 100, 165, 60000, 40, 5}}) do
	local nome, palavras, level, mana, cd, base, div = unpack(r)
	local s = Spell(SPELL_INSTANT)
	function s.onCastSpell(creature, variant)
		local c = Condition(CONDITION_REGENERATION)
		c:setParameter(CONDITION_PARAM_SUBID, 88)
		c:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
		c:setParameter(CONDITION_PARAM_TICKS, 60000)
		c:setParameter(CONDITION_PARAM_HEALTHGAIN, math.floor(base + creature:getLevel() / div))
		c:setParameter(CONDITION_PARAM_HEALTHTICKS, 3000)
		creature:addCondition(c)
		creature:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
		return true
	end
	registrar(s, {nome, palavras, level, mana, cd, vocs = vocs("knight", "paladin"), grupo = "healing", agressiva = false, proprio = true})
end

-- Shared Conservation: vida aos poucos para o grupo perto
do
	local s = Spell(SPELL_INSTANT)
	function s.onCastSpell(creature, variant)
		local alvos = {creature}
		local party = creature:getParty()
		if party then
			alvos = party:getMembers()
			alvos[#alvos + 1] = party:getLeader()
		end
		local pos = creature:getPosition()
		for _, p in ipairs(alvos) do
			if p:getPosition():getDistance(pos) <= 7 then
				local c = Condition(CONDITION_REGENERATION)
				c:setParameter(CONDITION_PARAM_SUBID, 89)
				c:setParameter(CONDITION_PARAM_TICKS, 30000)
				c:setParameter(CONDITION_PARAM_HEALTHGAIN, math.floor(15 + creature:getMagicLevel() * 2))
				c:setParameter(CONDITION_PARAM_HEALTHTICKS, 3000)
				p:addCondition(c)
				p:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
			end
		end
		return true
	end
	registrar(s, {"Shared Conservation", "utura sio", 20, 120, 60000, vocs = vocs("druid"), grupo = "healing", agressiva = false, proprio = true})
end

-- Remedios (tiram uma condicao)
for _, r in ipairs({
	{"Cure Electrification", "exana vis", 22, 30, CONDITION_ENERGY, vocs("druid")},
	{"Cure Burning", "exana flam", 30, 30, CONDITION_FIRE, vocs("druid")},
	{"Cure Bleeding", "exana kor", 45, 30, CONDITION_BLEEDING, vocs("druid", "knight")},
	{"Cure Curse", "exana mort", 80, 40, CONDITION_CURSED, vocs("paladin")},
	{"Cancel Magic Shield", "exana vita", 14, 50, CONDITION_MANASHIELD, vocs("druid", "sorcerer")},
}) do
	local nome, palavras, level, mana, cond, vv = unpack(r)
	local s = Spell(SPELL_INSTANT)
	function s.onCastSpell(creature, variant)
		creature:removeCondition(cond)
		creature:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
		return true
	end
	registrar(s, {nome, palavras, level, mana, cond == CONDITION_MANASHIELD and 2000 or 6000, vocs = vv, grupo = "healing", agressiva = false, proprio = true})
end

-- ============================================================ SUPORTE (bonus temporarios)
-- {nome, palavras, level, mana, cooldown, segundos, {parametro, valor}..., vocs, efeito}
local BONUS = {
	{"Elemental Synthesis", "utito dru", 20, 60, 30000, 15, {{CONDITION_PARAM_STAT_MAGICPOINTS, 3}}, vocs("druid"), CONST_ME_MAGIC_GREEN},
	{"Divine Defiance", "utori hur", 20, 80, 30000, 10, {{CONDITION_PARAM_SKILL_SHIELD, 15}}, vocs("paladin"), CONST_ME_HOLYAREA},
	{"Divine Empowerment", "utevo grav san", 300, 500, 32000, 20, {{CONDITION_PARAM_STAT_MAGICPOINTS, 5}, {CONDITION_PARAM_SKILL_DISTANCEPERCENT, 115}}, vocs("paladin"), CONST_ME_HOLYAREA},
	{"Master of Decay", "uteta mort", 20, 100, 30000, 12, {{CONDITION_PARAM_STAT_MAGICPOINTS, 2}}, vocs("sorcerer"), CONST_ME_MORTAREA},
	{"Master of Flames", "uteta flam", 20, 100, 30000, 12, {{CONDITION_PARAM_STAT_MAGICPOINTS, 2}}, vocs("sorcerer"), CONST_ME_FIREAREA},
	{"Master of Thunder", "uteta vis", 20, 100, 30000, 12, {{CONDITION_PARAM_STAT_MAGICPOINTS, 2}}, vocs("sorcerer"), CONST_ME_ENERGYAREA},
}
local subid = 90
for _, b in ipairs(BONUS) do
	local nome, palavras, level, mana, cd, seg, params, vv, efeito = unpack(b)
	local cond = Condition(CONDITION_ATTRIBUTES)
	cond:setParameter(CONDITION_PARAM_SUBID, subid)
	subid = subid + 1
	cond:setParameter(CONDITION_PARAM_BUFF_SPELL, true)
	cond:setParameter(CONDITION_PARAM_TICKS, seg * 1000)
	for _, p in ipairs(params) do
		cond:setParameter(p[1], p[2])
	end
	local s = Spell(SPELL_INSTANT)
	function s.onCastSpell(creature, variant)
		creature:addCondition(cond)
		creature:getPosition():sendMagicEffect(efeito)
		return true
	end
	registrar(s, {nome, palavras, level, mana, cd, vocs = vv, grupo = "support", agressiva = false, proprio = true})
end

-- Desafios (puxam os monstros para si)
local function desafio(area, efeito)
	local c = Combat()
	c:setParameter(COMBAT_PARAM_EFFECT, efeito)
	c:setArea(createCombatArea(area))
	nFormula = nFormula + 1
	local fn = "folgaotDesafio" .. nFormula
	_G[fn] = function(creature, target)
		return doChallengeCreature(creature, target)
	end
	c:setCallback(CALLBACK_PARAM_TARGETCREATURE, fn)
	return c
end
for _, d in ipairs({
	{"Chivalrous Challenge", "exeta amp res", 150, 80, 2000, AREA_CIRCLE5X5, CONST_ME_MAGIC_BLUE, vocs("knight")},
	{"Divine Dazzle", "exana amp res", 250, 80, 16000, AREA_CIRCLE3X3, CONST_ME_HOLYAREA, vocs("paladin")},
}) do
	local nome, palavras, level, mana, cd, area, efeito, vv = unpack(d)
	local c = desafio(area, efeito)
	local s = Spell(SPELL_INSTANT)
	function s.onCastSpell(creature, variant)
		return c:execute(creature, variant)
	end
	registrar(s, {nome, palavras, level, mana, cd, vocs = vv, grupo = "support", proprio = true})
end

-- Expose Weakness e Sap Strength (como no Tibia atual): area 3x3 em volta do alvo (ou do sorcerer, sem alvo),
-- 16 s; exposto = +5% de dano recebido, enfraquecido = -10% de dano causado (efeito em magias_efeitos.lua)
for _, a in ipairs({
	{"Expose Weakness", "exori moe", 400, "exposto", CONST_ME_MORTAREA, "crippling"},
	{"Sap Strength", "exori kor", 300, "enfraquecido", CONST_ME_SMALLCLOUDS, "crippling"},
}) do
	local nome, palavras, mana, tipo, efeito = unpack(a)
	local s = Spell(SPELL_INSTANT)
	function s.onCastSpell(creature, variant)
		local alvo = creature:getTarget()
		local pos = (alvo and alvo:isMonster()) and alvo:getPosition() or creature:getPosition()
		for _, m in ipairs(Game.getSpectators(pos, false, false, 1, 1, 1, 1)) do
			if m:isMonster() and not m:getMaster() then
				FolgaotMarcarMonstro(m, tipo, 16)
			end
		end
		for dx = -1, 1 do
			for dy = -1, 1 do
				Position(pos.x + dx, pos.y + dy, pos.z):sendMagicEffect(efeito)
			end
		end
		return true
	end
	registrar(s, {nome, palavras, 275, mana, 12000, vocs = vocs("sorcerer"), grupo = "support", proprio = true})
end

-- Avatares como no Canary (estagio maximo da Wheel), cooldown de 15 minutos no FolgaOt: 15 s transformado, 15% menos dano recebido,
-- todo ataque e critico (+15% de dano), level 300, recarga de 15 minutos. Efeitos: data/scripts/helblazer/magias_efeitos.lua
-- Com os graficos do Tibia 15 o personagem vira o avatar de verdade (mesmas roupas do Canary)
for _, a in ipairs({
	{"Avatar of Nature", "uteta res dru", vocs("druid"), 1596, 2200},
	{"Avatar of Steel", "uteta res eq", vocs("knight"), 1593, 800},
	{"Avatar of Light", "uteta res sac", vocs("paladin"), 1594, 1500},
	{"Avatar of Storm", "uteta res ven", vocs("sorcerer"), 1595, 2200},
}) do
	local nome, palavras, vv, look, manaAvatar = unpack(a)
	local s = Spell(SPELL_INSTANT)
	function s.onCastSpell(creature, variant)
		local roupa = Condition(CONDITION_OUTFIT)
		roupa:setTicks(15000)
		local o = creature:getOutfit()
		o.lookType = look
		o.lookTypeEx = 0
		o.lookAddons = 0
		o.lookMount = 0
		roupa:setOutfit(o)
		creature:addCondition(roupa)
		FolgaotAvatar(creature, 15)
		creature:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
		creature:say(nome:upper() .. "!", TALKTYPE_MONSTER_SAY)
		return true
	end
	registrar(s, {nome, palavras, 300, manaAvatar, 15 * 60 * 1000, vocs = vv, grupo = "support", agressiva = false, proprio = true, grupoCd = 2000})
end

-- Familiares (15 minutos)
for _, f in ipairs({
	{"Summon Druid Familiar", "utevo gran res dru", vocs("druid"), "Familiar do Druida", 3000},
	{"Summon Knight Familiar", "utevo gran res eq", vocs("knight"), "Familiar do Cavaleiro", 1000},
	{"Summon Paladin Familiar", "utevo gran res sac", vocs("paladin"), "Familiar do Paladino", 2000},
	{"Summon Sorcerer Familiar", "utevo gran res ven", vocs("sorcerer"), "Familiar do Feiticeiro", 3000},
}) do
	local nome, palavras, vv, monstro, manaFamiliar = unpack(f)
	local s = Spell(SPELL_INSTANT)
	function s.onCastSpell(creature, variant)
		for _, sm in ipairs(creature:getSummons()) do
			if sm:getName() == monstro then
				creature:sendCancelMessage("Voce ja tem um familiar.")
				creature:getPosition():sendMagicEffect(CONST_ME_POFF)
				return false
			end
		end
		local m = Game.createMonster(monstro, creature:getPosition(), true, false)
		if not m then
			creature:sendCancelMessage("Nao ha espaco para o familiar.")
			creature:getPosition():sendMagicEffect(CONST_ME_POFF)
			return false
		end
		creature:addSummon(m)
		m:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		local id = m:getId()
		addEvent(function()
			local x = Monster(id)
			if x then
				x:getPosition():sendMagicEffect(CONST_ME_POFF)
				x:remove()
			end
		end, 15 * 60 * 1000)
		return true
	end
	registrar(s, {nome, palavras, 200, manaFamiliar, 1800000, vocs = vv, grupo = "support", agressiva = false, proprio = true})
end

-- Find Fiend: mostra para onde esta o monstro mais forte por perto
do
	local DIRS = {"norte", "nordeste", "leste", "sudeste", "sul", "sudoeste", "oeste", "noroeste"}
	local s = Spell(SPELL_INSTANT)
	function s.onCastSpell(creature, variant)
		local pos = creature:getPosition()
		local melhor
		for _, m in ipairs(Game.getSpectators(pos, false, false, 60, 60, 40, 40)) do
			if m:isMonster() and not m:getMaster() and m:getPosition().z == pos.z and (not melhor or m:getMaxHealth() > melhor:getMaxHealth()) then
				melhor = m
			end
		end
		if not melhor then
			creature:sendTextMessage(MESSAGE_INFO_DESCR, "Nenhum monstro por perto.")
			return true
		end
		local mp = melhor:getPosition()
		local dx, dy = mp.x - pos.x, mp.y - pos.y
		local ang = (math.deg(math.atan2(dx, -dy)) + 360 + 22.5) % 360
		local dist = math.max(math.abs(dx), math.abs(dy))
		creature:sendTextMessage(MESSAGE_INFO_DESCR, string.format("%s esta %s, ao %s.", melhor:getName(), dist <= 10 and "perto" or "longe", DIRS[math.floor(ang / 45) + 1]))
		pos:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		return true
	end
	registrar(s, {"Find Fiend", "exiva moe res", 25, 20, 2000, vocs = TODAS, grupo = "support", agressiva = false, proprio = true})
end

-- Conjurar
for _, cj in ipairs({
	{"Light Magic Missile Rune", "adori min vis", 15, 120, 2260, 2287, 10, vocs("druid", "sorcerer")},
	{"Conjure Wand of Darkness", "exevo gran mort", 41, 250, 0, 2188, 1, vocs("sorcerer")},
}) do
	local nome, palavras, level, mana, de, para, qtd, vv = unpack(cj)
	local s = Spell(SPELL_INSTANT)
	function s.onCastSpell(creature, variant)
		if de == 0 then
			if creature:addItem(para, qtd) then
				creature:getPosition():sendMagicEffect(CONST_ME_MAGIC_RED)
				return true
			end
			creature:sendCancelMessage("Voce nao tem espaco.")
			return false
		end
		return creature:conjureItem(de, para, qtd)
	end
	registrar(s, {nome, palavras, level, mana, de == 0 and 1800000 or 2000, vocs = vv, grupo = "support", agressiva = false, proprio = true})
end
