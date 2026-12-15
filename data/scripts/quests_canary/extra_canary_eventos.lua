-- FolgaOt: eventos da camada de compatibilidade do Canary (data/scripts/lib/extra_canary.lua)
-- CreatureEvent, GlobalEvent e EventCallback ficam aqui porque nao podem ser registrados nos arquivos de lib.

-- creatureOnCombat: dano em jogador (onHealthChange registrado no login) e ataque de jogador em monstro (onTargetCombat)
-- damage segue o Canary: valores negativos para dano (como chegam aqui no onHealthChange); o retorno o servidor trata com abs
function CanaryCombate(caster, alvo, pd, pt, sd, st)
	local lista = CanaryCallbacks.creatureOnCombat
	if #lista == 0 then return pd, pt, sd, st end
	local damage = {primary = {value = -math.abs(pd), type = pt}, secondary = {value = -math.abs(sd), type = st}}
	for _, cb in ipairs(lista) do
		local ok, err = pcall(cb.creatureOnCombat, caster, alvo, damage)
		if not ok then print(">> [Erro] creatureOnCombat " .. cb.nome .. ": " .. tostring(err)) end
	end
	return math.abs(damage.primary.value), damage.primary.type, math.abs(damage.secondary.value), damage.secondary.type
end

local danoJogador = CreatureEvent("CanaryCombateJogador")
function danoJogador.onHealthChange(creature, attacker, pd, pt, sd, st, origin)
	pd, sd = math.abs(pd), math.abs(sd) -- FolgaOt: no Canary o dano chega positivo
	if attacker and attacker:isMonster() and (pd ~= 0 or sd ~= 0) and pt ~= COMBAT_HEALING then
		return CanaryCombate(attacker, creature, pd, pt, sd, st)
	end
	return pd, pt, sd, st
end
danoJogador:register()

local loginCombate = CreatureEvent("CanaryCombateLogin")
function loginCombate.onLogin(player)
	player:registerEvent("CanaryCombateJogador")
	return true
end
loginCombate:register()

local ataqueJogador = EventCallback
ataqueJogador.onTargetCombat = function(creature, target)
	if creature and target and creature:isPlayer() and target:isMonster() and #CanaryCallbacks.creatureOnCombat > 0 then
		CanaryCombate(creature, target, 0, COMBAT_NONE, 0, COMBAT_NONE)
	end
	return RETURNVALUE_NOERROR
end
ataqueJogador:register()

-- monsterOnDropLoot: junto com o onDropLoot nosso
local largarLoot = EventCallback
largarLoot.onDropLoot = function(monster, corpse)
	for _, cb in ipairs(CanaryCallbacks.monsterOnDropLoot) do
		local ok, err = pcall(cb.monsterOnDropLoot, monster, corpse)
		if not ok then print(">> [Erro] monsterOnDropLoot " .. cb.nome .. ": " .. tostring(err)) end
	end
	return nil
end
largarLoot:register()

-- playerOnThink: a cada segundo para cada jogador online
local pensar = GlobalEvent("CanaryPlayerOnThink")
function pensar.onThink(interval)
	if folgaotZoneEventsTick then pcall(folgaotZoneEventsTick) end
	local lista = CanaryCallbacks.playerOnThink
	if #lista == 0 then return true end
	for _, player in ipairs(Game.getPlayers()) do
		for _, cb in ipairs(lista) do
			local ok, err = pcall(cb.playerOnThink, player, 1000)
			if not ok then print(">> [Erro] playerOnThink " .. cb.nome .. ": " .. tostring(err)) end
		end
	end
	return true
end
pensar:interval(1000)
pensar:register()

-- dano nos monstros: imunidade, defesa extra (1% a menos de dano por ponto, ate 80%) e reflexo por elemento
local extraDano = CreatureEvent("CanaryExtraDano")
function extraDano.onHealthChange(creature, attacker, pd, pt, sd, st, origin)
	pd, sd = math.abs(pd), math.abs(sd) -- FolgaOt: no Canary o dano chega positivo
	local d = CanaryMonstro[creature:getId()]
	if not d or pt == COMBAT_HEALING then
		return pd, pt, sd, st
	end
	if d.imune then
		return 0, pt, 0, st
	end
	if d.defesa > 0 then
		local fator = 1 - math.min(d.defesa, 80) / 100
		pd, sd = math.floor(pd * fator), math.floor(sd * fator)
	end
	if attacker and attacker ~= creature then
		local refl = math.floor(math.abs(pd) * (d.reflexo[pt] or 0) / 100 + math.abs(sd) * (d.reflexo[st] or 0) / 100)
		if refl > 0 then
			doTargetCombatHealth(creature, attacker, COMBAT_UNDEFINEDDAMAGE or COMBAT_PHYSICALDAMAGE, -refl, -refl, CONST_ME_NONE)
		end
	end
	return pd, pt, sd, st
end
extraDano:register()

local limpar = CreatureEvent("CanaryExtraLimpar")
function limpar.onDeath(creature) CanaryMonstro[creature:getId()] = nil return true end
limpar:register()


-- onPeriodChange: confere o periodo do dia do jogo a cada 10 s
local periodoAnterior
local periodo = GlobalEvent("CanaryPeriodChange")
function periodo.onThink(interval)
	local atual = CanaryPeriodoAtual()
	if periodoAnterior and atual ~= periodoAnterior then
		for _, o in ipairs(CanaryPeriodos) do
			if o.onPeriodChange then
				local ok, err = pcall(o.onPeriodChange, atual, getWorldLight and getWorldLight() or 0)
				if not ok then print(">> [Erro] onPeriodChange " .. o.nome .. ": " .. tostring(err)) end
			end
		end
	end
	periodoAnterior = atual
	return true
end
periodo:interval(10000)
periodo:register()

-- Encounter: tick das etapas (autoAdvance com monstersKilled) e startOnEnter, a cada segundo
local encontros = GlobalEvent("CanaryEncounterTick")
function encontros.onThink(interval)
	for _, e in pairs(Encounter.registry) do
		if e.registered then
			if e.currentStage ~= Encounter.unstarted then
				local st = e:getStage()
				if st and st.tick then
					local ok, err = pcall(st.tick, st)
					if not ok then print(">> [Erro] Encounter tick " .. e.name .. ": " .. tostring(err)) end
				end
				if e.comecaAoEntrar and e:countPlayers() == 0 then e:reset() end
			elseif e.comecaAoEntrar and e:countPlayers() > 0 then
				e:start()
			end
		end
	end
	return true
end
encontros:interval(1000)
encontros:register()
