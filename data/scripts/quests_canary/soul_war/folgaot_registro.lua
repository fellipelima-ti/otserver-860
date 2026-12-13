-- FolgaOt: registros da Soul War que nao podem ficar na lib (data/scripts/lib/quests_soulwar.lua)
-- Carrega antes dos spell_*.lua (ordem alfabetica): o "megalomania blue" precisa da zona criada pela alavanca.

-- alavancas dos bosses (no Canary isso e chamado em data/scripts/lib/quests.lua)
RegisterSoulWarBossesLevers()

-- eventos de criatura de cada tipo de monstro (no Canary vem no arquivo do monstro)
local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	SoulWarLigarEventos(monster)
	return true
end
nascer:register()

-- bag you desire: o loot normal ja sorteia a chance base do arquivo do monstro; aqui vem o bonus do Canary
-- (+SoulWarQuest.bagYouDesireChancePerTaint em 100000 por taint do dono do corpo; no Megalomania, por kill sem a bag)
local bagExtra = EventCallback("SoulWarBagYouDesire")
function bagExtra.monsterOnDropLoot(monster, corpse)
	if not corpse or not corpse.getCorpseOwner then return end
	local player = Player(corpse:getCorpseOwner())
	if not player then return end
	local nome = monster:getName()
	if not table.contains(SoulWarQuest.bagYouDesireMonsters, nome) then return end
	local kv = player:soulWarQuestKV():scoped("megalomania-kills")
	local extra
	if nome == "Goshnar's Megalomania" then
		extra = (kv:get("count") or 0) * SoulWarQuest.bagYouDesireChancePerTaint
	else
		extra = (player:getTaintLevel() or 0) * SoulWarQuest.bagYouDesireChancePerTaint
	end
	local ganhou = extra > 0 and math.random(1, 100000) <= extra
	if nome == "Goshnar's Megalomania" then
		kv:set("count", ganhou and 0 or (kv:get("count") or 0) + 1)
	end
	if not ganhou then return end
	local item = corpse.addItem and corpse:addItem(SoulWarQuest.bagYouDesireItemId, 1) or player:addItem(SoulWarQuest.bagYouDesireItemId, 1)
	if item then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Os taints de Goshnar trouxeram uma bag you desire!")
	end
end
bagExtra:register()

-- quest log: espelho do progresso ao entrar (SoulWarEspelhoQuestLog na lib)
local espelho = CreatureEvent("SoulWarQuestLogLogin")
function espelho.onLogin(player)
	SoulWarEspelhoQuestLog(player)
	return true
end
espelho:register()
